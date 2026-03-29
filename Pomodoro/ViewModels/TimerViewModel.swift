import Foundation
import SwiftUI
import SwiftData
import UIKit
import WidgetKit

// MARK: - Per-Label Durations

struct LabelDurations: Codable {
    var focus: Int = 25
    var shortBreak: Int = 5
    var longBreak: Int = 15
}

// MARK: - Timer View Model

@Observable
@MainActor
final class TimerViewModel {

    // MARK: Timer State

    var currentPhase: SessionPhase = .idle
    var timeRemaining: TimeInterval = 25 * 60
    var totalDuration: TimeInterval = 25 * 60
    var isRunning: Bool = false

    // MARK: Progress Counters

    var sessionsCompleted: Int = 0
    var currentCycleSession: Int = 0
    var dailySessionsCompleted: Int = 0

    // MARK: Session Metadata

    var selectedLabel: String = "Deep Work"
    let sessionLabels: [String] = ["Deep Work", "Reading", "Coding", "Learning", "Writing", "Planning"]

    // MARK: Settings

    var focusDuration: Int = 25
    var shortBreakDuration: Int = 5
    var longBreakDuration: Int = 15
    var longBreakInterval: Int = 4
    var selectedSoundPack: SoundPack = .none
    private(set) var labelDurationsMap: [String: LabelDurations] = [:]

    // MARK: Private

    private var timer: Timer?
    private var sessionStartDate: Date?
    private var elapsedBeforePause: TimeInterval = 0
    private var previousActivePhase: SessionPhase = .focusing
    private var currentSession: FocusSession?
    private var modelContext: ModelContext?

    // MARK: - Init

    init() {
        loadLabelDurations()
        refreshDurationsFromCurrentLabel()
    }

    // MARK: - Computed

    var progress: Double {
        guard totalDuration > 0 else { return 0 }
        return max(0, min(1, 1.0 - (timeRemaining / totalDuration)))
    }

