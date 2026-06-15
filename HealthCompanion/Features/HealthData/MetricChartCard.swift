import SwiftUI
import SwiftData
import Charts

// MARK: - One trend chart for a single metric, reading from the cached summaries.

struct MetricChartCard: View {
    let metric: HealthMetric
    let days: Int
    @Query private var allSamples: [HealthSampleSummary]

    init(metric: HealthMetric, days: Int) {
        self.metric = metric
        self.days = days
        let raw = metric.rawValue
        _allSamples = Query(
            filter: #Predicate<HealthSampleSummary> { $0.metricRaw == raw },
            sort: \HealthSampleSummary.periodStart
        )
    }

    /// Samples within the selected day window.
    private var samples: [HealthSampleSummary] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: .now) ?? .now
        return allSamples.filter { $0.periodStart >= cutoff }
    }

    private var latest: HealthSampleSummary? { samples.last }

    var body: some View {
        if !samples.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(metric.label).font(.headline)
                    Spacer()
                    if let latest {
                        Text(valueString(latest.value) + unitSuffix)
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                }
                chart
                    .frame(height: 130)
                    .accessibilityLabel("\(metric.label) trend over \(days) days")
                    .accessibilityValue(latest.map { "Latest \(valueString($0.value))\(unitSuffix)" } ?? "")
            }
            .padding()
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
        }
    }

    @ViewBuilder private var chart: some View {
        Chart(samples) { sample in
            if isCumulative {
                BarMark(
                    x: .value("Day", sample.periodStart, unit: .day),
                    y: .value(metric.label, sample.value)
                )
                .foregroundStyle(.tint)
            } else {
                LineMark(
                    x: .value("Day", sample.periodStart),
                    y: .value(metric.label, sample.value)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(.tint)
                PointMark(
                    x: .value("Day", sample.periodStart),
                    y: .value(metric.label, sample.value)
                )
                .foregroundStyle(.tint)
                .symbolSize(12)
            }
        }
        .chartYScale(domain: .automatic(includesZero: isCumulative))
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: max(1, samples.count / 5))) { value in
                AxisValueLabel(format: .dateTime.month(.abbreviated).day())
            }
        }
    }

    private var isCumulative: Bool {
        switch metric {
        case .steps, .activeEnergy, .exerciseMinutes, .mindfulMinutes, .sleepDuration: true
        default: false
        }
    }

    private var unitSuffix: String {
        guard let unit = latest?.unit, !unit.isEmpty else { return "" }
        return unit == "%" ? "%" : " \(unit)"
    }

    private func valueString(_ value: Double) -> String {
        let decimals: Int
        switch metric {
        case .sleepDuration, .bodyMass: decimals = 1
        case .stateOfMind: decimals = 2
        default: decimals = 0
        }
        return value.formatted(.number.precision(.fractionLength(decimals)))
    }
}
