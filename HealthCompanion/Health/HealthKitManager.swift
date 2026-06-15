import Foundation
import HealthKit
import SwiftData
import Observation

// MARK: - HealthKit read + daily-summary caching (ARCHITECTURE.md §5.4).
// We only READ. Raw samples stay in HealthKit; we cache compact daily summaries
// in SwiftData (HealthSampleSummary) so the dashboard and charts are fast and
// work offline.

@MainActor
@Observable
final class HealthKitManager {
    static let shared = HealthKitManager()

    private let store = HKHealthStore()
    var lastSync: Date?
    var isSyncing = false
    var didAuthorize = false

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    // MARK: Metric configuration

    /// Quantity metrics handled by a single statistics-collection code path.
    private struct QuantityConfig {
        let metric: HealthMetric
        let identifier: HKQuantityTypeIdentifier
        let options: HKStatisticsOptions      // .cumulativeSum or .discreteAverage
        let unit: HKUnit
        let unitLabel: String
        var scale: Double = 1                  // e.g. fraction → percent
    }

    private static let quantityConfigs: [QuantityConfig] = [
        .init(metric: .restingHeartRate, identifier: .restingHeartRate, options: .discreteAverage,
              unit: HKUnit.count().unitDivided(by: .minute()), unitLabel: "bpm"),
        .init(metric: .heartRate, identifier: .heartRate, options: .discreteAverage,
              unit: HKUnit.count().unitDivided(by: .minute()), unitLabel: "bpm"),
        .init(metric: .hrv, identifier: .heartRateVariabilitySDNN, options: .discreteAverage,
              unit: .secondUnit(with: .milli), unitLabel: "ms"),
        .init(metric: .steps, identifier: .stepCount, options: .cumulativeSum,
              unit: .count(), unitLabel: "steps"),
        .init(metric: .activeEnergy, identifier: .activeEnergyBurned, options: .cumulativeSum,
              unit: .kilocalorie(), unitLabel: "kcal"),
        .init(metric: .exerciseMinutes, identifier: .appleExerciseTime, options: .cumulativeSum,
              unit: .minute(), unitLabel: "min"),
        .init(metric: .bloodOxygen, identifier: .oxygenSaturation, options: .discreteAverage,
              unit: .percent(), unitLabel: "%", scale: 100),
        .init(metric: .respiratoryRate, identifier: .respiratoryRate, options: .discreteAverage,
              unit: HKUnit.count().unitDivided(by: .minute()), unitLabel: "br/min"),
        .init(metric: .bodyMass, identifier: .bodyMass, options: .discreteAverage,
              unit: .gramUnit(with: .kilo), unitLabel: "kg"),
    ]

    // MARK: Authorization

