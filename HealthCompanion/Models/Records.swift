import Foundation
import SwiftData

// MARK: - Core medical-record models (Phase 1 will build UI on top of these).
// All models live on-device in the SwiftData store. See ARCHITECTURE.md §4.

@Model
final class Person {
    var dateOfBirth: Date?
    var sexAtBirth: SexAtBirth
    var bloodType: String?
    var heightCM: Double?
    var createdAt: Date

    init(dateOfBirth: Date? = nil,
         sexAtBirth: SexAtBirth = .preferNotToSay,
         bloodType: String? = nil,
         heightCM: Double? = nil,
         createdAt: Date = .now) {
        self.dateOfBirth = dateOfBirth
        self.sexAtBirth = sexAtBirth
        self.bloodType = bloodType
        self.heightCM = heightCM
        self.createdAt = createdAt
    }
}

@Model
final class Condition {
    var name: String
    var statusRaw: String
    var onsetDate: Date?
    var resolvedDate: Date?
    var severityRaw: String?
    var notes: String
    var createdAt: Date

    var status: ConditionStatus {
        get { ConditionStatus(rawValue: statusRaw) ?? .active }
        set { statusRaw = newValue.rawValue }
    }
    var severity: Severity? {
        get { severityRaw.flatMap(Severity.init(rawValue:)) }
        set { severityRaw = newValue?.rawValue }
    }

    init(name: String,
         status: ConditionStatus = .active,
         onsetDate: Date? = nil,
         severity: Severity? = nil,
         notes: String = "",
         createdAt: Date = .now) {
        self.name = name
        self.statusRaw = status.rawValue
        self.onsetDate = onsetDate
        self.resolvedDate = nil
        self.severityRaw = severity?.rawValue
        self.notes = notes
        self.createdAt = createdAt
    }
}

@Model
final class Procedure {
    var name: String
    var date: Date?
    var notes: String

    init(name: String, date: Date? = nil, notes: String = "") {
        self.name = name
        self.date = date
        self.notes = notes
    }
}

@Model
final class Allergy {
    var substance: String
    var reaction: String
    var severityRaw: String

    var severity: Severity {
        get { Severity(rawValue: severityRaw) ?? .mild }
        set { severityRaw = newValue.rawValue }
    }

    init(substance: String, reaction: String = "", severity: Severity = .mild) {
        self.substance = substance
        self.reaction = reaction
        self.severityRaw = severity.rawValue
    }
}

@Model
final class Immunization {
    var name: String
    var date: Date?
    var doseNumber: Int?

    init(name: String, date: Date? = nil, doseNumber: Int? = nil) {
        self.name = name
        self.date = date
        self.doseNumber = doseNumber
    }
}

@Model
final class FamilyMember {
    var relationRaw: String
    var isAlive: Bool
    /// Stored as "Condition name|ageOfOnset" pairs; modeled simply for the prototype.
    var conditions: [String]

    var relation: FamilyRelation {
        get { FamilyRelation(rawValue: relationRaw) ?? .other }
        set { relationRaw = newValue.rawValue }
    }

    init(relation: FamilyRelation, isAlive: Bool = true, conditions: [String] = []) {
        self.relationRaw = relation.rawValue
        self.isAlive = isAlive
        self.conditions = conditions
    }
}
