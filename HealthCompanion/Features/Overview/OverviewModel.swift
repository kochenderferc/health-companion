import Foundation

// MARK: - Pure presentation logic for the Overview, kept out of the view.
// Built from SwiftData query results; computes the insights and summary stats.
// Being a plain value type makes it easy to reason about and unit-test.

struct OverviewModel {
    let insights: [GeneratedInsight]
    let activeMedCount: Int
    let entriesThisWeek: Int
    let latestMoodEmoji: String
    let conditionCount: Int

    var forYou: [GeneratedInsight] { insights.filter { $0.kind != .riskFactor } }
    var risk: [GeneratedInsight] { insights.filter { $0.kind == .riskFactor } }

    init(journal: [JournalEntry],
         moods: [MoodEntry],
         screenings: [Screening],
         summaries: [HealthSampleSummary],
         medications: [Medication],
         conditions: [Condition],
         family: [FamilyMember],
         allergies: [Allergy],
         now: Date = .now) {
        self.insights = InsightsEngine.generate(InsightInput(
            summaries: summaries, moods: moods, journal: journal,
            medications: medications, conditions: conditions,
            family: family, allergies: allergies, screenings: screenings
        ), now: now)

        self.activeMedCount = medications.filter(\.isActive).count
        let weekAgo = now.addingTimeInterval(-7 * 24 * 3600)
        self.entriesThisWeek = journal.filter { $0.timestamp >= weekAgo }.count
        self.latestMoodEmoji = moods.first.map { MoodFace.emoji(for: $0.valence) } ?? "—"
        self.conditionCount = conditions.count

        self._latestMoodValence = moods.first?.valence
    }

    private let _latestMoodValence: Double?

    var summarySentence: String {
        var bits: [String] = []
        if entriesThisWeek > 0 {
            bits.append("logged \(entriesThisWeek) journal \(entriesThisWeek == 1 ? "entry" : "entries") this week")
        }
        if let valence = _latestMoodValence {
            bits.append("your last check-in felt \(MoodFace.label(for: valence).lowercased())")
        }
        if activeMedCount > 0 {
            bits.append("you're tracking \(activeMedCount) active \(activeMedCount == 1 ? "medication" : "medications")")
        }
        guard !bits.isEmpty else {
            return "Start by adding your records, logging a journal entry, or capturing your mood — your summary will build from there."
        }
        return "You've " + bits.joined(separator: ", ") + "."
    }
}
