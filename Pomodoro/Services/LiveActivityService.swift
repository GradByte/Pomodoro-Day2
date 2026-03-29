import ActivityKit
import Foundation

// MARK: - Live Activity Service

@MainActor
final class LiveActivityService {
    static let shared = LiveActivityService()
    private init() {}

    private var currentActivity: Activity<FocusTimerAttributes>?

    var isSupported: Bool {
        ActivityAuthorizationInfo().areActivitiesEnabled
    }

    // MARK: - Start

    func startActivity(
        taskLabel: String,
        phase: String,
        endDate: Date,
        sessionNumber: Int,
        focusDuration: TimeInterval,
        cycleLength: Int
    ) async {
        guard isSupported else { return }

        // Always end any running activity before starting a new one
        await endActivity()

        let attributes = FocusTimerAttributes(
            taskLabel: taskLabel,
            focusDuration: focusDuration,
            cycleLength: cycleLength
        )
        let state = FocusTimerAttributes.ContentState(
            endDate: endDate,
            phase: phase,
            sessionNumber: sessionNumber,
            isPaused: false,
            pausedTimeRemaining: 0
        )

        do {
            let activity = try Activity.request(
                attributes: attributes,
                content: .init(state: state, staleDate: endDate.addingTimeInterval(60)),
                pushType: nil
            )
            currentActivity = activity
        } catch {
            // Simulator doesn't support Live Activities; physical device required
        }
    }

    // MARK: - Update

    func updateActivity(
        phase: String,
        endDate: Date,
        sessionNumber: Int,
        isPaused: Bool,
        pausedTimeRemaining: TimeInterval
    ) async {
        let state = FocusTimerAttributes.ContentState(
            endDate: endDate,
            phase: phase,
            sessionNumber: sessionNumber,
            isPaused: isPaused,
            pausedTimeRemaining: pausedTimeRemaining
        )
        await currentActivity?.update(
            .init(state: state, staleDate: endDate.addingTimeInterval(60))
        )
    }

    // MARK: - End

    func endActivity() async {
        guard let activity = currentActivity else { return }
        await activity.end(dismissalPolicy: .immediate)
        currentActivity = nil
    }
}
