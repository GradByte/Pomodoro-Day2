import AppIntents
import WidgetKit

// MARK: - Duration Option (AppEnum so it can be used in Siri phrase interpolation)

enum DurationOption: Int, AppEnum {
    case fifteen  = 15
    case twentyFive = 25
    case thirty   = 30
    case fortyFive = 45
    case sixty    = 60

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Duration"

    static let caseDisplayRepresentations: [DurationOption: DisplayRepresentation] = [
        .fifteen:    "15 minutes",
        .twentyFive: "25 minutes",
        .thirty:     "30 minutes",
        .fortyFive:  "45 minutes",
        .sixty:      "60 minutes"
    ]

    var minutes: Int { rawValue }
}

// MARK: - Start Focus Session Intent

/// Exposed to Siri and the Shortcuts app.
/// "Hey Siri, start a 25-minute focus session in Focus Timer"
struct StartFocusSessionIntent: AppIntent {
    static let title: LocalizedStringResource = "Start Focus Session"
    static let description = IntentDescription(
        "Starts a Pomodoro focus session in Focus Timer Pro.",
        categoryName: "Productivity"
    )
    static let openAppWhenRun: Bool = true

    @Parameter(title: "Duration", default: .twentyFive)
    var duration: DurationOption

    @Parameter(title: "Label", default: "Focus")
    var label: String

    func perform() async throws -> some IntentResult & ProvidesDialog {
        return .result(dialog: "Starting a \(duration.minutes)-minute \(label) session. Good luck!")
    }
}

// MARK: - Stop Timer Intent

struct StopTimerIntent: AppIntent {
    static let title: LocalizedStringResource = "Stop Focus Timer"
    static let description = IntentDescription("Stops the current focus session.")
    static let openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult & ProvidesDialog {
        return .result(dialog: "Timer stopped.")
    }
}

// MARK: - App Shortcuts Provider (Siri integration)

struct FocusTimerShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartFocusSessionIntent(),
            phrases: [
                "Start a focus session in \(.applicationName)",
                "Start a \(\.$duration) focus session in \(.applicationName)",
                "Start focusing in \(.applicationName)"
            ],
            shortTitle: "Start Focus",
            systemImageName: "timer"
        )
        AppShortcut(
            intent: StopTimerIntent(),
            phrases: [
                "Stop focus timer in \(.applicationName)",
                "End my focus session in \(.applicationName)"
            ],
            shortTitle: "Stop Timer",
            systemImageName: "stop.fill"
        )
    }
}