    func readTypes() -> Set<HKObjectType> {
        var types = Set<HKObjectType>()
        for config in Self.quantityConfigs {
            if let t = HKObjectType.quantityType(forIdentifier: config.identifier) { types.insert(t) }
        }
        if let sleep = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) { types.insert(sleep) }
        if let mindful = HKObjectType.categoryType(forIdentifier: .mindfulSession) { types.insert(mindful) }
        if #available(iOS 18.0, *) {
            types.insert(HKObjectType.stateOfMindType())
        }
        return types
    }

    @discardableResult
    func requestAuthorization() async -> Bool {
        guard isAvailable else { return false }
        do {
            try await store.requestAuthorization(toShare: [], read: readTypes())
            didAuthorize = true
            return true
        } catch {
            return false
        }
    }

    // MARK: Refresh

    func refresh(into context: ModelContext, days: Int = 30) async {
        guard isAvailable else { return }
        isSyncing = true
        defer { isSyncing = false }

        for config in Self.quantityConfigs {
            let points = await dailyStatistics(config: config, days: days)
            upsert(points, metric: config.metric, unitLabel: config.unitLabel, context: context)
        }
        upsert(await dailySleepHours(days: days), metric: .sleepDuration, unitLabel: "h", context: context)
        upsert(await dailyMindfulMinutes(days: days), metric: .mindfulMinutes, unitLabel: "min", context: context)

        if #available(iOS 18.0, *) {
            upsert(await dailyStateOfMind(days: days), metric: .stateOfMind, unitLabel: "", context: context)
        }

        try? context.save()
        lastSync = .now
    }

    // MARK: Cache write

    private func upsert(_ points: [DayValue], metric: HealthMetric, unitLabel: String, context: ModelContext) {
        guard !points.isEmpty else { return }
        let raw = metric.rawValue
        try? context.delete(model: HealthSampleSummary.self,
                            where: #Predicate { $0.metricRaw == raw })
        for point in points {
            context.insert(HealthSampleSummary(metric: metric,
                                               periodStart: point.day,
                                               value: point.value,
                                               unit: unitLabel,
                                               source: "HealthKit"))
        }
    }

    // MARK: Queries

    private struct DayValue { let day: Date; let value: Double }

    private func rangeStart(days: Int) -> Date {
        let anchor = Calendar.current.startOfDay(for: .now)
        return Calendar.current.date(byAdding: .day, value: -days, to: anchor) ?? anchor
    }

    private func dailyStatistics(config: QuantityConfig, days: Int) async -> [DayValue] {
        guard let type = HKObjectType.quantityType(forIdentifier: config.identifier) else { return [] }
        let start = rangeStart(days: days)
        let anchor = Calendar.current.startOfDay(for: .now)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: .now)

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsCollectionQuery(
                quantityType: type,
                quantitySamplePredicate: predicate,
                options: config.options,
                anchorDate: anchor,
                intervalComponents: DateComponents(day: 1)
            )
            query.initialResultsHandler = { _, results, _ in
                var out: [DayValue] = []
                results?.enumerateStatistics(from: start, to: .now) { stat, _ in
                    let quantity = config.options.contains(.cumulativeSum)
                        ? stat.sumQuantity()
                        : stat.averageQuantity()
                    if let quantity {
                        out.append(DayValue(day: stat.startDate,
                                            value: quantity.doubleValue(for: config.unit) * config.scale))
                    }
                }
                continuation.resume(returning: out)
            }
            store.execute(query)
        }
    }

    private func dailySleepHours(days: Int) async -> [DayValue] {
        guard let type = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else { return [] }
        let asleepValues: Set<Int> = [
            HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue,
            HKCategoryValueSleepAnalysis.asleepCore.rawValue,
            HKCategoryValueSleepAnalysis.asleepDeep.rawValue,
            HKCategoryValueSleepAnalysis.asleepREM.rawValue,
        ]
        let samples = await categorySamples(type: type, days: days)
        var totals: [Date: TimeInterval] = [:]
        for sample in samples where asleepValues.contains(sample.value) {
            let day = Calendar.current.startOfDay(for: sample.startDate)
            totals[day, default: 0] += sample.endDate.timeIntervalSince(sample.startDate)
        }
        return totals.map { DayValue(day: $0.key, value: $0.value / 3600) }.sorted { $0.day < $1.day }
    }

    private func dailyMindfulMinutes(days: Int) async -> [DayValue] {
        guard let type = HKObjectType.categoryType(forIdentifier: .mindfulSession) else { return [] }
        let samples = await categorySamples(type: type, days: days)
        var totals: [Date: TimeInterval] = [:]
        for sample in samples {
            let day = Calendar.current.startOfDay(for: sample.startDate)
            totals[day, default: 0] += sample.endDate.timeIntervalSince(sample.startDate)
        }
        return totals.map { DayValue(day: $0.key, value: $0.value / 60) }.sorted { $0.day < $1.day }
    }

    private func categorySamples(type: HKCategoryType, days: Int) async -> [HKCategorySample] {
        let predicate = HKQuery.predicateForSamples(withStart: rangeStart(days: days), end: .now)
        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: type, predicate: predicate,
                                      limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, _ in
                continuation.resume(returning: (samples as? [HKCategorySample]) ?? [])
            }
            store.execute(query)
        }
    }

    @available(iOS 18.0, *)
    private func dailyStateOfMind(days: Int) async -> [DayValue] {
        let type = HKObjectType.stateOfMindType()
        let predicate = HKQuery.predicateForSamples(withStart: rangeStart(days: days), end: .now)
        let samples: [HKStateOfMind] = await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: type, predicate: predicate,
                                      limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, _ in
                continuation.resume(returning: (samples as? [HKStateOfMind]) ?? [])
            }
            store.execute(query)
        }
        var buckets: [Date: [Double]] = [:]
        for sample in samples {
            let day = Calendar.current.startOfDay(for: sample.startDate)
            buckets[day, default: []].append(sample.valence)
        }
        return buckets
            .map { DayValue(day: $0.key, value: $0.value.reduce(0, +) / Double($0.value.count)) }
            .sorted { $0.day < $1.day }
    }
}
