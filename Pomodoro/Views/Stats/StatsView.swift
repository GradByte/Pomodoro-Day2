import SwiftUI
import Charts
import SwiftData

// MARK: - Stats View

struct StatsView: View {
    @Query(sort: \FocusSession.startedAt, order: .reverse) private var allSessions: [FocusSession]
    @State private var selectedTab: StatsTab = .week

    enum StatsTab: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case history = "History"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 24) {
                    summaryCards
                    tabPicker
                    switch selectedTab {
                    case .week:    weekCharts
                    case .month:   monthCharts
                    case .history: historyList
                    }
                    StreakCardView(streak: currentDailyStreak)
                        .padding(.bottom, 16)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
            .scrollIndicators(.hidden)
            .background(Color(hex: "0A0A0F"))
            .navigationTitle("Focus Stats")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color(hex: "0A0A0F"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    // MARK: Tab Picker

    private var tabPicker: some View {
        HStack(spacing: 0) {
            ForEach(StatsTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                        selectedTab = tab
                    }
                } label: {
                    Text(tab.rawValue)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(selectedTab == tab ? .white : .white.opacity(0.4))
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(
                            selectedTab == tab
                                ? Color(hex: "7B6FFF").opacity(0.2)
                                : .clear,
                            in: RoundedRectangle(cornerRadius: 10)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
    }

    // MARK: Summary Cards

    private var summaryCards: some View {
        let stats = weekStats
        return LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCard(
                title: "Focus Time",
                value: formatDuration(stats.totalFocusTime),
                subtitle: "This week",
                icon: "timer",
                iconColor: Color(hex: "7B6FFF")
            )
            StatCard(
                title: "Sessions",
                value: "\(stats.completedSessions)",
                subtitle: "Completed",
                icon: "checkmark.circle.fill",
                iconColor: Color(hex: "4ADE80")
            )
            StatCard(
                title: "Best Streak",
                value: "\(stats.longestStreak)",
                subtitle: "Consecutive",
                icon: "bolt.fill",
                iconColor: Color(hex: "FB923C")
            )
            StatCard(
                title: "Completion",
                value: "\(Int(stats.completionRate * 100))%",
                subtitle: "Success rate",
                icon: "chart.pie.fill",
                iconColor: Color(hex: "2DD4BF")
            )
        }
    }

    // MARK: Week Charts

    private var weekCharts: some View {
        VStack(spacing: 20) {
            GlassCard {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Daily Focus Minutes")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.7))

                    Chart(dailyFocusData) { item in
                        BarMark(
                            x: .value("Day", item.dayLabel),
                            y: .value("Minutes", item.minutes)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "7B6FFF"), Color(hex: "5A50FF")],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(6)
                    }
                    .chartXAxis {
                        AxisMarks(values: .automatic) { _ in
                            AxisValueLabel()
                                .foregroundStyle(Color.white.opacity(0.4))
                                .font(.system(size: 10))
                        }
                    }
                    .chartYAxis {
                        AxisMarks(values: .automatic) { _ in
                            AxisValueLabel()
                                .foregroundStyle(Color.white.opacity(0.4))
                                .font(.system(size: 10))
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                .foregroundStyle(Color.white.opacity(0.06))
                        }
                    }
                    .frame(height: 160)
                }
            }

            labelDonutChart
        }
    }

    // MARK: Donut Chart

    private var labelDonutChart: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("Sessions by Label")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.7))

                let labelData = labelBreakdown
                if labelData.isEmpty {
                    Text("No sessions yet")
                        .foregroundStyle(.white.opacity(0.3))
                        .frame(maxWidth: .infinity)
                        .frame(height: 120)
                } else {
                    HStack(alignment: .center, spacing: 24) {
                        Chart(labelData) { item in
                            SectorMark(
                                angle: .value("Count", item.count),
                                innerRadius: .ratio(0.6),
                                angularInset: 2
                            )
                            .foregroundStyle(by: .value("Label", item.label))
                            .cornerRadius(4)
                        }
                        .chartForegroundStyleScale([
                            "Deep Work": Color(hex: "7B6FFF"),
                            "Reading":   Color(hex: "2DD4BF"),
                            "Coding":    Color(hex: "FB923C"),
                            "Learning":  Color(hex: "F472B6"),
                            "Writing":   Color(hex: "FBBF24"),
                            "Planning":  Color(hex: "60A5FA")
                        ])
                        .frame(width: 110, height: 110)
                        .padding(.bottom, 5)

                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(labelData.prefix(4)) { item in
                                HStack(spacing: 8) {
                                    Circle()
                                        .fill(labelColor(for: item.label))
                                        .frame(width: 8, height: 8)
                                    Text(item.label)
                                        .font(.system(size: 12))
                                        .foregroundStyle(.white.opacity(0.7))
                                    Spacer()
                                    Text("\(item.count)")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(.white)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: Month Charts

    private var monthCharts: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("Daily Session Count (4 weeks)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.7))

                Chart(monthTrendData) { item in
                    LineMark(
                        x: .value("Date", item.date),
                        y: .value("Sessions", item.count)
                    )
                    .foregroundStyle(Color(hex: "7B6FFF"))
                    .lineStyle(StrokeStyle(lineWidth: 2))

                    AreaMark(
                        x: .value("Date", item.date),
                        y: .value("Sessions", item.count)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "7B6FFF").opacity(0.3), .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day, count: 7)) { value in
                        AxisValueLabel(format: .dateTime.month().day())
                            .foregroundStyle(Color.white.opacity(0.4))
                            .font(.system(size: 10))
                    }
                }
                .chartYAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisValueLabel()
                            .foregroundStyle(Color.white.opacity(0.4))
                            .font(.system(size: 10))
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(Color.white.opacity(0.06))
                    }
                }
                .frame(height: 180)
            }
        }
    }

    // MARK: History List

    private var historyList: some View {
        LazyVStack(spacing: 12) {
            ForEach(recentFocusSessions.prefix(30)) { session in
                SessionRowView(session: session)
            }
        }
    }

    // MARK: - Data Computations

    private struct WeekStats {
        var totalFocusTime: TimeInterval
        var completedSessions: Int
        var longestStreak: Int
        var completionRate: Double
    }

    private var weekStats: WeekStats {
        let now = Date()
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: now) ?? now
        let weekSessions = allSessions.filter { $0.startedAt >= weekAgo && $0.phase == .focus }
        let completed = weekSessions.filter { $0.wasCompleted }
        let total = weekSessions.count
        let totalTime = completed.reduce(0) { $0 + $1.actualDuration }
        let streak = longestConsecutiveStreak(in: weekSessions)
        return WeekStats(
            totalFocusTime: totalTime,
            completedSessions: completed.count,
            longestStreak: streak,
            completionRate: total > 0 ? Double(completed.count) / Double(total) : 0
        )
    }

    private struct DayFocus: Identifiable {
        let id = UUID()
        let dayLabel: String
        let minutes: Double
    }

    private var dailyFocusData: [DayFocus] {
        let calendar = Calendar.current
        let now = Date()
        return (0..<7).reversed().map { daysBack in
            let day = calendar.date(byAdding: .day, value: -daysBack, to: now) ?? now
            let start = calendar.startOfDay(for: day)
            let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start
            let minutes = allSessions
                .filter { $0.phase == .focus && $0.wasCompleted && $0.startedAt >= start && $0.startedAt < end }
                .reduce(0) { $0 + $1.actualDuration / 60 }
            let formatter = DateFormatter()
            formatter.dateFormat = daysBack == 0 ? "'Today'" : "EEE"
            return DayFocus(dayLabel: formatter.string(from: day), minutes: minutes)
        }
    }

    private struct LabelCount: Identifiable {
        let id = UUID()
        let label: String
        let count: Int
    }

    private var labelBreakdown: [LabelCount] {
        let dict = Dictionary(grouping: allSessions.filter { $0.phase == .focus }, by: { $0.label })
        return dict.map { LabelCount(label: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }
    }

    private struct DayCount: Identifiable {
        let id = UUID()
        let date: Date
        let count: Int
    }

    private var monthTrendData: [DayCount] {
        let calendar = Calendar.current
        let now = Date()
        return (0..<28).reversed().map { daysBack in
            let day = calendar.date(byAdding: .day, value: -daysBack, to: now) ?? now
            let start = calendar.startOfDay(for: day)
            let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start
            let count = allSessions
                .filter { $0.phase == .focus && $0.wasCompleted && $0.startedAt >= start && $0.startedAt < end }
                .count
            return DayCount(date: day, count: count)
        }
    }

    private var currentDailyStreak: Int {
        let calendar = Calendar.current
        var streak = 0
        var checkDate = Date()
        while true {
            let start = calendar.startOfDay(for: checkDate)
            let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start
            let hasSessions = allSessions.contains {
                $0.phase == .focus && $0.wasCompleted && $0.startedAt >= start && $0.startedAt < end
            }
            if hasSessions {
                streak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: start) ?? start
            } else {
                break
            }
        }
        return streak
    }

    private var recentFocusSessions: [FocusSession] {
        allSessions.filter { $0.phase == .focus }
    }

    private func longestConsecutiveStreak(in sessions: [FocusSession]) -> Int {
        var streak = 0
        var maxStreak = 0
        var prev: FocusSession?
        for session in sessions.sorted(by: { $0.startedAt < $1.startedAt }) {
            if let last = prev, session.wasCompleted {
                let gap = session.startedAt.timeIntervalSince(last.startedAt)
                streak = gap < 3600 ? streak + 1 : 1
            } else if session.wasCompleted {
                streak = 1
            } else {
                streak = 0
            }
            maxStreak = max(maxStreak, streak)
            prev = session
        }
        return maxStreak
    }

    private func formatDuration(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        if hours > 0 { return "\(hours)h \(minutes)m" }
        return "\(minutes)m"
    }

    private func labelColor(for label: String) -> Color {
        let map: [String: Color] = [
            "Deep Work": Color(hex: "7B6FFF"),
            "Reading":   Color(hex: "2DD4BF"),
            "Coding":    Color(hex: "FB923C"),
            "Learning":  Color(hex: "F472B6"),
            "Writing":   Color(hex: "FBBF24"),
            "Planning":  Color(hex: "60A5FA")
        ]
        return map[label] ?? Color(hex: "7B6FFF")
    }
}

