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

    @State private var selectedInsight: GeneratedInsight?

    private var model: OverviewModel {
        OverviewModel(journal: journal, moods: moods, screenings: screenings,
                      summaries: healthSummaries, medications: medications,
                      conditions: conditions, family: family, allergies: allergies)
    }

    var body: some View {
        let model = self.model
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    summaryHeader(model)
                    ForYouSection(insights: model.forYou) { selectedInsight = $0 }
                    HealthTrendsSection(summaries: healthSummaries)
                    MindSection(moods: moods, screenings: screenings)
                    JournalSection(entries: journal)
                    RiskFactorsSection(items: model.risk) { selectedInsight = $0 }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Overview")
            .sheet(item: $selectedInsight) { InsightDetailView(insight: $0) }
        }
    }

    private func summaryHeader(_ model: OverviewModel) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Your health at a glance")
                .font(.title3.bold())
            Text(model.summarySentence)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.9))
            HStack(spacing: 10) {
                heroChip("\(model.activeMedCount)", "active meds")
                heroChip("\(model.entriesThisWeek)", "entries / wk")
                heroChip(model.latestMoodEmoji, "last mood")
                heroChip("\(model.conditionCount)", "conditions")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Theme.heroGradient, in: RoundedRectangle(cornerRadius: Theme.corner))
        .foregroundStyle(.white)
        .accessibilityElement(children: .combine)
    }

    private func heroChip(_ value: String, _ caption: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.title3.bold())
            Text(caption).font(.caption2).foregroundStyle(.white.opacity(0.85))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    OverviewView()
        .modelContainer(AppSchema.makeContainer(inMemory: true))
}
