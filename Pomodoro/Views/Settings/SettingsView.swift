import SwiftUI
import SwiftData

// MARK: - Settings View

struct SettingsView: View {
    @Bindable var vm: TimerViewModel
    @Environment(\.modelContext) private var modelContext

    // General settings
    @AppStorage("longBreakInterval")    private var longBreakInterval: Int = 4
    @AppStorage("soundPack")            private var soundPackRaw: String = SoundPack.none.rawValue
    @AppStorage("notificationsEnabled") private var notificationsEnabled: Bool = true

    @State private var configLabel: String = "Deep Work"
    @State private var showResetConfirmation = false

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 20) {
                    labelTimersSection
                    generalSection
                    soundSection
                    notificationSection
                    dataSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
            .scrollIndicators(.hidden)
            .background(Color(hex: "0A0A0F"))
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color(hex: "0A0A0F"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .onChange(of: longBreakInterval) { syncSettings() }
        .onChange(of: soundPackRaw)      { syncSettings() }
        .task { await NotificationService.shared.refreshStatus() }
    }

    // MARK: - Label Timers

    private var labelTimersSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Timers per Label")

                labelChipRow

                Divider()
                    .background(.white.opacity(0.08))

                DurationStepper(
                    label: "Focus",
                    value: focusBinding,
                    range: 1...90,
                    unit: "min"
                )
                Divider()
                    .background(.white.opacity(0.08))
                    .padding(.vertical, 4)
                DurationStepper(
                    label: "Short Break",
                    value: shortBreakBinding,
                    range: 1...30,
                    unit: "min"
                )
                Divider()
                    .background(.white.opacity(0.08))
                    .padding(.vertical, 4)
                DurationStepper(
                    label: "Long Break",
                    value: longBreakBinding,
                    range: 1...60,
                    unit: "min"
                )
            }
        }
    }

    private var labelChipRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(vm.sessionLabels, id: \.self) { label in
                    Button {
                        configLabel = label
                    } label: {
                        Text(label)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(configLabel == label ? .white : .white.opacity(0.45))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(
                                configLabel == label
                                    ? Color(hex: "7B6FFF")
                                    : Color.white.opacity(0.07),
                                in: Capsule()
                            )
                    }
                    .buttonStyle(.plain)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configLabel)
                }
            }
        }
    }

    // MARK: - General

    private var generalSection: some View {
        GlassCard {
            VStack(spacing: 0) {
                SectionHeader(title: "General")
                    .padding(.bottom, 16)

                DurationStepper(
                    label: "Long Break After",
                    value: $longBreakInterval,
                    range: 2...8,
                    unit: "sessions"
                )
            }
        }
    }

    // MARK: - Sound

    private var soundSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Ambient Sound")

                ForEach(SoundPack.allCases) { pack in
                    Button {
                        soundPackRaw = pack.rawValue
                        AudioService.shared.startAmbientSound(pack: pack)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: soundIcon(for: pack))
                                .font(.system(size: 15))
                                .foregroundStyle(Color(hex: "7B6FFF"))
                                .frame(width: 28)
                            Text(pack.rawValue)
                                .font(.system(size: 15))
                                .foregroundStyle(.white)
                            Spacer()
                            if soundPackRaw == pack.rawValue {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color(hex: "7B6FFF"))
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(.plain)

                    if pack != SoundPack.allCases.last {
                        Divider()
                            .background(.white.opacity(0.08))
                            .padding(.vertical, 4)
                    }
                }
            }
        }
    }

    // MARK: - Notifications

    private var notificationSection: some View {
        GlassCard {
            VStack(spacing: 0) {
                SectionHeader(title: "Notifications")
                    .padding(.bottom, 16)

                ToggleRow(
                    label: "Session Alerts",
                    subtitle: "Notify when a phase starts or ends",
                    icon: "bell.badge.fill",
                    isOn: $notificationsEnabled
                )

                if NotificationService.shared.authorizationStatus != .authorized {
                    HStack(spacing: 10) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                        Text("Notifications are disabled. Enable them in Settings.")
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    .padding(12)
                    .background(.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                    .padding(.top, 12)
                }
            }
        }
    }

    // MARK: - Data

    private var dataSection: some View {
        GlassCard {
            Button {
                showResetConfirmation = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "trash.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(.red)
                        .frame(width: 28)
                    Text("Reset All Data")
                        .font(.system(size: 15))
                        .foregroundStyle(.red)
                    Spacer()
                }
            }
            .buttonStyle(.plain)
        }
        .confirmationDialog(
            "Reset all session data?",
            isPresented: $showResetConfirmation,
            titleVisibility: .visible
        ) {
            Button("Reset Everything", role: .destructive) { resetAllData() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete all your focus sessions and cannot be undone.")
        }
    }

    // MARK: - Per-Label Bindings

    private var focusBinding: Binding<Int> {
        Binding(
            get: { vm.durationsForLabel(configLabel).focus },
            set: { newVal in
                var d = vm.durationsForLabel(configLabel)
                d.focus = newVal
                vm.updateLabelDurations(for: configLabel, durations: d)
            }
        )
    }

    private var shortBreakBinding: Binding<Int> {
        Binding(
            get: { vm.durationsForLabel(configLabel).shortBreak },
            set: { newVal in
                var d = vm.durationsForLabel(configLabel)
                d.shortBreak = newVal
                vm.updateLabelDurations(for: configLabel, durations: d)
            }
        )
    }

    private var longBreakBinding: Binding<Int> {
        Binding(
            get: { vm.durationsForLabel(configLabel).longBreak },
            set: { newVal in
                var d = vm.durationsForLabel(configLabel)
                d.longBreak = newVal
                vm.updateLabelDurations(for: configLabel, durations: d)
            }
        )
    }

    // MARK: - Helpers

    private func syncSettings() {
        vm.syncSettings(
            interval: longBreakInterval,
            soundPack: SoundPack(rawValue: soundPackRaw) ?? .none
        )
    }

    private func resetAllData() {
        do {
            try modelContext.delete(model: FocusSession.self)
            try modelContext.save()
        } catch {}
    }

    private func soundIcon(for pack: SoundPack) -> String {
        switch pack {
        case .none:    return "speaker.slash.fill"
        case .ticking: return "clock.fill"
        case .rain:    return "cloud.rain.fill"
        case .lofi:    return "music.note"
        }
    }
}

