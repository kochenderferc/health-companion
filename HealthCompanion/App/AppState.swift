import SwiftUI
import Observation

// MARK: - Lightweight app-wide state.
// Persists only non-sensitive UI flags in UserDefaults. No health data here.

@Observable
final class AppState {
    /// Whether the user has accepted the informational/not-diagnostic disclaimer.
    var hasAcceptedDisclaimer: Bool {
        didSet { UserDefaults.standard.set(hasAcceptedDisclaimer, forKey: Keys.disclaimer) }
    }

    /// Whether the biometric lock is enabled (defaults on for a health app).
    var lockEnabled: Bool {
        didSet { UserDefaults.standard.set(lockEnabled, forKey: Keys.lock) }
    }

    /// Runtime-only: are we currently unlocked this session?
    var isUnlocked: Bool = false

    init() {
        let defaults = UserDefaults.standard
        self.hasAcceptedDisclaimer = defaults.bool(forKey: Keys.disclaimer)
        // Default the lock ON unless the user has explicitly turned it off.
        self.lockEnabled = defaults.object(forKey: Keys.lock) as? Bool ?? true
    }

    private enum Keys {
        static let disclaimer = "hasAcceptedDisclaimer"
        static let lock = "lockEnabled"
    }
}
