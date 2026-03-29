import SwiftUI
import SwiftData
import UserNotifications
import AppIntents

@main
struct PomodoroApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([FocusSession.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(sharedModelContainer)
                .onOpenURL { url in
                    NotificationCenter.default.post(
                        name: .handleDeepLink,
                        object: nil,
                        userInfo: ["url": url]
                    )
                }
        }
    }
}

// MARK: - App Delegate

final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        NotificationService.shared.registerCategories()
        return true
    }

    // Handle notification actions in foreground
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }

    // Handle notification action taps
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        // Posting notification so ContentView / TimerViewModel can react
        let actionID = response.actionIdentifier
        NotificationCenter.default.post(
            name: .notificationActionReceived,
            object: nil,
            userInfo: ["actionID": actionID]
        )
        completionHandler()
    }
}

// MARK: - Notification Name

extension Notification.Name {
    static let notificationActionReceived = Notification.Name("notificationActionReceived")
    static let handleDeepLink             = Notification.Name("handleDeepLink")
}
