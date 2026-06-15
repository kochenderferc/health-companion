import SwiftUI
import SwiftData

struct FamilyHistoryListView: View {
    @Query(sort: \FamilyMember.relationRaw) private var items: [FamilyMember]
    @Environment(\.modelContext) private var context
    @State private var editing: FamilyMember?
    @State private var showingNew = false

    var body: some View {
        List {
            Section {
                ForEach(items) { item in
                    Button { editing = item } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(item.relation.label).font(.headline)
                                if item.relation.isFirstDegree {
                                    Text("1st degree")
                                        .font(.caption2.bold())
                                        .padding(.horizontal, 6).padding(.vertical, 2)
                                        .background(.tint.opacity(0.15), in: Capsule())
                                        .foregroundStyle(.tint)
                                }
                                Spacer()
                                if !item.isAlive {
                                    Text("Deceased").font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            if item.conditions.isEmpty {
                                Text("No conditions recorded")
                                    .font(.caption).foregroundStyle(.secondary)
                            } else {
                                Text(item.conditions.joined(separator: ", "))
                                    .font(.subheadline).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
                .onDelete { $0.forEach { context.delete(items[$0]) } }
            } footer: {
                Text("Family history — especially in close relatives — can be an important risk signal to discuss with your doctor.")
            }
        }
        .overlay { if items.isEmpty { ContentUnavailableView("No family history yet", systemImage: "figure.2.and.child.holdinghands", description: Text("Tap + to add a relative.")) } }
        .navigationTitle("Family History")
        .toolbar { ToolbarItem(placement: .primaryAction) { Button { showingNew = true } label: { Image(systemName: "plus") } } }
        .sheet(isPresented: $showingNew) { FamilyMemberEditView(item: nil) }
        .sheet(item: $editing) { FamilyMemberEditView(item: $0) }
    }
}

struct FamilyMemberEditView: View {
    let item: FamilyMember?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var relation: FamilyRelation = .mother
    @State private var isAlive = true
    @State private var conditions: [String] = []

    var body: some View {
        NavigationStack {
            Form {
                Picker("Relation", selection: $relation) {
                    ForEach(FamilyRelation.allCases) { Text($0.label).tag($0) }
                }
                Toggle("Living", isOn: $isAlive)
                Section("Conditions") {
                    TagEditor(tags: $conditions, placeholder: "e.g. diabetes, heart disease",
                              suggestions: MedicalReference.conditions)
                }
            }
            .navigationTitle(item == nil ? "New Relative" : "Edit Relative")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { save() }.bold() }
            }
            .onAppear {
                guard let item, conditions.isEmpty else { return }
                relation = item.relation; isAlive = item.isAlive; conditions = item.conditions
            }
        }
    }

    private func save() {
        let target = item ?? FamilyMember(relation: relation)
        target.relation = relation
        target.isAlive = isAlive
        target.conditions = conditions
        if item == nil { context.insert(target) }
        dismiss()
    }
}

#Preview {
    NavigationStack { FamilyHistoryListView() }
        .modelContainer(AppSchema.makeContainer(inMemory: true))
}
