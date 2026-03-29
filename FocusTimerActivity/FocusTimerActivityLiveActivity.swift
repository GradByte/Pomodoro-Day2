import ActivityKit
import WidgetKit
import SwiftUI

// MARK: - Live Activity Widget

struct FocusTimerActivityLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FocusTimerAttributes.self) { context in
            LockScreenLiveActivityView(context: context)
                .activityBackgroundTint(Color(hex: "0A0A0F").opacity(0.95))
                .activitySystemActionForegroundColor(.white)

        } dynamicIsland: { context in
            DynamicIsland {
                // MARK: Expanded
                DynamicIslandExpandedRegion(.leading) {
                    RingArcView(
                        progress: ringProgress(context),
                        color: accentColor(context.state.phase),
                        lineWidth: 4,
                        size: 44
                    )
                    .padding(.leading, 10)
                }

                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 3) {
                        Text(context.state.phase.uppercased())
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(accentColor(context.state.phase))
                            .tracking(1.2)
                        Text("Session \(context.state.sessionNumber)")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.white.opacity(0.55))
                    }
                    .padding(.trailing, 10)
                }

                DynamicIslandExpandedRegion(.center) {
                    if context.state.isPaused {
                        HStack(spacing: 5) {
                            Image(systemName: "pause.fill")
                                .font(.system(size: 12))
                                .foregroundStyle(.white.opacity(0.5))
                            Text("Paused")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white.opacity(0.6))
                        }
                    } else {
                        Text(context.state.endDate, style: .timer)
                            .font(.system(size: 24, weight: .bold, design: .monospaced))
                            .foregroundStyle(.white)
                            .monospacedDigit()
                            .multilineTextAlignment(.center)
                    }
                }

                DynamicIslandExpandedRegion(.bottom) {
                    HStack(spacing: 6) {
                        Image(systemName: "tag.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(accentColor(context.state.phase).opacity(0.7))
                        Text(context.attributes.taskLabel)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white.opacity(0.45))
                    }
                    .padding(.bottom, 4)
                }

            } compactLeading: {
                // MARK: Compact Leading
                RingArcView(
                    progress: ringProgress(context),
                    color: accentColor(context.state.phase),
                    lineWidth: 2.5,
                    size: 18
                )
                .padding(.leading, 4)

            } compactTrailing: {
                // MARK: Compact Trailing
                if context.state.isPaused {
                    Image(systemName: "pause.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.6))
                } else {
                    Text(context.state.endDate, style: .timer)
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white)
                        .monospacedDigit()
                        .frame(maxWidth: 52)
                }

            } minimal: {
                // MARK: Minimal
                RingArcView(
                    progress: ringProgress(context),
                    color: accentColor(context.state.phase),
                    lineWidth: 2.5,
                    size: 20
                )
            }
            .widgetURL(URL(string: "focustimer://open"))
            .keylineTint(accentColor(context.state.phase))
        }
    }

    // MARK: - Helpers

    private func ringProgress(_ context: ActivityViewContext<FocusTimerAttributes>) -> Double {
        if context.state.isPaused {
            let elapsed = context.attributes.focusDuration - context.state.pausedTimeRemaining
            return max(0, min(1, elapsed / context.attributes.focusDuration))
        }
        let remaining = context.state.endDate.timeIntervalSinceNow
        return max(0, min(1, 1.0 - remaining / context.attributes.focusDuration))
    }

    private func accentColor(_ phase: String) -> Color {
        switch phase {
        case "Focus":        return Color(hex: "7B6FFF")
        case "Short Break":  return Color(hex: "2DD4BF")
        case "Long Break":   return Color(hex: "FB923C")
        default:             return Color(hex: "7B6FFF")
        }
    }
}

// MARK: - Lock Screen / Banner View

struct LockScreenLiveActivityView: View {
    let context: ActivityViewContext<FocusTimerAttributes>

    private var accent: Color {
        switch context.state.phase {
        case "Focus":       return Color(hex: "7B6FFF")
        case "Short Break": return Color(hex: "2DD4BF")
        case "Long Break":  return Color(hex: "FB923C")
        default:            return Color(hex: "7B6FFF")
        }
    }

    private var progress: Double {
        if context.state.isPaused {
            let elapsed = context.attributes.focusDuration - context.state.pausedTimeRemaining
            return max(0, min(1, elapsed / context.attributes.focusDuration))
        }
        let remaining = context.state.endDate.timeIntervalSinceNow
        return max(0, min(1, 1.0 - remaining / context.attributes.focusDuration))
    }

    var body: some View {
        HStack(spacing: 18) {
            // Ring
            RingArcView(progress: progress, color: accent, lineWidth: 5, size: 58)

            // Info stack
            VStack(alignment: .leading, spacing: 5) {
                Text(context.state.phase.uppercased())
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(accent)
                    .tracking(1.5)

                Group {
                    if context.state.isPaused {
                        Text("Paused")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                    } else {
                        Text(context.state.endDate, style: .timer)
                            .font(.system(size: 26, weight: .bold, design: .monospaced))
                            .monospacedDigit()
                    }
                }
                .foregroundStyle(.white)

                HStack(spacing: 5) {
                    Image(systemName: "tag.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(accent.opacity(0.6))
                    Text(context.attributes.taskLabel)
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.5))
                }
            }

            Spacer()

            // Session badge
            VStack(spacing: 3) {
                Text("\(context.state.sessionNumber)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("session")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.white.opacity(0.4))
                    .tracking(0.5)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(accent.opacity(0.18), in: RoundedRectangle(cornerRadius: 12))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}

// MARK: - Shared Ring Arc View

struct RingArcView: View {
    let progress: Double
    let color: Color
    let lineWidth: CGFloat
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: max(0.02, progress))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Color Hex Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8)  & 0xFF) / 255
        let b = Double(int         & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Preview

#Preview("Lock Screen", as: .content, using: FocusTimerAttributes(
    taskLabel: "Deep Work",
    focusDuration: 25 * 60,
    cycleLength: 4
)) {
    FocusTimerActivityLiveActivity()
} contentStates: {
    FocusTimerAttributes.ContentState(
        endDate: Date().addingTimeInterval(15 * 60),
        phase: "Focus",
        sessionNumber: 2,
        isPaused: false,
        pausedTimeRemaining: 0
    )
    FocusTimerAttributes.ContentState(
        endDate: Date().addingTimeInterval(8 * 60),
        phase: "Short Break",
        sessionNumber: 2,
        isPaused: false,
        pausedTimeRemaining: 0
    )
    FocusTimerAttributes.ContentState(
        endDate: Date().addingTimeInterval(12 * 60),
        phase: "Focus",
        sessionNumber: 3,
        isPaused: true,
        pausedTimeRemaining: 12 * 60
    )
}
