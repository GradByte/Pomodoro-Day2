import SwiftUI

// MARK: - Timer View

struct TimerView: View {
    @Bindable var vm: TimerViewModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            StaticPhaseBackground(phase: vm.currentPhase)
                .ignoresSafeArea()

            RadialGradient(
                colors: [.clear, Color(hex: "0A0A0F").opacity(0.65)],
                center: .center,
                startRadius: 140,
                endRadius: 420
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                headerSection
                    .padding(.top, 8)

                Spacer()

                timeDisplay

                Spacer()

                bottomSection
                    .padding(.bottom, 16)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, 24)
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active { vm.handleForeground() }
        }
        .animation(.easeInOut(duration: 1.2), value: vm.currentPhase)
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(vm.currentPhase.displayName.uppercased())
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(vm.currentPhase.accentColor)
                    .tracking(2)

                Text("Session \(vm.sessionsCompleted + 1)")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))
            }

            Spacer()

            if vm.dailySessionsCompleted > 0 {
                Text("\(vm.dailySessionsCompleted) today")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.35))
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Time Display

    private var timeDisplay: some View {
        VStack(spacing: 16) {
            Text(vm.timeString)
                .font(.system(size: 86, weight: .thin, design: .monospaced))
                .foregroundStyle(.white)
                .shadow(color: vm.currentPhase.accentColor.opacity(0.5), radius: 24, x: 0, y: 0)
                .contentTransition(.numericText(countsDown: true))
                .animation(.linear(duration: 0.25), value: vm.timeString)

            Text(vm.selectedLabel.uppercased())
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.35))
                .tracking(3)
        }
    }

    // MARK: - Bottom Controls

    private var bottomSection: some View {
        VStack(spacing: 18) {
            LabelPickerView(vm: vm)
            ControlsView(vm: vm)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Preview

#Preview {
    TimerView(vm: TimerViewModel())
        .preferredColorScheme(.dark)
}
