// FocusTimerAttributes.swift
//
// ⚠️  TARGET MEMBERSHIP — Add this file to BOTH targets:
//   • Pomodoro (main app)
//   • FocusTimerActivityExtension
// Select the file in Xcode → File Inspector → check both boxes under "Target Membership"
//
// This ensures ActivityKit can match the Live Activity created by the app
// with the widget view rendered by the extension (they must share the exact same type).

import Foundation
import ActivityKit

public struct FocusTimerAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        /// System date when the current phase ends (used by Text(endDate, style: .timer))
        public var endDate: Date
        /// "Focus" | "Short Break" | "Long Break"
        public var phase: String
        public var sessionNumber: Int
        public var isPaused: Bool
        /// Seconds remaining when paused (drives the static display while paused)
        public var pausedTimeRemaining: TimeInterval

        public init(
            endDate: Date,
            phase: String,
            sessionNumber: Int,
            isPaused: Bool,
            pausedTimeRemaining: TimeInterval
        ) {
            self.endDate = endDate
            self.phase = phase
            self.sessionNumber = sessionNumber
            self.isPaused = isPaused
            self.pausedTimeRemaining = pausedTimeRemaining
        }
    }

    public var taskLabel: String
    /// Full planned duration of the phase (seconds) — used to derive progress
    public var focusDuration: TimeInterval
    public var cycleLength: Int

    public init(taskLabel: String, focusDuration: TimeInterval, cycleLength: Int) {
        self.taskLabel = taskLabel
        self.focusDuration = focusDuration
        self.cycleLength = cycleLength
    }
}
