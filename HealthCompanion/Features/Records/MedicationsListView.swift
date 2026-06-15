import SwiftUI
import SwiftData

struct MedicationsListView: View {
    @Query(sort: \Medication.createdAt, order: .reverse) private var items: [Medication]
    @Environment(\.modelContext) private var context
    @State private var editing: Medication?
    @State private var showingNew = false

    var body: some View {
        List {
            Section {
                ForEach(items) { item in
                    Button { editing = item } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(item.name).font(.headline)
                                Spacer()
                                if item.isActive {
                                    Text("Active").font(.caption).foregroundStyle(.green)
                                } else {
                                    Text("Inactive").font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            Text(doseLine(item)).font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
                .onDelete { offsets in
                    offsets.forEach {
                        NotificationManager.cancel(items[$0])
                        context.delete(items[$0])
                    }
                }
            } footer: {
                Text("This app does not check for drug interactions. Ask your pharmacist or doctor about combining medications.")
            }
        }
        .overlay { if items.isEmpty { ContentUnavailableView("No medications yet", systemImage: "pills", description: Text("Tap + to add one.")) } }
        .navigationTitle("Medications")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { showingNew = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showingNew) { MedicationEditView(item: nil) }
        .sheet(item: $editing) { MedicationEditView(item: $0) }
    }

    private func doseLine(_ m: Medication) -> String {
        var parts: [String] = []
        let dose = "\(m.dose) \(m.unit)".trimmingCharacters(in: .whitespaces)
        if !dose.isEmpty { parts.append(dose) }
        parts.append(m.frequency.shortLabel)
        if m.withFood { parts.append("with food") }
        return parts.joined(separator: " · ")
    }
}

struct MedicationEditView: View {
    let item: Medication?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var dose = ""
    @State private var unit = "mg"
    @State private var route = "oral"
    @State private var frequency: MedicationFrequency = .onceDaily
    @State private var withFood = false
    @State private var startDate = Date.now
    @State private var hasEnd = false
    @State private var endDate = Date.now
    @State private var reason = ""
    @State private var reminderEnabled = false
    @State private var reminderTimes: [Date] = []
    @State private var reminderWeekday = 2

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    AutocompleteField(placeholder: "Medication name", text: $name,
                                      options: MedicalReference.medications)
                    HStack {
                        TextField("Dose", text: $dose).keyboardType(.decimalPad)
                        TextField("Unit", text: $unit).frame(maxWidth: 80)
                    }
                    TextField("Route (e.g. oral)", text: $route)
                }
                Section("Schedule") {
                    Picker("Frequency", selection: $frequency) {
                        ForEach(MedicationFrequency.allCases) { Text($0.label).tag($0) }
                    }
                    Toggle("Take with food", isOn: $withFood)
                    DatePicker("Start", selection: $startDate, displayedComponents: .date)
                    Toggle("Has end date", isOn: $hasEnd.animation())
                    if hasEnd { DatePicker("End", selection: $endDate, displayedComponents: .date) }
                }
                Section("Reminders") {
                    if NotificationManager.supportsReminders(frequency) {
                        Toggle("Remind me", isOn: $reminderEnabled.animation())
                        if reminderEnabled {
                            if frequency == .weekly {
                                Picker("Day", selection: $reminderWeekday) {
                                    ForEach(1...7, id: \.self) { Text(weekdayName($0)).tag($0) }
                                }
                                if !reminderTimes.isEmpty {
                                    DatePicker("Time", selection: $reminderTimes[0], displayedComponents: .hourAndMinute)
                                }
                            } else {
                                ForEach(reminderTimes.indices, id: \.self) { i in
                                    HStack {
                                        DatePicker("Time \(i + 1)", selection: $reminderTimes[i], displayedComponents: .hourAndMinute)
                                        if reminderTimes.count > 1 {
                                            Button(role: .destructive) {
                                                reminderTimes.remove(at: i)
                                            } label: { Image(systemName: "minus.circle.fill") }
                                            .buttonStyle(.plain).foregroundStyle(.red)
                                        }
                                    }
                                }
                                Button {
                                    reminderTimes.append(Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: .now) ?? .now)
                                } label: { Label("Add time", systemImage: "plus") }
                            }
                        }
                    } else {
                        Text("Automatic reminders are available for daily and weekly schedules.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }

                Section("Reason") {
                    TextField("What is this for?", text: $reason, axis: .vertical).lineLimit(1...4)
                }
            }
            .onChange(of: reminderEnabled) { _, enabled in
                if enabled {
                    if reminderTimes.isEmpty { reminderTimes = NotificationManager.defaultTimes(for: frequency) }
                    Task { await NotificationManager.requestAuthorization() }
                }
            }
            .navigationTitle(item == nil ? "New Medication" : "Edit Medication")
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
        dose = item.dose
        unit = item.unit
        route = item.route
        frequency = item.frequency
        withFood = item.withFood
        startDate = item.startDate
        if let e = item.endDate { hasEnd = true; endDate = e }
        reason = item.reason
        reminderEnabled = item.reminderEnabled
        reminderTimes = item.reminderTimes
        reminderWeekday = item.reminderWeekday
    }

    private func save() {
        let target = item ?? Medication(name: "")
        target.name = name.trimmingCharacters(in: .whitespaces)
        target.dose = dose
        target.unit = unit
        target.route = route
        target.frequency = frequency
        target.withFood = withFood
        target.startDate = startDate
        target.endDate = hasEnd ? endDate : nil
        target.reason = reason
        target.reminderEnabled = reminderEnabled
        target.reminderTimes = reminderTimes
        target.reminderWeekday = reminderWeekday
        if item == nil { context.insert(target) }
        let scheduled = target
        Task { await NotificationManager.reschedule(scheduled) }
        dismiss()
    }

    private func weekdayName(_ index: Int) -> String {
        let symbols = Calendar.current.weekdaySymbols
        return (1...7).contains(index) ? symbols[index - 1] : "Day"
    }
}

#Preview {
    NavigationStack { MedicationsListView() }
        .modelContainer(AppSchema.makeContainer(inMemory: true))
}
