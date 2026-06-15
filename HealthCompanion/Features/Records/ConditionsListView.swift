import SwiftUI
import SwiftData

struct ConditionsListView: View {
    @Query(sort: \Condition.createdAt, order: .reverse) private var items: [Condition]
    @Environment(\.modelContext) private var context
    @State private var editing: Condition?
    @State private var showingNew = false

    var body: some View {
        List {
            ForEach(items) { item in
                Button { editing = item } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(item.name).font(.headline)
                            Spacer()
                            Text(item.status.label)
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        if let onset = item.onsetDate {
                            Text("Since \(onset, format: .dateTime.year().month())")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
            .onDelete { $0.forEach { context.delete(items[$0]) } }
        }
        .overlay { if items.isEmpty { ContentUnavailableView("No conditions yet", systemImage: "cross.case", description: Text("Tap + to add one.")) } }
        .navigationTitle("Conditions")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { showingNew = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showingNew) { ConditionEditView(item: nil) }
        .sheet(item: $editing) { ConditionEditView(item: $0) }
    }
}

struct ConditionEditView: View {
    let item: Condition?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var status: ConditionStatus = .active
    @State private var hasOnset = false
    @State private var onset = Date.now
    @State private var hasSeverity = false
    @State private var severity: Severity = .mild
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    AutocompleteField(placeholder: "Condition name", text: $name,
                                      options: MedicalReference.conditions)
                    Picker("Status", selection: $status) {
                        ForEach(ConditionStatus.allCases) { Text($0.label).tag($0) }
                    }
                }
                Section {
                    Toggle("Onset date", isOn: $hasOnset.animation())
                    if hasOnset { DatePicker("Onset", selection: $onset, displayedComponents: .date) }
                    Toggle("Severity", isOn: $hasSeverity.animation())
                    if hasSeverity {
                        Picker("Severity", selection: $severity) {
                            ForEach(Severity.allCases) { Text($0.label).tag($0) }
                        }
                    }
                }
                Section("Notes") {
                    TextField("Notes", text: $notes, axis: .vertical).lineLimit(2...6)
                }
            }
            .navigationTitle(item == nil ? "New Condition" : "Edit Condition")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }.bold()
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        guard let item, name.isEmpty else { return }
        name = item.name
        status = item.status
        if let o = item.onsetDate { hasOnset = true; onset = o }
        if let s = item.severity { hasSeverity = true; severity = s }
        notes = item.notes
    }

    private func save() {
        let target = item ?? Condition(name: "")
        target.name = name.trimmingCharacters(in: .whitespaces)
        target.status = status
        target.onsetDate = hasOnset ? onset : nil
        target.severity = hasSeverity ? severity : nil
        target.notes = notes
        if item == nil { context.insert(target) }
        dismiss()
    }
}

#Preview {
    NavigationStack { ConditionsListView() }
        .modelContainer(AppSchema.makeContainer(inMemory: true))
}
