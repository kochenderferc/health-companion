import SwiftUI
import SwiftData

// MARK: - Allergies

struct AllergiesListView: View {
    @Query(sort: \Allergy.substance) private var items: [Allergy]
    @Environment(\.modelContext) private var context
    @State private var editing: Allergy?
    @State private var showingNew = false

    var body: some View {
        List {
            ForEach(items) { item in
                Button { editing = item } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.substance).font(.headline)
                            if !item.reaction.isEmpty {
                                Text(item.reaction).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                        Text(item.severity.label).font(.caption).foregroundStyle(.secondary)
                    }
                }
                .buttonStyle(.plain)
            }
            .onDelete { $0.forEach { context.delete(items[$0]) } }
        }
        .overlay { if items.isEmpty { ContentUnavailableView("No allergies yet", systemImage: "allergens", description: Text("Tap + to add one.")) } }
        .navigationTitle("Allergies")
        .toolbar { ToolbarItem(placement: .primaryAction) { Button { showingNew = true } label: { Image(systemName: "plus") } } }
        .sheet(isPresented: $showingNew) { AllergyEditView(item: nil) }
        .sheet(item: $editing) { AllergyEditView(item: $0) }
    }
}

struct AllergyEditView: View {
    let item: Allergy?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var substance = ""
    @State private var reaction = ""
    @State private var severity: Severity = .mild

    var body: some View {
        NavigationStack {
            Form {
                AutocompleteField(placeholder: "Substance (e.g. penicillin)",
                                  text: $substance, options: MedicalReference.allergens)
                TextField("Reaction (e.g. hives)", text: $reaction)
                Picker("Severity", selection: $severity) {
                    ForEach(Severity.allCases) { Text($0.label).tag($0) }
                }
            }
            .navigationTitle(item == nil ? "New Allergy" : "Edit Allergy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }.bold()
                        .disabled(substance.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                guard let item, substance.isEmpty else { return }
                substance = item.substance; reaction = item.reaction; severity = item.severity
            }
        }
    }

    private func save() {
        let target = item ?? Allergy(substance: "")
        target.substance = substance.trimmingCharacters(in: .whitespaces)
        target.reaction = reaction
        target.severity = severity
        if item == nil { context.insert(target) }
        dismiss()
    }
}

// MARK: - Immunizations

struct ImmunizationsListView: View {
    @Query(sort: \Immunization.date, order: .reverse) private var items: [Immunization]
    @Environment(\.modelContext) private var context
    @State private var editing: Immunization?
    @State private var showingNew = false

    var body: some View {
        List {
            ForEach(items) { item in
                Button { editing = item } label: {
                    HStack {
                        Text(item.name).font(.headline)
                        Spacer()
                        if let date = item.date {
                            Text(date, format: .dateTime.year().month().day())
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
            .onDelete { $0.forEach { context.delete(items[$0]) } }
        }
        .overlay { if items.isEmpty { ContentUnavailableView("No immunizations yet", systemImage: "syringe", description: Text("Tap + to add one.")) } }
        .navigationTitle("Immunizations")
        .toolbar { ToolbarItem(placement: .primaryAction) { Button { showingNew = true } label: { Image(systemName: "plus") } } }
        .sheet(isPresented: $showingNew) { ImmunizationEditView(item: nil) }
        .sheet(item: $editing) { ImmunizationEditView(item: $0) }
    }
}

struct ImmunizationEditView: View {
    let item: Immunization?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var hasDate = false
    @State private var date = Date.now
    @State private var hasDose = false
    @State private var doseNumber = 1

    var body: some View {
        NavigationStack {
            Form {
                TextField("Vaccine (e.g. influenza)", text: $name)
                Toggle("Date given", isOn: $hasDate.animation())
                if hasDate { DatePicker("Date", selection: $date, displayedComponents: .date) }
                Toggle("Dose number", isOn: $hasDose.animation())
                if hasDose { Stepper("Dose \(doseNumber)", value: $doseNumber, in: 1...10) }
            }
            .navigationTitle(item == nil ? "New Immunization" : "Edit Immunization")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }.bold()
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                guard let item, name.isEmpty else { return }
                name = item.name
                if let d = item.date { hasDate = true; date = d }
                if let n = item.doseNumber { hasDose = true; doseNumber = n }
            }
        }
    }

    private func save() {
        let target = item ?? Immunization(name: "")
        target.name = name.trimmingCharacters(in: .whitespaces)
        target.date = hasDate ? date : nil
        target.doseNumber = hasDose ? doseNumber : nil
        if item == nil { context.insert(target) }
        dismiss()
    }
}

// MARK: - Procedures & Surgeries

struct ProceduresListView: View {
    @Query(sort: \Procedure.date, order: .reverse) private var items: [Procedure]
    @Environment(\.modelContext) private var context
    @State private var editing: Procedure?
    @State private var showingNew = false

    var body: some View {
        List {
            ForEach(items) { item in
                Button { editing = item } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.name).font(.headline)
                        if let date = item.date {
                            Text(date, format: .dateTime.year().month().day())
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
            .onDelete { $0.forEach { context.delete(items[$0]) } }
        }
        .overlay { if items.isEmpty { ContentUnavailableView("No procedures yet", systemImage: "bandage", description: Text("Tap + to add one.")) } }
        .navigationTitle("Procedures")
        .toolbar { ToolbarItem(placement: .primaryAction) { Button { showingNew = true } label: { Image(systemName: "plus") } } }
        .sheet(isPresented: $showingNew) { ProcedureEditView(item: nil) }
        .sheet(item: $editing) { ProcedureEditView(item: $0) }
    }
}

struct ProcedureEditView: View {
    let item: Procedure?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var hasDate = false
    @State private var date = Date.now
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Procedure or surgery", text: $name)
                Toggle("Date", isOn: $hasDate.animation())
                if hasDate { DatePicker("Date", selection: $date, displayedComponents: .date) }
                Section("Notes") {
                    TextField("Notes", text: $notes, axis: .vertical).lineLimit(2...6)
                }
            }
            .navigationTitle(item == nil ? "New Procedure" : "Edit Procedure")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }.bold()
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                guard let item, name.isEmpty else { return }
                name = item.name; notes = item.notes
                if let d = item.date { hasDate = true; date = d }
            }
        }
    }

    private func save() {
        let target = item ?? Procedure(name: "")
        target.name = name.trimmingCharacters(in: .whitespaces)
        target.date = hasDate ? date : nil
        target.notes = notes
        if item == nil { context.insert(target) }
        dismiss()
    }
}
