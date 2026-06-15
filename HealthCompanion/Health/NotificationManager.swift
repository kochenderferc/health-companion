import Foundation
import SwiftData
import UserNotifications

// MARK: - Local medication reminders (ARCHITECTURE.md §5.2).
// On-device only — UNUserNotificationCenter, no server/push. Reminders are
// supported for daily (1–4×/day) and weekly frequencies; PRN and irregular
// schedules don't get automatic reminders.

@MainActor
enum NotificationManager {
    private static var center: UNUserNotificationCenter { .current() }

    /// Call once at launch: registers the interactive category and the delegate.
    static func configure(container: ModelContainer) {
        NotificationCoordinator.shared.container = container
        center.delegate = NotificationCoordinator.shared

        let taken = UNNotificationAction(identifier: NotificationCoordinator.takenAction,
                                         title: "Taken", options: [])
        let snooze = UNNotificationAction(identifier: NotificationCoordinator.snoozeAction,
                                          title: "Snooze 15 min", options: [])
        let category = UNNotificationCategory(identifier: NotificationCoordinator.categoryID,
                                              actions: [taken, snooze],
                                              intentIdentifiers: [], options: [])
        center.setNotificationCategories([category])
    }

    @discardableResult
    static func requestAuthorization() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    /// Whether the given frequency supports scheduled reminders.
    static func supportsReminders(_ frequency: MedicationFrequency) -> Bool {
        switch frequency {
        case .onceDaily, .twiceDaily, .threeTimesDaily, .fourTimesDaily, .weekly: true
        default: false
        }
    }

    /// Sensible default times for a daily frequency.
    static func defaultTimes(for frequency: MedicationFrequency) -> [Date] {
        let hours: [Int]
        switch frequency {
        case .onceDaily: hours = [9]
        case .twiceDaily: hours = [9, 21]
        case .threeTimesDaily: hours = [8, 14, 20]
        case .fourTimesDaily: hours = [8, 12, 16, 20]
        default: hours = [9]
        }
        let cal = Calendar.current
        return hours.compactMap { cal.date(bySettingHour: $0, minute: 0, second: 0, of: .now) }
    }

    static func reschedule(_ med: Medication) async {
        cancel(med)
        guard med.reminderEnabled, med.isActive, supportsReminders(med.frequency) else { return }
        guard await requestAuthorization() else { return }

        let content = UNMutableNotificationContent()
        content.title = "Time to take \(med.name)"
        let dose = "\(med.dose) \(med.unit)".trimmingCharacters(in: .whitespaces)
        content.body = dose.isEmpty
            ? "Medication reminder"
            : "Take \(dose)\(med.withFood ? " with food" : "")"
        content.sound = .default
        content.categoryIdentifier = NotificationCoordinator.categoryID

        let cal = Calendar.current

        switch med.frequency {
        case .weekly:
            guard let time = med.reminderTimes.first else { return }
            var comps = cal.dateComponents([.hour, .minute], from: time)
            comps.weekday = med.reminderWeekday
            await add(comps, content: content, id: requestID(med, 0))
        default: // daily frequencies
            for (index, time) in med.reminderTimes.enumerated() {
                let comps = cal.dateComponents([.hour, .minute], from: time)
                await add(comps, content: content, id: requestID(med, index))
            }
        }
    }

    static func cancel(_ med: Medication) {
        let ids = (0..<8).map { requestID(med, $0) }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }

    private static func add(_ components: DateComponents, content: UNNotificationContent, id: String) async {
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        try? await center.add(request)
    }

    private static func requestID(_ med: Medication, _ index: Int) -> String {
        "med-\(med.uuid.uuidString)-\(index)"
    }
}
