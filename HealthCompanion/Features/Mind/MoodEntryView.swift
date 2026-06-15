import SwiftUI
import SwiftData

// MARK: - Fast mood capture, mirroring Apple's State of Mind (ARCHITECTURE.md §5.7).

struct MoodEntryView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var valence = 0.0
    @State private var labels: Set<String> = []
    @State private var associations: Set<String> = []
    @State private var note = ""

    private let labelOptions = ["Happy", "Calm", "Grateful", "Tired", "Stressed", "Anxious", "Low", "Angry", "Overwhelmed"]
    private let associationOptions = ["Work", "Health", "Family", "Sleep", "Money", "Relationships", "Self-care", "Exercise"]

    var body: some View {
        NavigationStack {
            Form {
                Section("How pleasant do you feel right now?") {
                    VStack(spacing: 8) {
                        Text(faceEmoji).font(.system(size: 48))
                        Text(valenceLabel).font(.headline)
                        Slider(value: $valence, in: -1...1)
                        HStack {
                            Text("Very unpleasant").font(.caption2).foregroundStyle(.secondary)
                            Spacer()
                            Text("Very pleasant").font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
                }

                Section("What best describes how you feel?") {
                    chipGroup(options: labelOptions, selection: $labels)
                }

                Section("What's contributing to this?") {
                    chipGroup(options: associationOptions, selection: $associations)
                }

                Section("Note (optional)") {
                    TextField("Anything you want to remember", text: $note, axis: .vertical)
                        .lineLimit(2...5)
                }
            }
            .navigationTitle("Log Mood")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { save() }.bold() }
            }
        }
    }

    private var valenceLabel: String { MoodFace.label(for: valence) }
    private var faceEmoji: String { MoodFace.emoji(for: valence) }

    private func chipGroup(options: [String], selection: Binding<Set<String>>) -> some View {
        FlowLayout(spacing: 8) {
            ForEach(options, id: \.self) { option in
                let isOn = selection.wrappedValue.contains(option)
                Button {
                    if isOn { selection.wrappedValue.remove(option) }
                    else { selection.wrappedValue.insert(option) }
                } label: {
                    Text(option)
                        .font(.subheadline)
                        .padding(.horizontal, 12).padding(.vertical, 7)
                        .background(isOn ? AnyShapeStyle(.tint) : AnyShapeStyle(.gray.opacity(0.15)),
                                    in: Capsule())
                        .foregroundStyle(isOn ? .white : .primary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }

    private func save() {
        let mood = MoodEntry(
            valence: valence,
            labels: Array(labels),
            associations: Array(associations),
            note: note.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        context.insert(mood)
        dismiss()
    }
}

#Preview {
    MoodEntryView()
        .modelContainer(AppSchema.makeContainer(inMemory: true))
}
