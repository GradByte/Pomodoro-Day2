import WidgetKit
import SwiftUI
import AppIntents

// MARK: - Configuration Intent

struct FocusWidgetIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Focus Timer Widget"
    static let description = IntentDescription("Shows your daily focus progress.")
}

// MARK: - Timeline Entry

struct FocusEntry: TimelineEntry {
    let date: Date
    let data: WidgetData
}

// MARK: - Timeline Provider

struct FocusWidgetProvider: AppIntentTimelineProvider {
    nonisolated func placeholder(in context: Context) -> FocusEntry {
        FocusEntry(date: .now, data: .placeholder)
    }

    nonisolated func snapshot(
        for configuration: FocusWidgetIntent,
        in context: Context
    ) async -> FocusEntry {
        FocusEntry(date: .now, data: WidgetDataStore.shared.read())
    }

    nonisolated func timeline(
        for configuration: FocusWidgetIntent,
        in context: Context
    ) async -> Timeline<FocusEntry> {
        let data = WidgetDataStore.shared.read()
        let entry = FocusEntry(date: .now, data: data)
        // Refresh every 15 minutes
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 15, to: .now) ?? .now
        return Timeline(entries: [entry], policy: .after(nextRefresh))
    }
}

// MARK: - Widget Definition

struct FocusTimerActivity: Widget {
    let kind: String = "GradByte.Pomodoro.FocusWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: FocusWidgetIntent.self,
            provider: FocusWidgetProvider()
        ) { entry in
            FocusWidgetEntryView(entry: entry)
                .containerBackground(Color(hex: "0A0A0F"), for: .widget)
        }
        .configurationDisplayName("Focus Timer")
        .description("Track your daily focus progress at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

// MARK: - Entry View Router

struct FocusWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: FocusEntry

    var body: some View {
        switch family {
        case .systemSmall:  FocusSmallWidget(data: entry.data)
        case .systemMedium: FocusMediumWidget(data: entry.data)
        default:            FocusSmallWidget(data: entry.data)
        }
    }
}

// MARK: - Small Widget

struct FocusSmallWidget: View {
    let data: WidgetData

    private var accent: Color {
        phaseAccent(data.currentPhase)
    }

    private var progress: Double {
        guard data.dailyGoal > 0 else { return 0 }
        return min(Double(data.dailySessions) / Double(data.dailyGoal), 1.0)
    }

    var body: some View {
        Link(destination: URL(string: "focustimer://start")!) {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: phaseGradient(data.currentPhase),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 10) {
                    // Ring
                    ZStack {
                        RingArcView(progress: progress, color: accent, lineWidth: 5, size: 72)

                        VStack(spacing: 2) {
                            Text("\(data.dailySessions)")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                            Text("/ \(data.dailyGoal)")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(.white.opacity(0.45))
                        }
                    }

                    // Status label
                    Text(statusText)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(accent)
                        .tracking(0.5)
                        .lineLimit(1)
                }
                .padding(16)
            }
        }
    }

    private var statusText: String {
        if data.isRunning { return data.currentPhase.uppercased() }
        if data.dailySessions >= data.dailyGoal { return "GOAL MET 🎉" }
        return "TAP TO START"
    }
}

// MARK: - Medium Widget

struct FocusMediumWidget: View {
    let data: WidgetData

    private var accent: Color { phaseAccent(data.currentPhase) }

    private var dailyProgress: Double {
        guard data.dailyGoal > 0 else { return 0 }
        return min(Double(data.dailySessions) / Double(data.dailyGoal), 1.0)
    }

    var body: some View {
        Link(destination: URL(string: "focustimer://start")!) {
            ZStack {
                LinearGradient(
                    colors: phaseGradient(data.currentPhase),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                HStack(spacing: 20) {
                    // Ring
                    ZStack {
                        RingArcView(progress: dailyProgress, color: accent, lineWidth: 6, size: 90)

                        VStack(spacing: 2) {
                            Text("\(data.dailySessions)")
                                .font(.system(size: 26, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                            Text("sessions")
                                .font(.system(size: 10))
                                .foregroundStyle(.white.opacity(0.4))
                        }
                    }

                    // Stats column
                    VStack(alignment: .leading, spacing: 10) {
                        // Status pill
                        Text(data.isRunning ? data.currentPhase.uppercased() : "READY")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(accent)
                            .tracking(1.2)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(accent.opacity(0.18), in: Capsule())

                        // Focus time today
                        VStack(alignment: .leading, spacing: 2) {
                            Text(formatMinutes(data.totalFocusMinutesToday))
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                            Text("focus today")
                                .font(.system(size: 10))
                                .foregroundStyle(.white.opacity(0.4))
                        }

                        // Goal progress bar
                        VStack(alignment: .leading, spacing: 4) {
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule()
                                        .fill(accent.opacity(0.15))
                                        .frame(height: 4)
                                    Capsule()
                                        .fill(accent)
                                        .frame(width: geo.size.width * dailyProgress, height: 4)
                                }
                            }
                            .frame(height: 4)

                            Text("\(data.dailySessions) of \(data.dailyGoal) sessions")
                                .font(.system(size: 9))
                                .foregroundStyle(.white.opacity(0.35))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
            }
        }
    }

    private func formatMinutes(_ minutes: Double) -> String {
        let h = Int(minutes) / 60
        let m = Int(minutes) % 60
        if h > 0 { return "\(h)h \(m)m" }
        return "\(m)m"
    }
}

// MARK: - Phase Helpers (shared across widget views)

private func phaseAccent(_ phase: String) -> Color {
    switch phase {
    case "Focus":       return Color(hex: "7B6FFF")
    case "Short Break": return Color(hex: "2DD4BF")
    case "Long Break":  return Color(hex: "FB923C")
    default:            return Color(hex: "7B6FFF")
    }
}

private func phaseGradient(_ phase: String) -> [Color] {
    switch phase {
    case "Focus":       return [Color(hex: "1E0F4D"), Color(hex: "0A0A1E")]
    case "Short Break": return [Color(hex: "0D3D3A"), Color(hex: "061E1D")]
    case "Long Break":  return [Color(hex: "3D1F00"), Color(hex: "1E0E00")]
    default:            return [Color(hex: "151530"), Color(hex: "0A0A1E")]
    }
}

// MARK: - Previews

#Preview(as: .systemSmall) {
    FocusTimerActivity()
} timeline: {
    FocusEntry(date: .now, data: WidgetData(
        dailySessions: 3, dailyGoal: 8,
        totalFocusMinutesToday: 75,
        currentPhase: "Focus", isRunning: true,
        lastUpdated: .now
    ))
    FocusEntry(date: .now, data: WidgetData(
        dailySessions: 8, dailyGoal: 8,
        totalFocusMinutesToday: 200,
        currentPhase: "idle", isRunning: false,
        lastUpdated: .now
    ))
}

#Preview(as: .systemMedium) {
    FocusTimerActivity()
} timeline: {
    FocusEntry(date: .now, data: WidgetData(
        dailySessions: 5, dailyGoal: 8,
        totalFocusMinutesToday: 125,
        currentPhase: "Short Break", isRunning: true,
        lastUpdated: .now
    ))
}
