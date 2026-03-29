import SwiftUI

// MARK: - Onboarding View

struct OnboardingView: View {
    @Binding var hasSeenOnboarding: Bool
    @State private var currentPage = 0
    @State private var notificationGranted = false

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "The Pomodoro Method",
            subtitle: "Work in focused bursts, rest intentionally.",
            body: "Francesco Cirillo's technique breaks work into 25-minute intervals separated by short breaks — maximizing deep focus while preventing burnout.",
            icon: "🍅",
            accent: Color(hex: "7B6FFF"),
            gradient: [Color(hex: "1E0F4D"), Color(hex: "0A0A1E")]
        ),
        OnboardingPage(
            title: "Your Focus Ring",
            subtitle: "Three rings, one mission.",
            body: "The inner ring counts down your session. The middle tracks your cycle. The outer shows your daily progress. All at a glance.",
            icon: "⭕",
            accent: Color(hex: "2DD4BF"),
            gradient: [Color(hex: "0D3D3A"), Color(hex: "061E1D")]
        ),
        OnboardingPage(
            title: "Stay in the Zone",
            subtitle: "Even when your phone is locked.",
            body: "Live Activities keep your timer visible on the Lock Screen and Dynamic Island. Notifications bring you back at the perfect moment.",
            icon: "🔔",
            accent: Color(hex: "FB923C"),
            gradient: [Color(hex: "3D1F00"), Color(hex: "1E0E00")]
        )
    ]

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: pages[currentPage].gradient,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.6), value: currentPage)

            VStack(spacing: 0) {
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        pageView(page, index: index)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Bottom controls
                bottomControls
                    .padding(.horizontal, 28)
                    .padding(.bottom, 48)
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: Page View

    private func pageView(_ page: OnboardingPage, index: Int) -> some View {
        VStack(spacing: 0) {
            Spacer()

            // Emoji icon in glowing circle
            ZStack {
                Circle()
                    .fill(page.accent.opacity(0.15))
                    .frame(width: 140, height: 140)

                Circle()
                    .strokeBorder(page.accent.opacity(0.3), lineWidth: 2)
                    .frame(width: 140, height: 140)

                Text(page.icon)
                    .font(.system(size: 68))
            }
            .padding(.bottom, 48)

            // Text
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)

                Text(page.subtitle)
                    .font(.system(size: 17, weight: .medium, design: .rounded))
                    .foregroundStyle(page.accent)
                    .multilineTextAlignment(.center)

                Text(page.body)
                    .font(.system(size: 15, weight: .regular))
                    .foregroundStyle(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 24)
                    .padding(.top, 4)
            }

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 8)
    }

    // MARK: Bottom Controls

    private var bottomControls: some View {
        VStack(spacing: 20) {
            // Page dots
            HStack(spacing: 8) {
                ForEach(0..<pages.count, id: \.self) { index in
                    Capsule()
                        .fill(currentPage == index ? pages[currentPage].accent : .white.opacity(0.25))
                        .frame(width: currentPage == index ? 24 : 8, height: 8)
                        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: currentPage)
                }
            }

            // Action button
            Button {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
                    if currentPage < pages.count - 1 {
                        currentPage += 1
                    } else {
                        finishOnboarding()
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    Text(currentPage < pages.count - 1 ? "Continue" : "Get Started")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                    if currentPage == pages.count - 1 {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 15, weight: .bold))
                    }
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 17)
                .background(
                    LinearGradient(
                        colors: [pages[currentPage].accent, pages[currentPage].accent.opacity(0.7)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                )
                .shadow(color: pages[currentPage].accent.opacity(0.4), radius: 12, y: 4)
            }
            .buttonStyle(.plain)
            .animation(.easeInOut(duration: 0.3), value: currentPage)

            // Skip
            if currentPage < pages.count - 1 {
                Button("Skip") {
                    withAnimation {
                        finishOnboarding()
                    }
                }
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.35))
            }
        }
    }

    // MARK: Finish

    private func finishOnboarding() {
        Task {
            _ = await NotificationService.shared.requestAuthorization()
            NotificationService.shared.registerCategories()
            hasSeenOnboarding = true
        }
    }
}

// MARK: - Onboarding Page Model

private struct OnboardingPage {
    let title: String
    let subtitle: String
    let body: String
    let icon: String
    let accent: Color
    let gradient: [Color]
}

// MARK: - Preview

#Preview {
    OnboardingView(hasSeenOnboarding: .constant(false))
}
