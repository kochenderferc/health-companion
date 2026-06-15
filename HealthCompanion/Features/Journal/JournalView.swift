import SwiftUI
import SwiftData

struct JournalView: View {
    @Query(sort: \JournalEntry.timestamp, order: .reverse) private var entries: [JournalEntry]
    @Environment(\.modelContext) private var context
    @State private var editing: JournalEntry?
    @State private var showingNew = false
    @State private var searchText = ""

    private var filtered: [JournalEntry] {
        let query = searchText.trimmingCharacters(in: .whitespaces).lowercased()
        guard !query.isEmpty else { return entries }
        return entries.filter {
            $0.title.lowercased().contains(query)
                || $0.body.lowercased().contains(query)
                || $0.tags.contains { $0.lowercased().contains(query) }
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if entries.isEmpty {
                    PhaseBanner(
                        title: "Your journal",
                        phase: "Tap + to add your first entry",
                        detail: "Log how you feel in seconds — notes, a 0–10 pain scale, tags, and photos.",
                        systemImage: "book.fill"
                    )
                } else {
                    List {
                        ForEach(filtered) { entry in
                            Button { editing = entry } label: { JournalRow(entry: entry) }
                                .buttonStyle(.plain)
                        }
                        .onDelete(perform: delete)
                    }
                    .overlay {
                        if filtered.isEmpty {
                            ContentUnavailableView.search(text: searchText)
                        }
                    }
                    .searchable(text: $searchText, prompt: "Search entries and tags")
                }
            }
            .navigationTitle("Journal")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingNew = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingNew) {
                JournalEntryEditView(entry: nil)
            }
            .sheet(item: $editing) { entry in
                JournalEntryEditView(entry: entry)
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            let entry = filtered[index]
            entry.photoFileNames.forEach(MediaStore.delete)
            context.delete(entry)
        }
    }
}

private struct JournalRow: View {
    let entry: JournalEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(entry.title.isEmpty ? "Entry" : entry.title)
                    .font(.headline)
                Spacer()
                if let pain = entry.painScale {
                    PainBadge(value: pain)
                }
            }
            if !entry.body.isEmpty {
                Text(entry.body).font(.subheadline).foregroundStyle(.secondary).lineLimit(2)
            }
            HStack(spacing: 8) {
                Text(entry.timestamp, format: .dateTime.month().day().hour().minute())
                if !entry.photoFileNames.isEmpty {
                    Label("\(entry.photoFileNames.count)", systemImage: "photo")
                }
                if !entry.tags.isEmpty {
                    Label(entry.tags.joined(separator: ", "), systemImage: "tag")
                        .lineLimit(1)
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct PainBadge: View {
    let value: Int
    private var color: Color {
        switch value {
        case 0...3: .green
        case 4...6: .orange
        default: .red
        }
    }
    var body: some View {
        Text("\(PainScale.face(for: value)) Pain \(value)")
            .font(.caption.bold())
            .padding(.horizontal, 8).padding(.vertical, 3)
            .background(color.opacity(0.18), in: Capsule())
            .foregroundStyle(color)
    }
}

#Preview {
    JournalView()
        .modelContainer(AppSchema.makeContainer(inMemory: true))
}
