import Foundation
import UserNotifications

/// Morning "what to wear" nudge (4.2.1) — head apps have no morning hook.
enum NotificationService {
    static func requestAuth() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }
    static func scheduleMorning(hour: Int = 7, minute: Int = 30) {
        let c = UNUserNotificationCenter.current()
        c.removePendingNotificationRequests(withIdentifiers: ["wearly.morning"])
        let content = UNMutableNotificationContent()
        content.title = "Good morning ☀️"
        content.body = "See what to wear today — picked for the weather."
        content.sound = .default
        var dc = DateComponents(); dc.hour = hour; dc.minute = minute
        let t = UNCalendarNotificationTrigger(dateMatching: dc, repeats: true)
        c.add(UNNotificationRequest(identifier: "wearly.morning", content: content, trigger: t))
    }
    static func cancelMorning() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["wearly.morning"])
    }
}
