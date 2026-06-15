import SwiftUI
import SwiftData

struct OverviewView: View {
    @Query(sort: \JournalEntry.timestamp, order: .reverse) private var journal: [JournalEntry]
    @Query(sort: \MoodEntry.timestamp, order: .reverse) private var moods: [MoodEntry]
    @Query(sort: \Screening.takenAt, order: .reverse) private var screenings: [Screening]
    @Query(sort: \HealthSampleSummary.periodStart, order: .reverse) private var healthSummaries: [HealthSampleSummary]
    @Query private var medications: [Medication]
    @Query private var conditions: [Condition]
    @Query private var family: [FamilyMember]
    @Query private var allergies: [Allergy]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    summaryHeader
                    ForYouSection(insights: forYouInsights)
                    HealthTrendsSection(summaries: healthSummaries)
                    MindSection(moods: moods, screenings: screenings)
                    JournalSection(entries: journal)
                    RiskFactorsSection(items: riskInsights)
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Overview")
        }
    }

    // MARK: Summary header

    private var summaryHeader: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Your health at a glance")
                .font(.title3.bold())
            Text(summarySentence)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            HStack(spacing: 10) {
                StatChip(value: "\(activeMedCount)", caption: "active meds")
                StatChip(value: "\(entriesThisWeek)", caption: "entries / wk")
                StatChip(value: latestMoodEmoji, caption: "last mood")
                StatChip(value: "\(conditions.count)", caption: "conditions")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: Insights engine

    private var generatedInsights: [GeneratedInsight] {
        InsightsEngine.generate(InsightInput(
            summaries: healthSummaries,
            moods: moods,
            journal: journal,
            medications: medications,
            conditions: conditions,
            family: family,
            allergies: allergies,
            screenings: screenings
        ))
    }

    private var forYouInsights: [GeneratedInsight] {
        generatedInsights.filter { $0.kind != .riskFactor }
    }

    private var riskInsights: [GeneratedInsight] {
        generatedInsights.filter { $0.kind == .riskFactor }
    }

    // MARK: Derived values

    private var activeMedCount: Int { medications.filter(\.isActive).count }

    private var entriesThisWeek: Int {
        let weekAgo = Date.now.addingTimeInterval(-7 * 24 * 3600)
        return journal.filter { $0.timestamp >= weekAgo }.count
    }

    private var latestMoodEmoji: String {
        guard let mood = moods.first else { return "—" }
        return MoodFace.emoji(for: mood.valence)
    }

    private var summarySentence: String {
        var bits: [String] = []
        if entriesThisWeek > 0 {
            bits.append("logged \(entriesThisWeek) journal \(entriesThisWeek == 1 ? "entry" : "entries") this week")
        }
        if let mood = moods.first {
            bits.append("your last check-in felt \(MoodFace.label(for: mood.valence).lowercased())")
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

#Preview {
    OverviewView()
        .modelContainer(AppSchema.makeContainer(inMemory: true))
}
