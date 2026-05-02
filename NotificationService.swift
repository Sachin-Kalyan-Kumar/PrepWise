// Services/NotificationService.swift
// Schedules local UNUserNotification reminders for upcoming study tasks.

import Foundation
import UserNotifications

final class NotificationService {
    static let shared = NotificationService()
    private init() {}

    // MARK: - Request Permission

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            print("PrepWise notifications:", granted ? "granted" : "denied")
        }
    }

    // MARK: - Schedule Reminder

    /// Schedules a notification 1 hour before a study session.
    func scheduleReminder(for task: StudyTask) {
        guard let scheduledDate = task.scheduledDate else { return }

        let content = UNMutableNotificationContent()
        content.title = "📚 Study time: \(task.subject)"
        content.body = "Topic: \(task.topic) · \(task.estimatedHours, specifier: "%.1f")h scheduled today"
        content.sound = .default

        // Fire 1 hour before scheduled time (or at 8 AM if no specific time)
        var triggerDate = Calendar.current.dateComponents([.year, .month, .day], from: scheduledDate)
        triggerDate.hour = 8
        triggerDate.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
        let request = UNNotificationRequest(identifier: task.id.uuidString, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error { print("Notification error:", error.localizedDescription) }
        }
    }

    // MARK: - Cancel

    func cancelReminder(for taskID: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [taskID.uuidString])
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