// MARK: - Streak Card (separate view for @State animation)

struct StreakCardView: View {
    let streak: Int
    @State private var flamePulse = false

    var body: some View {
        GlassCard {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.orange.opacity(0.15))
                        .frame(width: 56, height: 56)

                    Text("🔥")
                        .font(.system(size: 28))
                        .scaleEffect(flamePulse ? 1.15 : 0.92)
                }
                .onAppear {
                    guard streak > 0 else { return }
                    withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                        flamePulse = true
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(streak)")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text("day streak")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.white.opacity(0.5))
                    }

                    Text(streak > 0 ? "Keep it up! You're on fire." : "Start your streak today.")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.4))
                }

                Spacer()
            }
        }
    }
}

// MARK: - Session Row

struct SessionRowView: View {
    let session: FocusSession

    var body: some View {
        GlassCard {
            HStack(spacing: 14) {
                Circle()
                    .fill(session.wasCompleted ? Color(hex: "4ADE80") : Color(hex: "FB923C"))
                    .frame(width: 10, height: 10)

                VStack(alignment: .leading, spacing: 3) {
                    Text(session.label)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)

                    Text(session.startedAt, style: .date)
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.4))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 3) {
                    Text(formattedDuration(session.actualDuration))
                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.white)

                    Text(session.wasCompleted ? "Completed" : "Partial")
                        .font(.system(size: 10))
                        .foregroundStyle(session.wasCompleted ? Color(hex: "4ADE80") : Color(hex: "FB923C"))
                }
            }
        }
    }

    private func formattedDuration(_ interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

// MARK: - Preview

#Preview {
    StatsView()
        .modelContainer(for: FocusSession.self, inMemory: true)
        .preferredColorScheme(.dark)
}
