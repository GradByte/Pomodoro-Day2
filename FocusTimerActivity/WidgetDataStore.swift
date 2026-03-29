// WidgetDataStore.swift
//
// ⚠️  TARGET MEMBERSHIP — Add this file to BOTH targets:
//   • Pomodoro (main app)
//   • FocusTimerActivityExtension
//
// ⚠️  APP GROUPS — Enable in both targets:
//   Xcode → Target → Signing & Capabilities → + Capability → App Groups
//   Add group ID: group.GradByte.Pomodoro
//   Do this for BOTH the Pomodoro target AND the FocusTimerActivityExtension target.

import Foundation

// MARK: - Widget Data (persisted via App Groups UserDefaults)

public struct WidgetData: Codable {
    public var dailySessions: Int
    public var dailyGoal: Int
    public var totalFocusMinutesToday: Double
    public var currentPhase: String    // "idle", "Focus", "Short Break", "Long Break"
    public var isRunning: Bool
    public var lastUpdated: Date

    public static let placeholder = WidgetData(
        dailySessions: 0,
        dailyGoal: 8,
        totalFocusMinutesToday: 0,
        currentPhase: "idle",
        isRunning: false,
        lastUpdated: .distantPast
    )

    public init(
        dailySessions: Int,
        dailyGoal: Int,
        totalFocusMinutesToday: Double,
        currentPhase: String,
        isRunning: Bool,
        lastUpdated: Date
    ) {
        self.dailySessions = dailySessions
        self.dailyGoal = dailyGoal
        self.totalFocusMinutesToday = totalFocusMinutesToday
        self.currentPhase = currentPhase
        self.isRunning = isRunning
        self.lastUpdated = lastUpdated
    }
}

// MARK: - Store

public final class WidgetDataStore {
    public static let shared = WidgetDataStore()
    private init() {}

    private static let appGroupID  = "group.GradByte.Pomodoro"
    private static let dataKey     = "focusWidgetData"

    private var defaults: UserDefaults? {
        UserDefaults(suiteName: Self.appGroupID)
    }

    // MARK: Write (called from main app)

    public func write(_ data: WidgetData) {
        guard let defaults else { return }
        if let encoded = try? JSONEncoder().encode(data) {
            defaults.set(encoded, forKey: Self.dataKey)
        }
    }

    // MARK: Read (called from widget extension)

    public func read() -> WidgetData {
        guard
            let defaults,
            let data = defaults.data(forKey: Self.dataKey),
            let decoded = try? JSONDecoder().decode(WidgetData.self, from: data)
        else {
            return .placeholder
        }
        return decoded
    }
}
