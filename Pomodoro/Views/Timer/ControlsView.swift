import SwiftUI

// MARK: - Controls View

struct ControlsView: View {
    @Bindable var vm: TimerViewModel

    @State private var playPressScale: Double = 1.0

    private var isIdle: Bool { vm.currentPhase == .idle }
    private var isRunning: Bool { vm.isRunning }
    private var isPaused: Bool { vm.currentPhase == .paused }

    var body: some View {
        VStack(spacing: 24) {
            // Primary play / pause button
            playPauseButton

            // Secondary actions
            HStack(spacing: 20) {
                // Reset
                PillButton(title: "Reset", icon: "arrow.counterclockwise", color: .white.opacity(0.5)) {
                    vm.resetTimer()
                }
                .opacity(isIdle ? 0 : 1)
                .animation(.spring(response: 0.4, dampingFraction: 0.75), value: isIdle)

                // Skip
                PillButton(title: "Skip", icon: "forward.fill", color: vm.currentPhase.accentColor.opacity(0.7)) {
                    vm.skipPhase()
                }
                .opacity(isIdle ? 0 : 1)
                .animation(.spring(response: 0.4, dampingFraction: 0.75), value: isIdle)
            }
        }
    }

    // MARK: Play/Pause

    private var playPauseButton: some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                playPressScale = 0.88
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                    playPressScale = 1.0
                }
            }
            vm.togglePlayPause()
        } label: {
            ZStack {
                // Outer glow ring
                Circle()
                    .strokeBorder(
                        vm.currentPhase.accentColor.opacity(isRunning ? 0.3 : 0.15),
                        lineWidth: 2
                    )
                    .frame(width: 88, height: 88)

                // Fill
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                vm.currentPhase.accentColor,
                                vm.currentPhase.accentColor.opacity(0.7)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 72, height: 72)
                    .shadow(
                        color: vm.currentPhase.accentColor.opacity(0.5),
                        radius: isRunning ? 18 : 8,
                        x: 0,
                        y: 4
                    )

                // Icon
                Image(systemName: iconName)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(.white)
                    .contentTransition(.symbolEffect(.replace))
            }
            .scaleEffect(playPressScale)
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.5, dampingFraction: 0.75), value: vm.currentPhase)
    }

    private var iconName: String {
        switch vm.currentPhase {
        case .idle:      return "play.fill"
        case .paused:    return "play.fill"
        case .completed: return "arrow.counterclockwise"
        default:         return "pause.fill"
        }
    }
}

// MARK: - Label Picker

struct LabelPickerView: View {
    @Bindable var vm: TimerViewModel
    @State private var showPicker = false

    var body: some View {
        Button {
            showPicker = true
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "tag.fill")
                    .font(.system(size: 11, weight: .semibold))
                Text(vm.selectedLabel)
                    .font(.system(size: 12, weight: .semibold))
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .bold))
            }
            .foregroundStyle(vm.currentPhase.accentColor)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(vm.currentPhase.accentColor.opacity(0.12), in: Capsule())
        }
        .buttonStyle(.plain)
        .disabled(vm.currentPhase != .idle)
        .opacity(vm.currentPhase != .idle ? 0.5 : 1)
        .confirmationDialog("Session Label", isPresented: $showPicker) {
            ForEach(vm.sessionLabels, id: \.self) { label in
                Button(label) { vm.selectLabel(label) }
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color(hex: "0A0A0F").ignoresSafeArea()
        let vm = TimerViewModel()
        VStack(spacing: 32) {
            ControlsView(vm: vm)
            LabelPickerView(vm: vm)
        }
    }
    .preferredColorScheme(.dark)
}
