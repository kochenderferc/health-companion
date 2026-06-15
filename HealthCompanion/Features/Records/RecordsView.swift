import SwiftUI
import SwiftData

struct RecordsView: View {
    @Query private var conditions: [Condition]
    @Query private var medications: [Medication]
    @Query private var allergies: [Allergy]
    @Query private var immunizations: [Immunization]
    @Query private var procedures: [Procedure]
    @Query private var family: [FamilyMember]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink { ConditionsListView() } label: {
                        row("Conditions", "cross.case.fill", conditions.count)
                    }
                    NavigationLink { MedicationsListView() } label: {
                        row("Medications", "pills.fill", medications.count)
                    }
                    NavigationLink { AllergiesListView() } label: {
                        row("Allergies", "allergens.fill", allergies.count)
                    }
                    NavigationLink { ImmunizationsListView() } label: {
                        row("Immunizations", "syringe.fill", immunizations.count)
                    }
                    NavigationLink { ProceduresListView() } label: {
                        row("Procedures & Surgeries", "bandage.fill", procedures.count)
                    }
                    NavigationLink { FamilyHistoryListView() } label: {
                        row("Family History", "figure.2.and.child.holdinghands", family.count)
                    }
                } footer: {
                    Text("All records are stored only on this device.")
                }
            }
            .navigationTitle("Records")
        }
    }

    private func row(_ title: String, _ icon: String, _ count: Int) -> some View {
        HStack {
            Label(title, systemImage: icon)
            Spacer()
            if count > 0 {
                Text("\(count)").foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    RecordsView()
        .modelContainer(AppSchema.makeContainer(inMemory: true))
}
