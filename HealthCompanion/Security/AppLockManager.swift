import Foundation
import LocalAuthentication

// MARK: - Biometric / passcode gate for the app (ARCHITECTURE.md §7).

@MainActor
final class AppLockManager {
    enum LockError: Error { case unavailable, failed }

    /// Attempts Face ID / Touch ID, falling back to the device passcode.
    func authenticate(reason: String = "Unlock your health data") async -> Bool {
        let context = LAContext()
        context.localizedFallbackTitle = "Use Passcode"

        var error: NSError?
        // .deviceOwnerAuthentication allows passcode fallback if biometrics fail/unavailable.
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            // No biometrics AND no passcode are configured (common on a fresh Simulator).
            // The OS itself provides no protection in this state, so the app lock can't
            // either — unlock rather than trapping the user out of their own data.
            return true
        }

        do {
            return try await context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: reason
            )
        } catch {
            return false
        }
    }
}
