import Foundation
import SwiftData

// MARK: - Journal, mood, and screenings (ARCHITECTURE.md §5.5 and §5.7).

@Model
final class JournalEntry {
    var timestamp: Date
    var title: String
    var body: String
    /// 0–10, optional. nil == no pain logged for this entry.
    var painScale: Int?
    var tags: [String]
    /// File names (relative to the app's media directory) of attached photos.
    var photoFileNames: [String]

    init(timestamp: Date = .now,
         title: String = "",
         body: String = "",
         painScale: Int? = nil,
         tags: [String] = [],
         photoFileNames: [String] = []) {
        self.timestamp = timestamp
        self.title = title
        self.body = body
        self.painScale = painScale
        self.tags = tags
        self.photoFileNames = photoFileNames
    }
}

@Model
final class MoodEntry {
    var timestamp: Date
    /// Valence in [-1, 1]: -1 very unpleasant … +1 very pleasant. Mirrors HKStateOfMind.
    var valence: Double
    var labels: [String]        // e.g. "anxious", "calm", "low"
    var associations: [String]  // e.g. "work", "sleep", "health"
    var note: String
    var healthKitSynced: Bool

    init(timestamp: Date = .now,
         valence: Double = 0,
         labels: [String] = [],
         associations: [String] = [],
         note: String = "",
         healthKitSynced: Bool = false) {
        self.timestamp = timestamp
        self.valence = valence
        self.labels = labels
        self.associations = associations
        self.note = note
        self.healthKitSynced = healthKitSynced
    }
}

@Model
final class Screening {
    var instrumentRaw: String
    var takenAt: Date
    var responses: [Int]
    var totalScore: Int
    /// Informational band label only — never a diagnosis.
    var band: String

    var instrument: ScreeningInstrument {
        get { ScreeningInstrument(rawValue: instrumentRaw) ?? .phq9 }
        set { instrumentRaw = newValue.rawValue }
    }

    init(instrument: ScreeningInstrument,
         takenAt: Date = .now,
         responses: [Int] = [],
         totalScore: Int = 0,
         band: String = "") {
        self.instrumentRaw = instrument.rawValue
        self.takenAt = takenAt
        self.responses = responses
        self.totalScore = totalScore
        self.band = band
    }
}
