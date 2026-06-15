import Foundation
import SwiftData

// MARK: - Cached HealthKit summaries and generated insights (ARCHITECTURE.md §4, §6).
// HealthKit remains the source of truth; we cache compact daily summaries so the
// dashboard and rules engine are fast and work offline.

@Model
final class HealthSampleSummary {
    var metricRaw: String
    /// Start of the summarized period (typically a day boundary).
    var periodStart: Date
    var value: Double
    var unit: String
    var source: String

    var metric: HealthMetric {
        get { HealthMetric(rawValue: metricRaw) ?? .heartRate }
        set { metricRaw = newValue.rawValue }
    }

    init(metric: HealthMetric,
         periodStart: Date,
         value: Double,
         unit: String = "",
         source: String = "") {
        self.metricRaw = metric.rawValue
        self.periodStart = periodStart
        self.value = value
        self.unit = unit
        self.source = source
    }
}

@Model
final class Insight {
    var kindRaw: String
    var title: String
    var explanation: String
    var severityRaw: String
    /// Human-readable references to the data that triggered this insight (explainability).
    var evidence: [String]
    var generatedAt: Date
    var dismissed: Bool

    var kind: InsightKind {
        get { InsightKind(rawValue: kindRaw) ?? .trend }
        set { kindRaw = newValue.rawValue }
    }
    var severity: Severity {
        get { Severity(rawValue: severityRaw) ?? .mild }
        set { severityRaw = newValue.rawValue }
    }

    init(kind: InsightKind,
         title: String,
         explanation: String,
         severity: Severity = .mild,
         evidence: [String] = [],
         generatedAt: Date = .now,
         dismissed: Bool = false) {
        self.kindRaw = kind.rawValue
        self.title = title
        self.explanation = explanation
        self.severityRaw = severity.rawValue
        self.evidence = evidence
        self.generatedAt = generatedAt
        self.dismissed = dismissed
    }
}
