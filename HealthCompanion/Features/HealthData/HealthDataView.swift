import SwiftUI
import SwiftData

struct HealthDataView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \HealthSampleSummary.periodStart) private var summaries: [HealthSampleSummary]
    @State private var manager = HealthKitManager.shared
    @State private var rangeDays = 30

    /// Display order for the trend charts.
    private let order: [HealthMetric] = [
        .restingHeartRate, .hrv, .heartRate, .sleepDuration, .steps,
        .activeEnergy, .exerciseMinutes, .bloodOxygen, .respiratoryRate,
        .bodyMass, .stateOfMind, .mindfulMinutes,
    ]

    private var presentMetrics: [HealthMetric] {
        let present = Set(summaries.map(\.metric))
        return order.filter(present.contains)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    syncHeader

                    if presentMetrics.isEmpty {
                        ContentUnavailableView {
                            Label("No health data yet", systemImage: "heart.text.square")
                        } description: {
                            Text("Connect Apple Health to pull in trends from your iPhone and Apple Watch.")
                        }
                        .padding(.top, 40)
                    } else {
                        Picker("Range", selection: $rangeDays) {
                            Text("7 days").tag(7)
                            Text("30 days").tag(30)
                            Text("90 days").tag(90)
                        }
                        .pickerStyle(.segmented)

                        ForEach(presentMetrics) { metric in
                            MetricChartCard(metric: metric, days: rangeDays)
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Health Data")
        }
    }

    private var syncHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Apple Health", systemImage: "heart.fill")
                .font(.headline)
                .foregroundStyle(.pink)

            if !manager.isAvailable {
                Text("Health data isn't available on this device.")
                    .font(.subheadline).foregroundStyle(.secondary)
            } else {
                Text("Read-only. Your data stays on this device — nothing is uploaded.")
                    .font(.subheadline).foregroundStyle(.secondary)

                Button(action: connect) {
                    HStack {
                        if manager.isSyncing {
                            ProgressView().controlSize(.small)
                        }
                        Text(manager.isSyncing ? "Syncing…"
                             : (summaries.isEmpty ? "Connect Apple Health" : "Refresh"))
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(manager.isSyncing)

                if let lastSync = manager.lastSync {
                    Text("Last synced \(lastSync, format: .relative(presentation: .named))")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private func connect() {
        Task {
            await manager.requestAuthorization()
            await manager.refresh(into: context)
        }
    }
}

#Preview {
    HealthDataView()
        .modelContainer(AppSchema.makeContainer(inMemory: true))
}
