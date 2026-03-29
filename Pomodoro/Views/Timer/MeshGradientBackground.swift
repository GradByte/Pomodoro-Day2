import SwiftUI

// MARK: - Static Phase Background
//
// A fixed MeshGradient whose colors cross-fade when the phase changes.
// No TimelineView, no animation ticker — zero CPU overhead while idle.

struct StaticPhaseBackground: View {
    let phase: SessionPhase

    var body: some View {
        MeshGradient(
            width: 3,
            height: 3,
            points: staticPoints,
            colors: flatColors
        )
        .animation(.easeInOut(duration: 1.2), value: phase)
    }

    // Fixed control-point grid — never moves
    private let staticPoints: [SIMD2<Float>] = [
        [0,   0  ], [0.5, 0  ], [1,   0  ],
        [0,   0.5], [0.5, 0.5], [1,   0.5],
        [0,   1  ], [0.5, 1  ], [1,   1  ]
    ]

    private var flatColors: [Color] {
        phase.meshColors.flatMap { $0 }
    }
}

// MARK: - Preview

#Preview {
    StaticPhaseBackground(phase: .focusing)
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
}
