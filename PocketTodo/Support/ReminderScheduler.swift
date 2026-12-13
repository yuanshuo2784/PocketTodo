import Foundation
import UserNotifications

enum ReminderScheduler {
    private static let prefix = "pockettodo."

    static func identifier(for id: UUID) -> String {
        prefix + id.uuidString
    }

    static func schedule(for item: TodoItem, minutesBefore: Int) {
        guard let due = item.dueDate, !item.isDone else { return }
        let fireDate = due.addingTimeInterval(-Double(minutesBefore) * 60)
        guard fireDate.timeIntervalSinceNow > 1 else { return }

        cancel(id: item.id)
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                enqueue(item: item, fireDate: fireDate)
            case .notDetermined:
                center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
                    if granted { enqueue(item: item, fireDate: fireDate) }
                }
            default:
                break
            }
        }
    }

    static func cancel(id: UUID) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [identifier(for: id)])
    }

    static func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    private static func enqueue(item: TodoItem, fireDate: Date) {
        let content = UNMutableNotificationContent()
        content.title = item.title
        content.body = item.note.isEmpty ? "到点了，别忘这件事。" : item.note
        content.sound = .default
        content.threadIdentifier = "pockettodo"

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: fireDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: identifier(for: item.id),
            content: content,
            trigger: trigger
        )
        UNUserNotificationCenter.current().add(request)
    }
}
