import SwiftUI

// MARK: - Top-level gate: disclaimer consent → biometric lock → main tabs.

struct RootView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if !appState.hasAcceptedDisclaimer {
                DisclaimerView()
            } else if appState.lockEnabled && !appState.isUnlocked {
                LockView()
            } else {
                MainTabView()
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            // Re-lock whenever the app leaves the foreground.
            if newPhase != .active && appState.lockEnabled {
                appState.isUnlocked = false
            }
        }
    }
}

struct LockView: View {
    @Environment(AppState.self) private var appState
    @State private var isAuthenticating = false
    private let lock = AppLockManager()

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 56))
                .foregroundStyle(.tint)
            Text("Your health data is private")
                .font(.title2.bold())
            Text("Unlock with Face ID or your passcode to continue.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button(action: unlock) {
                Label("Unlock", systemImage: "faceid")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(isAuthenticating)
        }
        .padding(40)
        .task { unlock() }
    }

    private func unlock() {
        guard !isAuthenticating else { return }
        isAuthenticating = true
        Task {
            let ok = await lock.authenticate()
            appState.isUnlocked = ok
            isAuthenticating = false
        }
    }
}

#Preview {
    RootView()
        .environment(AppState())
        .modelContainer(AppSchema.makeContainer(inMemory: true))
}
