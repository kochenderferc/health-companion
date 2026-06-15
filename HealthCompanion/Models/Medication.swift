import Foundation
import SwiftData

// MARK: - Medications and adherence (ARCHITECTURE.md §5.2).
// Interaction checks are intentionally NOT asserted here — see the "ask your
// pharmacist" deferral in §5.2 / §10.

@Model
final class Medication {
    var name: String
    var dose: String          // free text, e.g. "10"
    var unit: String          // e.g. "mg"
    var route: String         // e.g. "oral"
    var frequencyRaw: String
    var withFood: Bool
    var startDate: Date
    var endDate: Date?
    var reason: String
    var createdAt: Date

    // Reminders (local notifications). Stable id used for notification request IDs.
    var uuid: UUID = UUID()
    var reminderEnabled: Bool = false
    var reminderTimes: [Date] = []     // time-of-day; hour/minute used for scheduling
    var reminderWeekday: Int = 2       // 1=Sun … 7=Sat, used for weekly frequency

    @Relationship(deleteRule: .cascade, inverse: \MedicationEvent.medication)
    var events: [MedicationEvent]

    var frequency: MedicationFrequency {
        get { MedicationFrequency(rawValue: frequencyRaw) ?? .onceDaily }
        set { frequencyRaw = newValue.rawValue }
    }

    var isActive: Bool {
        guard let endDate else { return true }
        return endDate >= .now
    }

    init(name: String,
         dose: String = "",
         unit: String = "",
         route: String = "oral",
         frequency: MedicationFrequency = .onceDaily,
         withFood: Bool = false,
         startDate: Date = .now,
         endDate: Date? = nil,
         reason: String = "",
         createdAt: Date = .now) {
        self.name = name
        self.dose = dose
        self.unit = unit
        self.route = route
        self.frequencyRaw = frequency.rawValue
        self.withFood = withFood
        self.startDate = startDate
        self.endDate = endDate
        self.reason = reason
        self.createdAt = createdAt
        self.events = []
    }
}

@Model
final class MedicationEvent {
    var timestamp: Date
    var taken: Bool          // false == explicitly skipped
    var medication: Medication?

    init(timestamp: Date = .now, taken: Bool = true, medication: Medication? = nil) {
        self.timestamp = timestamp
        self.taken = taken
        self.medication = medication
    }
}
