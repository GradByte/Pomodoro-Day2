import AppIntents
import SwiftUI
import WidgetKit

// MARK: - Control Widget

struct FocusTimerActivityControl: ControlWidget {
    static let kind: String = "GradByte.Pomodoro.FocusTimerActivity"

    var body: some ControlWidgetConfiguration {
        AppIntentControlConfiguration(
            kind: Self.kind,
            provider: FocusControlProvider()
        ) { value in
            ControlWidgetToggle(
                value.isRunning ? "Pause Timer" : "Start Focus",
                isOn: value.isRunning,
                action: ToggleFocusTimerIntent(isRunning: value.isRunning)
            ) { isRunning in
                Label(
                    isRunning ? "Focusing" : "Start",
                    systemImage: isRunning ? "pause.circle.fill" : "timer"
                )
            }
        }
        .displayName("Focus Timer")
        .description("Start or pause a focus session from Control Center.")
    }
}

// MARK: - Control Provider

extension FocusTimerActivityControl {
    struct Value {
        var isRunning: Bool
        var phase: String
        var sessionsToday: Int
    }

    struct FocusControlProvider: AppIntentControlValueProvider {
        nonisolated func previewValue(configuration: TimerControlConfiguration) -> Value {
            Value(isRunning: false, phase: "idle", sessionsToday: 0)
        }

        nonisolated func currentValue(configuration: TimerControlConfiguration) async throws -> Value {
            let data = WidgetDataStore.shared.read()
            return Value(
                isRunning: data.isRunning,
                phase: data.currentPhase,
                sessionsToday: data.dailySessions
            )
        }
    }
}

// MARK: - Control Configuration Intent

struct TimerControlConfiguration: ControlConfigurationIntent {
    static let title: LocalizedStringResource = "Focus Timer Configuration"
}

// MARK: - Toggle Intent

struct ToggleFocusTimerIntent: SetValueIntent {
    static let title: LocalizedStringResource = "Toggle Focus Timer"
    static let openAppWhenRun: Bool = true

    @Parameter(title: "Is Running")
    var value: Bool

    // Captures current state so the intent knows whether to start or pause
    var isRunning: Bool

    init() {
        self.isRunning = false
    }

    init(isRunning: Bool) {
        self.isRunning = isRunning
        self.value = !isRunning
    }

    func perform() async throws -> some IntentResult {
        // The app handles the actual logic via deep-link on open
        return .result()
    }
}
