import Foundation
import UserNotifications

/// Convenience alerts only — enforcement is ManagedSettings (spec §18).
/// Triggers use absolute offsets from the session's end date; identifiers
/// are stable so rescheduling after "+15 minutes" is an exact replace.
struct NotificationScheduler {
    func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        return (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    func scheduleSessionNotifications(for session: ActiveSession,
                                      settings: ParentSettings,
                                      now: Date = Date()) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: NotificationID.all)

        if settings.notifyWarnings {
            for minutes in settings.warningMinutes {
                let fireDate = session.endDate.addingTimeInterval(TimeInterval(-minutes * 60))
                let interval = fireDate.timeIntervalSince(now)
                guard interval > 1 else { continue }

                let content = UNMutableNotificationContent()
                content.title = "Screen Sessions"
                content.body = minutes == 1
                    ? "1 minute left in this session."
                    : "\(minutes) minutes left in this session."
                content.sound = .default

                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
                center.add(UNNotificationRequest(
                    identifier: NotificationID.warning(minutes: minutes),
                    content: content,
                    trigger: trigger
                ))
            }
        }

        if settings.notifyOnComplete {
            let interval = session.endDate.timeIntervalSince(now)
            if interval > 1 {
                let content = UNMutableNotificationContent()
                content.title = "Session Complete"
                content.body = "Screen time finished — see you next session!"
                content.sound = .default

                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
                center.add(UNNotificationRequest(
                    identifier: NotificationID.complete,
                    content: content,
                    trigger: trigger
                ))
            }
        }
    }

    func cancelAll() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: NotificationID.all)
    }
}
