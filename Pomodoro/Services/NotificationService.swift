import Foundation
import UserNotifications

// MARK: - Notification Service

@MainActor
final class NotificationService {
    static let shared = NotificationService()
    private init() {}

    private let center = UNUserNotificationCenter.current()

    var authorizationStatus: UNAuthorizationStatus = .notDetermined

    // MARK: - Permission

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            await refreshStatus()
            return granted
        } catch {
            return false
        }
    }

    func refreshStatus() async {
        let settings = await center.notificationSettings()
        authorizationStatus = settings.authorizationStatus
    }

    // MARK: - Scheduling

    func scheduleSessionEndNotification(after duration: TimeInterval, phase: SessionPhase) {
        guard authorizationStatus == .authorized else { return }

        let content = UNMutableNotificationContent()

        switch phase {
        case .focusing:
            content.title = "Focus session complete! 🎉"
            content.body  = "Time for a break. You earned it."
            content.sound = .default
            addActions(to: content, for: .focusing)
        case .shortBreak:
            content.title = "Break's over! 💪"
            content.body  = "Ready to focus again?"
            content.sound = .default
            addActions(to: content, for: .shortBreak)
        case .longBreak:
            content.title = "Long break complete! 🚀"
            content.body  = "Feeling refreshed? Let's keep going."
            content.sound = .default
            addActions(to: content, for: .longBreak)
        default:
            return
        }

        content.categoryIdentifier = categoryID(for: phase)

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(duration, 1), repeats: false)
        let request = UNNotificationRequest(identifier: "session-end-\(UUID())", content: content, trigger: trigger)

        center.add(request) { _ in }

        // 5-minute warning
        if duration > 5 * 60 {
            scheduleWarningNotification(before: duration, phase: phase)
        }
    }

    private func scheduleWarningNotification(before duration: TimeInterval, phase: SessionPhase) {
        let warningTime = duration - 5 * 60
        guard warningTime > 0 else { return }

        let content = UNMutableNotificationContent()
        content.title = "5 minutes left"
        content.body  = phase == .focusing ? "Stay focused — almost there!" : "Break ending soon."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: warningTime, repeats: false)
        let request = UNNotificationRequest(identifier: "warning-\(UUID())", content: content, trigger: trigger)
        center.add(request) { _ in }
    }

    func cancelAllPendingNotifications() {
        center.removeAllPendingNotificationRequests()
    }

    // MARK: - Categories & Actions

    func registerCategories() {
        let startBreak = UNNotificationAction(
            identifier: "START_BREAK",
            title: "Start Break",
            options: [.foreground]
        )
        let extend = UNNotificationAction(
            identifier: "EXTEND_5",
            title: "Extend 5 min",
            options: []
        )
        let endSession = UNNotificationAction(
            identifier: "END_SESSION",
            title: "End Session",
            options: [.destructive]
        )
        let startFocus = UNNotificationAction(
            identifier: "START_FOCUS",
            title: "Start Focus",
            options: [.foreground]
        )

        let focusCategory = UNNotificationCategory(
            identifier: "FOCUS_END",
            actions: [startBreak, extend, endSession],
            intentIdentifiers: []
        )
        let breakCategory = UNNotificationCategory(
            identifier: "BREAK_END",
            actions: [startFocus, endSession],
            intentIdentifiers: []
        )

        center.setNotificationCategories([focusCategory, breakCategory])
    }

    private func addActions(to content: UNMutableNotificationContent, for phase: SessionPhase) {
        content.categoryIdentifier = categoryID(for: phase)
    }

    private func categoryID(for phase: SessionPhase) -> String {
        switch phase {
        case .focusing:              return "FOCUS_END"
        case .shortBreak, .longBreak: return "BREAK_END"
        default:                     return ""
        }
    }
}
