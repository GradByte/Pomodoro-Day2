import SwiftUI
import SwiftData

// MARK: - Content View

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @State private var vm = TimerViewModel()
    @State private var selectedTab: AppTab = .timer

    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding: Bool = false

    // Settings — read once on launch, kept in sync with ViewModel
    @AppStorage("longBreakInterval")  private var longBreakInterval: Int = 4
    @AppStorage("soundPack")          private var soundPackRaw: String = SoundPack.none.rawValue

    enum AppTab: String { case timer, stats, settings }

    var body: some View {
        Group {
            if !hasSeenOnboarding {
                OnboardingView(hasSeenOnboarding: $hasSeenOnboarding)
                    .transition(.asymmetric(
                        insertion: .opacity,
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
            } else {
                mainTabView
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .opacity
                    ))
            }
        }
        .animation(.easeInOut(duration: 0.5), value: hasSeenOnboarding)
        .onAppear {
            vm.configure(modelContext: modelContext)
            syncVMSettings()
        }
        .onReceive(NotificationCenter.default.publisher(for: .handleDeepLink)) { note in
            guard let url = note.userInfo?["url"] as? URL else { return }
            handleDeepLink(url)
        }
        .onReceive(NotificationCenter.default.publisher(for: .notificationActionReceived)) { note in
            guard let actionID = note.userInfo?["actionID"] as? String else { return }
            handleNotificationAction(actionID)
        }
    }

    // MARK: - Native Tab View

    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            Tab("Focus", systemImage: "timer", value: AppTab.timer) {
                TimerView(vm: vm)
            }
            Tab("Stats", systemImage: "chart.bar.fill", value: AppTab.stats) {
                StatsView()
            }
            Tab("Settings", systemImage: "gearshape.fill", value: AppTab.settings) {
                SettingsView(vm: vm)
            }
        }
        // Reactive accent follows the current phase color
        .tint(vm.currentPhase.accentColor)
        // Dark frosted-glass tab bar consistent with the app background
        .toolbarBackground(.ultraThinMaterial, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
    }

    // MARK: - Deep Link & Notification Actions

    private func handleDeepLink(_ url: URL) {
        guard let host = url.host else { return }
        selectedTab = .timer
        switch host {
        case "start":
            if vm.currentPhase == .idle { vm.togglePlayPause() }
        case "open":
            break
        default:
            break
        }
    }

    private func handleNotificationAction(_ actionID: String) {
        switch actionID {
        case "START_BREAK":
            selectedTab = .timer
            if vm.currentPhase == .idle { vm.togglePlayPause() }
        case "EXTEND_5":
            vm.extendSession(minutes: 5)
        case "END_SESSION":
            vm.resetTimer()
        case "START_FOCUS":
            selectedTab = .timer
            if vm.currentPhase == .idle { vm.togglePlayPause() }
        default:
            break
        }
    }

    private func syncVMSettings() {
        vm.syncSettings(
            interval: longBreakInterval,
            soundPack: SoundPack(rawValue: soundPackRaw) ?? .none
        )
    }
}

// MARK: - Preview

#Preview {
    ContentView()
        .modelContainer(for: FocusSession.self, inMemory: true)
        .preferredColorScheme(.dark)
}
