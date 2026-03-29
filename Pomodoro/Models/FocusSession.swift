import Foundation
import SwiftData

@Model
final class FocusSession {
    var id: UUID
    var startedAt: Date
    var completedAt: Date?
    var plannedDuration: TimeInterval
    var actualDuration: TimeInterval
    var phaseRaw: String
    var label: String
    var wasCompleted: Bool
    var cycleNumber: Int

    init(
        id: UUID = UUID(),
        startedAt: Date = Date(),
        completedAt: Date? = nil,
        plannedDuration: TimeInterval,
        actualDuration: TimeInterval = 0,
        phase: SessionType = .focus,
        label: String = "Focus",
        wasCompleted: Bool = false,
        cycleNumber: Int = 1
    ) {
        self.id = id
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.plannedDuration = plannedDuration
        self.actualDuration = actualDuration
        self.phaseRaw = phase.rawValue
        self.label = label
        self.wasCompleted = wasCompleted
        self.cycleNumber = cycleNumber
    }

    var phase: SessionType {
        get { SessionType(rawValue: phaseRaw) ?? .focus }
        set { phaseRaw = newValue.rawValue }
    }

    var completionRate: Double {
        guard plannedDuration > 0 else { return 0 }
        return min(actualDuration / plannedDuration, 1.0)
    }

    // A session is considered completed if ≥80% of planned duration elapsed
    var meetsCompletionThreshold: Bool {
        completionRate >= 0.8
    }
}
