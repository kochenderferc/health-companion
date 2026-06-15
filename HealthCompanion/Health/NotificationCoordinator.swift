import Foundation
import SwiftData
import UserNotifications

// MARK: - Handles taps and actions on medication reminders.
// "Taken" logs an adherence event; "Snooze" re-fires in 15 minutes. Set as the
// UNUserNotificationCenter delegate at launch so it works even from a cold start.

final class NotificationCoordinator: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationCoordinator()

    /// The app's shared container, assigned at launch.
    var container: ModelContainer?

    static let categoryID = "MED_REMINDER"
    static let takenAction = "MED_TAKEN"
    static let snoozeAction = "MED_SNOOZE"

    /// Show reminders even while the app is in the foreground.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async
        -> UNNotificationPresentationOptions {
        [.banner, .sound, .list]
    }

    /// Respond to "Taken" / "Snooze" actions (or a plain tap).
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse) async {
        let request = response.notification.request
        guard let uuid = Self.medUUID(from: request.identifier) else { return }

        switch response.actionIdentifier {
        case Self.takenAction:
            await logTaken(medUUID: uuid)
        case Self.snoozeAction:
            await snooze(request: request)
        default:
            break // plain tap just opens the app
        }
    }

    // MARK: Actions

    @MainActor
    private func logTaken(medUUID: UUID) async {
        guard let context = container?.mainContext else { return }
        let descriptor = FetchDescriptor<Medication>(predicate: #Predicate { $0.uuid == medUUID })
        guard let med = try? context.fetch(descriptor).first else { return }
        context.insert(MedicationEvent(timestamp: .now, taken: true, medication: med))
        try? context.save()
    }

    private func snooze(request: UNNotificationRequest) async {
        let content = request.content.mutableCopy() as? UNMutableNotificationContent ?? UNMutableNotificationContent()
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 15 * 60, repeats: false)
        let snoozeRequest = UNNotificationRequest(
            identifier: request.identifier + "-snooze",
            content: content,
            trigger: trigger
        )
        try? await UNUserNotificationCenter.current().add(snoozeRequest)
    }

    /// Extracts the medication UUID from a "med-<uuid>-<index>" identifier.
    static func medUUID(from identifier: String) -> UUID? {
        let parts = identifier.split(separator: "-")
        // ["med", <5 uuid chunks>, <index>] — the UUID is parts[1...5].
        guard parts.count >= 6, parts[0] == "med" else { return nil }
        let uuidString = parts[1...5].joined(separator: "-")
        return UUID(uuidString: uuidString)
    }
}
