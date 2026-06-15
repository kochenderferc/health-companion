import SwiftUI

// MARK: - First-run consent. Establishes the informational/not-diagnostic framing
// that the whole app depends on (ARCHITECTURE.md §1, §6).

struct DisclaimerView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Image(systemName: "heart.text.square.fill")
                        .font(.system(size: 52))
                        .foregroundStyle(.tint)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 24)

                    Text("Before you start")
                        .font(.largeTitle.bold())

                    point("This app is for information only.",
                          "It helps you organize your health and notice patterns. It does not diagnose conditions or replace a doctor.",
                          systemImage: "info.circle.fill")

                    point("Your data stays on this device.",
                          "Nothing is uploaded. There is no account and no internet connection used for your health data.",
                          systemImage: "lock.fill")

                    point("Always talk to a professional.",
                          "Use what you find here to start conversations with your doctor. In an emergency, call your local emergency number.",
                          systemImage: "stethoscope")
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
            }

            VStack(spacing: 8) {
                Button {
                    appState.hasAcceptedDisclaimer = true
                } label: {
                    Text("I understand")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding(24)
            .background(.bar)
        }
    }

    private func point(_ title: String, _ detail: String, systemImage: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(detail).font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    DisclaimerView()
        .environment(AppState())
}
