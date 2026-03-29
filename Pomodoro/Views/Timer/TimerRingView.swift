import SwiftUI

// MARK: - Timer Ring View

struct TimerRingView: View {
    let sessionProgress: Double   // inner ring: current session countdown
    let cycleProgress: Double     // middle ring: sessions in this cycle
    let dailyProgress: Double     // outer ring: daily goal
    let phase: SessionPhase

    private let outerRadius: Double = 140
    private let middleRadius: Double = 112
    private let innerRadius: Double = 84
    private let trackWidth: Double = 11

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
            Canvas { (context: inout GraphicsContext, size: CGSize) in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let t = timeline.date.timeIntervalSinceReferenceDate

                // Outer — daily goal
                drawRing(
                    context: &context,
                    center: center,
                    radius: outerRadius,
                    progress: dailyProgress,
                    color: phase.accentColor,
                    trackOpacity: 0.08,
                    strokeWidth: trackWidth,
                    glowIntensity: 0.3,
                    t: t,
                    breathePeriod: 4.5
                )

                // Middle — cycle progress
                drawRing(
                    context: &context,
                    center: center,
                    radius: middleRadius,
                    progress: cycleProgress,
                    color: phase.accentColor,
                    trackOpacity: 0.08,
                    strokeWidth: trackWidth,
                    glowIntensity: 0.5,
                    t: t,
                    breathePeriod: 3.8
                )

                // Inner — current session (main, thicker)
                drawRing(
                    context: &context,
                    center: center,
                    radius: innerRadius,
                    progress: sessionProgress,
                    color: phase.accentColor,
                    trackOpacity: 0.12,
                    strokeWidth: trackWidth + 4,
                    glowIntensity: 1.0,
                    t: t,
                    breathePeriod: 3.0
                )
            }
        }
        .frame(
            width:  (outerRadius + trackWidth) * 2 + 12,
            height: (outerRadius + trackWidth) * 2 + 12
        )
    }

    // MARK: - Ring Drawing (inout context — required since GraphicsContext methods are mutating)

    private func drawRing(
        context: inout GraphicsContext,
        center: CGPoint,
        radius: Double,
        progress: Double,
        color: Color,
        trackOpacity: Double,
        strokeWidth: Double,
        glowIntensity: Double,
        t: Double,
        breathePeriod: Double
    ) {
        // Track
        var trackPath = Path()
        trackPath.addArc(
            center: center, radius: radius,
            startAngle: .degrees(-90), endAngle: .degrees(270),
            clockwise: false
        )
        context.stroke(
            trackPath,
            with: .color(color.opacity(trackOpacity)),
            style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
        )

        guard progress > 0.001 else { return }

        let endDegrees = -90 + 360 * progress

        // Breathing glow pulse
        let breathe   = (sin(t * .pi * 2 / breathePeriod) + 1) / 2
        let glowScale = 0.65 + breathe * 0.35

        // Glow layer (wider, translucent)
        var glowPath = Path()
        glowPath.addArc(
            center: center, radius: radius,
            startAngle: .degrees(-90), endAngle: .degrees(endDegrees),
            clockwise: false
        )
        context.stroke(
            glowPath,
            with: .color(color.opacity(glowIntensity * glowScale * 0.4)),
            style: StrokeStyle(lineWidth: strokeWidth * 2.8, lineCap: .round)
        )

        // Main arc
        var arcPath = Path()
        arcPath.addArc(
            center: center, radius: radius,
            startAngle: .degrees(-90), endAngle: .degrees(endDegrees),
            clockwise: false
        )
        context.stroke(
            arcPath,
            with: .color(color.opacity(0.88 + glowScale * 0.12)),
            style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
        )
    }
}

// MARK: - Session Dots

struct SessionDotRow: View {
    let dots: [Bool]
    let accentColor: Color

    var body: some View {
        HStack(spacing: 8) {
            ForEach(Array(dots.enumerated()), id: \.offset) { _, filled in
                Circle()
                    .fill(filled ? accentColor : accentColor.opacity(0.2))
                    .frame(width: filled ? 9 : 7, height: filled ? 9 : 7)
                    .overlay(
                        Circle()
                            .strokeBorder(accentColor.opacity(0.4), lineWidth: 1)
                            .opacity(filled ? 0 : 1)
                    )
                    .shadow(color: filled ? accentColor.opacity(0.6) : .clear, radius: 4)
                    .animation(.spring(response: 0.4, dampingFraction: 0.7), value: filled)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color(hex: "0A0A0F").ignoresSafeArea()
        VStack(spacing: 24) {
            TimerRingView(
                sessionProgress: 0.65,
                cycleProgress: 0.5,
                dailyProgress: 0.375,
                phase: .focusing
            )
            SessionDotRow(
                dots: [true, true, false, false],
                accentColor: Color(hex: "7B6FFF")
            )
        }
    }
    .preferredColorScheme(.dark)
}
