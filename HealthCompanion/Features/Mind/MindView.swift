import SwiftUI
import SwiftData

struct MindView: View {
    @Query(sort: \MoodEntry.timestamp, order: .reverse) private var moods: [MoodEntry]
    @Query(sort: \Screening.takenAt, order: .reverse) private var screenings: [Screening]
    @Environment(\.modelContext) private var context

    @State private var loggingMood = false
    @State private var runningScreening: ScreeningInstrument?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button { loggingMood = true } label: {
                        Label("Log your mood", systemImage: "face.smiling")
                    }
                }

                if !moods.isEmpty {
                    Section("Recent moods") {
                        ForEach(moods.prefix(5)) { mood in
                            HStack {
                                Text(emoji(for: mood.valence)).font(.title2)
                                VStack(alignment: .leading, spacing: 2) {
                                    if !mood.labels.isEmpty {
                                        Text(mood.labels.joined(separator: ", ")).font(.subheadline)
                                    }
                                    Text(mood.timestamp, format: .dateTime.month().day().hour().minute())
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                        .onDelete { offsets in
                            offsets.forEach { context.delete(moods[$0]) }
                        }
                    }
                }

                Section("Check-ins") {
                    ForEach(ScreeningInstrument.allCases) { instrument in
                        Button { runningScreening = instrument } label: {
                            HStack {
                                Label(instrument.label, systemImage: "checklist")
                                Spacer()
                                if let last = screenings.first(where: { $0.instrument == instrument }) {
                                    Text("\(last.totalScore) · \(last.band)")
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }

                Section {
                    NavigationLink {
                        CrisisResourcesView()
                    } label: {
                        Label {
                            VStack(alignment: .leading) {
                                Text("Get help now").font(.headline)
                                Text("Crisis lines and emergency contacts")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                        } icon: {
                            Image(systemName: "lifepreserver.fill").foregroundStyle(.red)
                        }
                    }
                }
            }
            .navigationTitle("Mind")
            .sheet(isPresented: $loggingMood) { MoodEntryView() }
            .sheet(item: $runningScreening) { instrument in
                ScreeningRunnerView(definition: .definition(for: instrument))
            }
        }
    }

    private func emoji(for valence: Double) -> String { MoodFace.emoji(for: valence) }
}

#Preview {
    MindView()
        .modelContainer(AppSchema.makeContainer(inMemory: true))
}