// MARK: - Duration Stepper

struct DurationStepper: View {
    let label: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    let unit: String

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 15))
                .foregroundStyle(.white)

            Spacer()

            HStack(spacing: 16) {
                Button {
                    if value > range.lowerBound { value -= 1 }
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(value > range.lowerBound ? Color(hex: "7B6FFF") : .white.opacity(0.2))
                }
                .buttonStyle(.plain)

                var attributed: AttributedString {
                    var valueStr = AttributedString("\(value)")
                    valueStr.font = .system(.body, design: .monospaced, weight: .semibold)
                    valueStr.foregroundColor = .primary // or UIColor.label

                    var unitStr = AttributedString(" \(unit)")
                    unitStr.font = .system(.footnote)
                    unitStr.foregroundColor = UIColor.secondaryLabel

                    return valueStr + unitStr
                }

                // Usage
                Text(attributed)
                    .frame(minWidth: 28, alignment: .center)

                Button {
                    if value < range.upperBound { value += 1 }
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(value < range.upperBound ? Color(hex: "7B6FFF") : .white.opacity(0.2))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Toggle Row

struct ToggleRow: View {
    let label: String
    let subtitle: String
    let icon: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(Color(hex: "7B6FFF"))
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 15))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.4))
            }

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(Color(hex: "7B6FFF"))
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Preview

#Preview {
    SettingsView(vm: TimerViewModel())
        .modelContainer(for: FocusSession.self, inMemory: true)
        .preferredColorScheme(.dark)
}
