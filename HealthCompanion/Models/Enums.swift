import Foundation

// MARK: - Shared enumerations used across the data model.
// Kept as `String`-backed, Codable enums so SwiftData can persist them directly
// and so they round-trip cleanly if we ever add export.

enum SexAtBirth: String, Codable, CaseIterable, Identifiable {
    case female, male, intersex, preferNotToSay
    var id: String { rawValue }
    var label: String {
        switch self {
        case .female: "Female"
        case .male: "Male"
        case .intersex: "Intersex"
        case .preferNotToSay: "Prefer not to say"
        }
    }
}

enum ConditionStatus: String, Codable, CaseIterable, Identifiable {
    case active, resolved, chronic
    var id: String { rawValue }
    var label: String { rawValue.capitalized }
}

enum Severity: String, Codable, CaseIterable, Identifiable {
    case mild, moderate, severe
    var id: String { rawValue }
    var label: String { rawValue.capitalized }
}

enum FamilyRelation: String, Codable, CaseIterable, Identifiable {
    case mother, father, sister, brother
    case maternalGrandmother, maternalGrandfather
    case paternalGrandmother, paternalGrandfather
    case daughter, son, other
    var id: String { rawValue }
    var label: String {
        switch self {
        case .maternalGrandmother: "Maternal grandmother"
        case .maternalGrandfather: "Maternal grandfather"
        case .paternalGrandmother: "Paternal grandmother"
        case .paternalGrandfather: "Paternal grandfather"
        default: rawValue.capitalized
        }
    }
    /// First-degree relatives carry the strongest familial risk signal.
    var isFirstDegree: Bool {
        switch self {
        case .mother, .father, .sister, .brother, .daughter, .son: true
        default: false
        }
    }
}

/// The categories of HealthKit data we read. Mirrors the metric set in ARCHITECTURE.md §5.4.
enum HealthMetric: String, Codable, CaseIterable, Identifiable {
    case heartRate, restingHeartRate, hrv
    case steps, activeEnergy, exerciseMinutes
    case sleepDuration
    case bloodOxygen, respiratoryRate
    case bodyMass, bloodPressureSystolic, bloodPressureDiastolic
    case stateOfMind, mindfulMinutes
    var id: String { rawValue }
    var label: String {
        switch self {
        case .heartRate: "Heart Rate"
        case .restingHeartRate: "Resting Heart Rate"
        case .hrv: "Heart Rate Variability"
        case .steps: "Steps"
        case .activeEnergy: "Active Energy"
        case .exerciseMinutes: "Exercise Minutes"
        case .sleepDuration: "Sleep"
        case .bloodOxygen: "Blood Oxygen"
        case .respiratoryRate: "Respiratory Rate"
        case .bodyMass: "Weight"
        case .bloodPressureSystolic: "Blood Pressure (Systolic)"
        case .bloodPressureDiastolic: "Blood Pressure (Diastolic)"
        case .stateOfMind: "State of Mind"
        case .mindfulMinutes: "Mindful Minutes"
        }
    }
}

enum InsightKind: String, Codable {
    case riskFactor, trend, watchItem, reminder
}

enum MedicationFrequency: String, Codable, CaseIterable, Identifiable {
    case asNeeded
    case onceDaily
    case twiceDaily
    case threeTimesDaily
    case fourTimesDaily
    case everyOtherDay
    case weekly
    case everyTwoWeeks
    case monthly
    case other

    var id: String { rawValue }
    var label: String {
        switch self {
        case .asNeeded: "As needed (PRN)"
        case .onceDaily: "Once daily"
        case .twiceDaily: "Twice daily"
        case .threeTimesDaily: "Three times daily"
        case .fourTimesDaily: "Four times daily"
        case .everyOtherDay: "Every other day"
        case .weekly: "Weekly"
        case .everyTwoWeeks: "Every 2 weeks"
        case .monthly: "Monthly"
        case .other: "Other / custom"
        }
    }

    /// Short form for compact rows.
    var shortLabel: String {
        switch self {
        case .asNeeded: "PRN"
        case .onceDaily: "1×/day"
        case .twiceDaily: "2×/day"
        case .threeTimesDaily: "3×/day"
        case .fourTimesDaily: "4×/day"
        case .everyOtherDay: "Every other day"
        case .weekly: "Weekly"
        case .everyTwoWeeks: "Every 2 wks"
        case .monthly: "Monthly"
        case .other: "Custom"
        }
    }
}

enum ScreeningInstrument: String, Codable, CaseIterable, Identifiable {
    case phq9, gad7
    var id: String { rawValue }
    var label: String {
        switch self {
        case .phq9: "PHQ-9 (Depression check-in)"
        case .gad7: "GAD-7 (Anxiety check-in)"
        }
    }
}
