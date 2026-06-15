import SwiftUI

// MARK: - Full detail for a single generated insight, including all its evidence.

struct InsightDetailView: View {
    let insight: GeneratedInsight
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 10) {
                        Circle().fill(severityColor(insight.severity)).frame(width: 12, height: 12)
                        Text(insight.severity.label.capitalized)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(severityColor(insight.severity))
                        Spacer()
                        Text(kindLabel).font(.caption).foregroundStyle(.secondary)
                    }

                    Text(insight.detail)
                        .font(.body)

                    if !insight.evidence.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("WHY YOU'RE SEEING THIS")
                                .font(.caption.weight(.bold)).foregroundStyle(.secondary)
                            ForEach(insight.evidence, id: \.self) { item in
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "checkmark.circle").font(.caption).foregroundStyle(.tint)
                                    Text(item).font(.subheadline)
                                }
                            }
                        }
                        .card()
                    }

                    if insight.severity == .severe {
                        NavigationLink {
                            CrisisResourcesView()
                        } label: {
                            Label("Get help now", systemImage: "lifepreserver.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.red)
                    }

                    Text("This is an observation generated from your own data — not a diagnosis. Consider discussing it with your doctor.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                .padding()
            }
            .navigationTitle(insight.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
    }

    private var kindLabel: String {
        switch insight.kind {
        case .riskFactor: "Risk factor"
        case .trend: "Trend"
        case .watchItem: "Watch item"
        case .reminder: "Reminder"
        }
    }
}
