import SwiftUI
import SwiftData

// MARK: - Runs a screening questionnaire and saves the result.

struct ScreeningRunnerView: View {
    let definition: ScreeningDefinition
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var responses: [Int]
    @State private var showResult = false

    init(definition: ScreeningDefinition) {
        self.definition = definition
        _responses = State(initialValue: Array(repeating: 0, count: definition.questions.count))
    }

    private var total: Int { responses.reduce(0, +) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(definition.prompt)
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                ForEach(definition.questions.indices, id: \.self) { i in
                    Section("\(i + 1). \(definition.questions[i])") {
                        Picker("Frequency", selection: $responses[i]) {
                            ForEach(definition.options.indices, id: \.self) { opt in
                                Text(definition.options[opt]).tag(opt)
                            }
                        }
                        .pickerStyle(.inline)
                        .labelsHidden()
                    }
                }
                Section {
                    Text("This is a screening check-in, not a diagnosis. Share the result with your doctor.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle(definition.instrument.label)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Done") { showResult = true }.bold() }
            }
            .sheet(isPresented: $showResult) {
                ScreeningResultView(
                    definition: definition,
                    total: total,
                    band: definition.band(total),
                    flaggedSafety: flaggedSafety,
                    onSave: save
                )
            }
        }
    }

    private var flaggedSafety: Bool {
        guard let idx = definition.safetyItemIndex else { return false }
        return responses[idx] > 0
    }

    private func save() {
        let screening = Screening(
            instrument: definition.instrument,
            responses: responses,
            totalScore: total,
            band: definition.band(total)
        )
        context.insert(screening)
        dismiss()
    }
}

struct ScreeningResultView: View {
    let definition: ScreeningDefinition
    let total: Int
    let band: String
    let flaggedSafety: Bool
    let onSave: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 6) {
                        Text("\(total)").font(.system(size: 56, weight: .bold))
                        Text("of \(definition.maxScore)").foregroundStyle(.secondary)
                        Text(band).font(.title3.weight(.semibold)).foregroundStyle(.tint)
                    }
                    .padding(.top, 24)

                    if flaggedSafety {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("You're not alone", systemImage: "heart.fill")
                                .font(.headline).foregroundStyle(.red)
                            Text("You indicated thoughts of being better off dead or hurting yourself. Please reach out — support is available right now.")
                                .font(.subheadline)
                            NavigationLink {
                                CrisisResourcesView()
                            } label: {
                                Label("Get help now", systemImage: "lifepreserver.fill")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.red)
                        }
                        .padding()
                        .background(.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                    }

                    Text("This result is informational only and is not a diagnosis. Consider sharing it with your doctor, especially if your score is rising over time.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
            }
            .navigationTitle("Your Check-in")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { onSave(); dismiss() }.bold()
                }
            }
        }
    }
}

#Preview {
    ScreeningRunnerView(definition: .phq9)
        .modelContainer(AppSchema.makeContainer(inMemory: true))
}
