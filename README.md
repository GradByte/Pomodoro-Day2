# Pomodoro — Focus Timer for iOS

A native iOS focus timer built with SwiftUI, designed around the Pomodoro Technique. The app features a polished dark UI with animated mesh gradient backgrounds, session tracking, statistics, and real-time Live Activity support on the Lock Screen and Dynamic Island.

---

## Features

### Timer
- Alternating focus sessions and short/long breaks following the Pomodoro cycle
- Configurable durations per session label (e.g., Deep Work, Reading, Coding)
- Configurable long-break interval (default: every 4 focus sessions)
- Play/pause, skip, and reset controls
- Phase-aware animated mesh gradient background that changes color per session type
- Daily session summary hint in the timer header

### Live Activities & Dynamic Island
- Real-time countdown on the Lock Screen and in the Dynamic Island while a session is running
- Displays current phase (Focus / Short Break / Long Break), session number, and a circular ring progress indicator
- Pause state reflected instantly with a static time remaining display
- Deep link back into the app via `focustimer://open`

### Notifications
- End-of-phase alerts with actionable buttons: start the next phase, extend by 5 minutes, or end the session
- Optional 5-minute warning notification before a session ends
- Actions are handled both in the foreground and background via `UNUserNotificationCenterDelegate`

### Statistics
- Weekly summary cards showing total focus time and sessions completed
- 7-day bar chart of daily focus minutes (Swift Charts)
- Session breakdown donut chart by label
- 4-week trend line chart
- Chronological session history list
- Daily streak tracker

### Settings
- Per-label focus duration steppers
- Long-break interval picker
- Ambient sound pack selector (None, Ticking, Rain, Lo-Fi) with fade in/out
- Notification preference toggle
- Option to reset all session history

### Onboarding
- Multi-step onboarding that explains the Pomodoro Technique and the app's features
- Requests notification permission at the end of the flow

---

## Architecture

The project follows a lightweight **MVVM** architecture with SwiftUI as the UI layer.

```
Pomodoro/
├── Models/
│   ├── FocusSession.swift       # SwiftData model for a recorded session
│   └── SessionPhase.swift       # Phase enum, colors, gradients, SessionType
├── ViewModels/
│   └── TimerViewModel.swift     # @Observable timer state machine, SwiftData writes, service coordination
├── Services/
│   ├── AudioService.swift       # AVAudioPlayer ambient loops with fade
│   ├── LiveActivityService.swift# ActivityKit lifecycle (start/update/end)
│   └── NotificationService.swift# UNUserNotification scheduling and category registration
└── Views/
    ├── Timer/                   # TimerView, ControlsView, TimerRingView, MeshGradientBackground, ParticleView
    ├── Stats/                   # StatsView (Swift Charts)
    ├── Settings/                # SettingsView
    ├── Onboarding/              # OnboardingView
    └── Shared/                  # GlassCard reusable component

FocusTimerActivity/              # Widget extension target
├── FocusTimerAttributes.swift   # Shared ActivityAttributes type (compiled into both targets)
├── FocusTimerActivityLiveActivity.swift  # Lock Screen + Dynamic Island UI
├── FocusTimerActivityControl.swift
├── AppIntent.swift
└── WidgetDataStore.swift        # App Group shared data store for WidgetKit
```

### Key Design Decisions

- **`TimerViewModel`** is `@Observable` and `@MainActor`, owned by `ContentView` and passed down to child views. `StatsView` reads sessions independently via `@Query`.
- **SwiftData** persists `FocusSession` records. A session is considered completed if ≥80% of the planned duration elapsed.
- **App Groups** (`group.GradByte.Pomodoro`) connect the main app and the widget extension for shared `WidgetDataStore` reads/writes.
- **`FocusTimerAttributes`** must be compiled into both the main app target and the `FocusTimerActivityExtension` target so ActivityKit can match the live activity across both processes.
- Deep links (`focustimer://start`, `focustimer://open`) and notification action identifiers (`START_BREAK`, `EXTEND_5`, `END_SESSION`, `START_FOCUS`) are routed through `NotificationCenter` to keep `AppDelegate` and `ContentView` decoupled.

---

## Requirements

| Requirement | Version |
|---|---|
| iOS | 17.0+ |
| Xcode | 15.0+ |
| Swift | 5.9+ |

Live Activities and Dynamic Island features require a **physical device** running iOS 16.1+ (iPhone 14 Pro or later for Dynamic Island). The Lock Screen Live Activity works on all supported iPhones.

---

## Getting Started

1. Clone the repository:
   ```bash
   git clone https://github.com/your-username/Pomodoro.git
   cd Pomodoro
   ```

2. Open `Pomodoro.xcodeproj` in Xcode.

3. Select your development team in the **Signing & Capabilities** tab for both the `Pomodoro` and `FocusTimerActivityExtension` targets.

4. Ensure both targets share the same App Group identifier (`group.GradByte.Pomodoro`) or update it to match your own.

5. Build and run on a simulator or a physical device.

> **Note:** Ambient audio playback requires audio files (`ticking.mp3`, `rain.mp3`, `lofi.mp3`) to be added to the app bundle manually. The app handles missing audio files gracefully.

---

## Tech Stack

| Technology | Usage |
|---|---|
| SwiftUI | All UI screens and components |
| SwiftData | Session persistence |
| Swift Charts | Statistics visualizations |
| ActivityKit | Live Activities (Lock Screen & Dynamic Island) |
| WidgetKit | Home Screen widget data pipeline |
| App Intents | Widget and shortcut integration |
| UserNotifications | End-of-phase alerts with actionable buttons |
| AVFoundation | Ambient background audio |
| UIKit (bridge) | `UIApplicationDelegateAdaptor`, notification delegate |

---

## License

This project is available under the [MIT License](LICENSE).
