import SwiftUI

// MARK: - Particle

private struct Particle: Identifiable {
    let id: Int
    let startX: Double
    let startY: Double
    let speed: Double
    let size: Double
    let hueOffset: Double
    let phaseOffset: Double

    static func generate(count: Int, in size: CGSize) -> [Particle] {
        (0..<count).map { index in
            Particle(
                id: index,
                startX: Double.random(in: 0...size.width),
                startY: Double.random(in: size.height * 0.4...size.height),
                speed: Double.random(in: 18...45),
                size: Double.random(in: 2...5),
                hueOffset: Double.random(in: -0.1...0.1),
                phaseOffset: Double.random(in: 0...1)
            )
        }
    }
}

// MARK: - Particle View

struct ParticleView: View {
    let accentColor: Color
    private let particleCount = 28

    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation) { timeline in
                Canvas { (context: inout GraphicsContext, size: CGSize) in
                    let particles = Particle.generate(count: particleCount, in: size)
                    let t = timeline.date.timeIntervalSinceReferenceDate

                    for particle in particles {
                        let elapsed = (t + particle.phaseOffset * 60).truncatingRemainder(dividingBy: 60)
                        let progress = elapsed / 60.0

                        let x = particle.startX + sin(progress * .pi * 2 + particle.phaseOffset) * 20
                        let y = particle.startY - progress * particle.speed * 60

                        let adjustedY = y < -particle.size
                            ? particle.startY + size.height - (abs(y) - particle.size)
                            : y

                        let opacity = opacityForProgress(progress)

                        context.fill(
                            Path(ellipseIn: CGRect(
                                x: x - particle.size / 2,
                                y: adjustedY - particle.size / 2,
                                width: particle.size,
                                height: particle.size
                            )),
                            with: .color(accentColor.opacity(opacity * 0.6))
                        )

                        // Glow halo
                        let glowSize = particle.size * 2.5
                        context.fill(
                            Path(ellipseIn: CGRect(
                                x: x - glowSize / 2,
                                y: adjustedY - glowSize / 2,
                                width: glowSize,
                                height: glowSize
                            )),
                            with: .color(accentColor.opacity(opacity * 0.12))
                        )
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
        .allowsHitTesting(false)
    }

    private func opacityForProgress(_ progress: Double) -> Double {
        // Fade in first 15%, full opacity 15–75%, fade out last 25%
        if progress < 0.15 {
            return progress / 0.15
        } else if progress < 0.75 {
            return 1.0
        } else {
            return 1.0 - (progress - 0.75) / 0.25
        }
    }
}

#Preview {
    ZStack {
        Color(hex: "0A0A0F").ignoresSafeArea()
        ParticleView(accentColor: Color(hex: "7B6FFF"))
    }
    .preferredColorScheme(.dark)
}