    var timeString: String {
        let total = Int(timeRemaining)
        let minutes = total / 60
        let seconds = total % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    // MARK: - Setup

    func configure(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func syncSettings(interval: Int, soundPack: SoundPack) {
        longBreakInterval = interval
        selectedSoundPack = soundPack
    }

    // MARK: - Label Duration Management

    func durationsForLabel(_ label: String) -> LabelDurations {
        labelDurationsMap[label] ?? LabelDurations()
    }

    func updateLabelDurations(for label: String, durations: LabelDurations) {
        labelDurationsMap[label] = durations
        saveLabelDurations()
        if currentPhase == .idle && label == selectedLabel {
            refreshDurationsFromCurrentLabel()
        }
    }

    func selectLabel(_ label: String) {
        selectedLabel = label
        if currentPhase == .idle {
            refreshDurationsFromCurrentLabel()
        }
    }

    func refreshDurationsFromCurrentLabel() {
        let d = durationsForLabel(selectedLabel)
        focusDuration = d.focus
        shortBreakDuration = d.shortBreak
        longBreakDuration = d.longBreak
        if currentPhase == .idle {
            timeRemaining = TimeInterval(d.focus * 60)
            totalDuration = timeRemaining
        }
    }

    private func loadLabelDurations() {
        guard let data = UserDefaults.standard.data(forKey: "labelDurationsMap"),
              let decoded = try? JSONDecoder().decode([String: LabelDurations].self, from: data)
        else { return }
        labelDurationsMap = decoded
    }

    private func saveLabelDurations() {
        guard let data = try? JSONEncoder().encode(labelDurationsMap) else { return }
        UserDefaults.standard.set(data, forKey: "labelDurationsMap")
    }

    // MARK: - Scene Phase Handling

    func handleForeground() {
        guard isRunning, let startDate = sessionStartDate else { return }
        let elapsed = elapsedBeforePause + Date().timeIntervalSince(startDate)
        timeRemaining = max(0, totalDuration - elapsed)
        if timeRemaining <= 0 {
            completeCurrentPhase()
        }
    }

    // MARK: - Controls

    func togglePlayPause() {
        switch currentPhase {
        case .idle:
            startFocusSession()
        case .focusing, .shortBreak, .longBreak:
            pauseTimer()
        case .paused:
            resumeTimer()
        case .completed:
            resetTimer()
        }
    }

    func skipPhase() {
        guard currentPhase != .idle else { return }
        completeCurrentPhase(wasSkipped: true)
        haptic(.rigid)
    }

    func resetTimer() {
        cancelTimer()
        cancelActiveSession(wasSkipped: true)
        currentPhase = .idle
        isRunning = false
        sessionStartDate = nil
        elapsedBeforePause = 0
        AudioService.shared.stopAmbientSound()
        NotificationService.shared.cancelAllPendingNotifications()
        Task { await LiveActivityService.shared.endActivity() }
        refreshDurationsFromCurrentLabel()
        flushWidgetData()
        haptic(.light)
    }

    func extendSession(minutes: Int = 5) {
        let extensionTime = TimeInterval(minutes * 60)
        totalDuration += extensionTime
        timeRemaining += extensionTime
        if isRunning, let startDate = sessionStartDate {
            NotificationService.shared.cancelAllPendingNotifications()
            let newEnd = startDate.addingTimeInterval(totalDuration - elapsedBeforePause)
            let remaining = newEnd.timeIntervalSinceNow
            NotificationService.shared.scheduleSessionEndNotification(after: remaining, phase: currentPhase)
        }
    }

    // MARK: - Private Timer Logic

    private func startFocusSession() {
        refreshDurationsFromCurrentLabel()
        let duration = TimeInterval(focusDuration * 60)
        beginPhase(.focusing, duration: duration)
        haptic(.heavy)
    }

    private func startBreak(isLong: Bool) {
        let duration = TimeInterval(isLong ? longBreakDuration * 60 : shortBreakDuration * 60)
        let phase: SessionPhase = isLong ? .longBreak : .shortBreak
        beginPhase(phase, duration: duration)
        haptic(.medium)
    }

    private func beginPhase(_ phase: SessionPhase, duration: TimeInterval) {
        totalDuration = duration
        timeRemaining = duration
        currentPhase = phase
        previousActivePhase = phase
        isRunning = true
        sessionStartDate = Date()
        elapsedBeforePause = 0

        let session = FocusSession(
            plannedDuration: duration,
            phase: phase.sessionType,
            label: selectedLabel,
            cycleNumber: currentCycleSession + 1
        )
        currentSession = session
        modelContext?.insert(session)

        flushWidgetData()
        startTicking()

        NotificationService.shared.scheduleSessionEndNotification(after: duration, phase: phase)
        AudioService.shared.startAmbientSound(pack: selectedSoundPack)

        let endDate = Date().addingTimeInterval(duration)
        let label = selectedLabel
        let phaseDisplay = phase.displayName
        let sessionNum = sessionsCompleted + 1
        let focusDur = TimeInterval(focusDuration * 60)
        let cycleLen = longBreakInterval
        Task {
            await LiveActivityService.shared.startActivity(
                taskLabel: label,
                phase: phaseDisplay,
                endDate: endDate,
                sessionNumber: sessionNum,
                focusDuration: focusDur,
                cycleLength: cycleLen
            )
        }
    }

    private func pauseTimer() {
        guard isRunning, let startDate = sessionStartDate else { return }
        cancelTimer()

        elapsedBeforePause += Date().timeIntervalSince(startDate)
        sessionStartDate = nil
        isRunning = false
        currentPhase = .paused

        AudioService.shared.pauseAmbientSound()
        NotificationService.shared.cancelAllPendingNotifications()

        Task {
            await LiveActivityService.shared.updateActivity(
                phase: previousActivePhase.displayName,
                endDate: Date().addingTimeInterval(timeRemaining),
                sessionNumber: sessionsCompleted + 1,
                isPaused: true,
                pausedTimeRemaining: timeRemaining
            )
        }

        haptic(.medium)
    }

    private func resumeTimer() {
        guard currentPhase == .paused else { return }
        currentPhase = previousActivePhase
        isRunning = true
        sessionStartDate = Date()

        startTicking()

        AudioService.shared.resumeAmbientSound()
        NotificationService.shared.scheduleSessionEndNotification(after: timeRemaining, phase: currentPhase)

        let endDate = Date().addingTimeInterval(timeRemaining)
        Task {
            await LiveActivityService.shared.updateActivity(
                phase: currentPhase.displayName,
                endDate: endDate,
                sessionNumber: sessionsCompleted + 1,
                isPaused: false,
                pausedTimeRemaining: 0
            )
        }

        haptic(.medium)
    }

    private func completeCurrentPhase(wasSkipped: Bool = false) {
        let phaseJustCompleted = previousActivePhase
        cancelTimer()
        isRunning = false

        saveCurrentSession(wasSkipped: wasSkipped)

        if phaseJustCompleted == .focusing && !wasSkipped {
            sessionsCompleted += 1
            dailySessionsCompleted += 1
            currentCycleSession += 1
            if currentCycleSession >= longBreakInterval {
                currentCycleSession = 0
            }
        }

        flushWidgetData()
        AudioService.shared.stopAmbientSound()
        NotificationService.shared.cancelAllPendingNotifications()

        Task { await LiveActivityService.shared.endActivity() }

        if !wasSkipped {
            advanceToNextPhase(from: phaseJustCompleted)
        } else {
            currentPhase = .idle
            refreshDurationsFromCurrentLabel()
        }
    }

    private func advanceToNextPhase(from completedPhase: SessionPhase) {
        switch completedPhase {
        case .focusing:
            let isLongBreak = currentCycleSession == 0 && sessionsCompleted > 0
            startBreak(isLong: isLongBreak)
        case .shortBreak, .longBreak:
            startFocusSession()
        default:
            currentPhase = .idle
        }
    }

    private func saveCurrentSession(wasSkipped: Bool) {
        guard let session = currentSession else { return }
        let elapsed = elapsedBeforePause + (sessionStartDate.map { Date().timeIntervalSince($0) } ?? 0)
        session.actualDuration = elapsed
        session.completedAt = Date()
        session.wasCompleted = !wasSkipped && session.meetsCompletionThreshold
        try? modelContext?.save()
        currentSession = nil
        sessionStartDate = nil
        elapsedBeforePause = 0
    }

    private func cancelActiveSession(wasSkipped: Bool) {
        guard currentSession != nil else { return }
        saveCurrentSession(wasSkipped: wasSkipped)
    }

    // MARK: - Ticking

    private func startTicking() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.tick()
            }
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    private func tick() {
        guard isRunning, let startDate = sessionStartDate else { return }
        let elapsed = elapsedBeforePause + Date().timeIntervalSince(startDate)
        let remaining = max(0, totalDuration - elapsed)
        timeRemaining = remaining

        if remaining <= 0 {
            completeCurrentPhase()
        }
    }

    private func cancelTimer() {
        timer?.invalidate()
        timer = nil
    }

    // MARK: - Widget Data Sync

    func flushWidgetData() {
        let data = WidgetData(
            dailySessions: dailySessionsCompleted,
            dailyGoal: 8,
            totalFocusMinutesToday: Double(dailySessionsCompleted) * Double(focusDuration),
            currentPhase: currentPhase.displayName,
            isRunning: isRunning,
            lastUpdated: Date()
        )
        WidgetDataStore.shared.write(data)
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: - Haptics

    private func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }
}
