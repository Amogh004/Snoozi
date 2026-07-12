import UserNotifications

/// Schedules the optional bedtime reminder — a single repeating local
/// notification at a user-chosen time. No server, no push infrastructure.
final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    private let requestID = "snoozi.bedtime.reminder"

    func requestAuthorizationIfNeeded(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .authorized, .provisional:
                DispatchQueue.main.async { completion(true) }
            case .notDetermined:
                UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
                    DispatchQueue.main.async { completion(granted) }
                }
            default:
                DispatchQueue.main.async { completion(false) }
            }
        }
    }

    func scheduleReminder(hour: Int, minute: Int) {
        cancelReminder()

        let content = UNMutableNotificationContent()
        content.title = "Snoozi"
        content.body = "Time to wind down — count a few sheep."
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: requestID, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    func cancelReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [requestID])
    }
}
