import SwiftUI

/// History Dashboard closely matching screen 3 of the reference image.
/// All metrics and bars are computed strictly from real saved prayer sessions.
public struct HistoryView: View {
    @EnvironmentObject private var manager: CounterManager
    @Environment(\.colorScheme) private var scheme

    @State private var selectedRange: HistoryTimeRange = .sevenDays
    @State private var showMoreStats = false
    @State private var showActivityList = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ZStack {
                JapTheme.screenBackgroundGradient(scheme)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // Header
                        HStack {
                            Text("History")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(JapTheme.primaryText(scheme))
                            Spacer()
                            Button {
                                showMoreStats = true
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(JapTheme.primaryPurple.opacity(0.18))
                                        .frame(width: 40, height: 40)
                                    Image(systemName: "chart.pie.fill")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundStyle(JapTheme.lavender)
                                }
                            }
                            .buttonStyle(ScalePressButtonStyle())
                            .accessibilityLabel("Open more statistics")
                        }
                        .padding(.top, 6)

                        // Today's Total | Rounds summary card
                        todaySummaryCard

                        // Time filter pills: 7 Days | 30 Days | 3 Months
                        timeRangeSelector

                        // Purple bar chart card
                        barChartCard

                        // Longest Streak & Current Streak cards
                        HStack(spacing: 12) {
                            StatCard(
                                title: "Longest Streak",
                                value: streakText(manager.longestStreak),
                                iconName: "trophy.fill",
                                iconColors: [JapTheme.warmGold, Color(hex: 0xD97706)]
                            )
                            StatCard(
                                title: "Current Streak",
                                value: streakText(manager.currentStreak),
                                iconName: "flame.fill",
                                iconColors: [Color(hex: 0xFDBA74), Color(hex: 0xEA580C)]
                            )
                        }

                        // Daily Progress row with View All >
                        dailyProgressCard
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 22)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $showMoreStats) {
                MoreStatsView()
                    .environmentObject(manager)
            }
            .navigationDestination(isPresented: $showActivityList) {
                ActivityHistoryView()
                    .environmentObject(manager)
            }
        }
    }

    private var todaySummaryCard: some View {
        HStack(spacing: 0) {
            HStack(spacing: 14) {
                LotusGlyph(size: 40, glowing: true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Today's Total")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(JapTheme.secondaryText(scheme))
                    Text("\(manager.todayTotal)")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(JapTheme.primaryText(scheme))
                        .monospacedDigit()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 18)

            Rectangle()
                .fill(JapTheme.lavender.opacity(scheme == .dark ? 0.18 : 0.25))
                .frame(width: 1, height: 48)

            VStack(alignment: .leading, spacing: 2) {
                Text("Rounds")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(JapTheme.secondaryText(scheme))
                Text("\(manager.todayRounds)")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(JapTheme.primaryText(scheme))
                    .monospacedDigit()
            }
            .frame(width: 112, alignment: .leading)
            .padding(.leading, 22)
        }
        .padding(.vertical, 18)
        .japGlassCard(cornerRadius: 20, borderOpacity: 0.20)
    }

    private var timeRangeSelector: some View {
        HStack(spacing: 6) {
            ForEach(HistoryTimeRange.allCases) { range in
                let isSelected = selectedRange == range
                Button {
                    withAnimation(.spring(response: 0.26, dampingFraction: 0.8)) {
                        selectedRange = range
                    }
                } label: {
                    Text(range.rawValue)
                        .font(.system(size: 14, weight: isSelected ? .semibold : .medium))
                        .foregroundStyle(isSelected ? .white : JapTheme.secondaryText(scheme))
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                        .background(
                            Group {
                                if isSelected {
                                    Capsule().fill(JapTheme.pillSelectedGradient)
                                        .shadow(color: JapTheme.primaryPurple.opacity(0.45), radius: 8)
                                } else {
                                    Color.clear
                                }
                            }
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            Capsule()
                .fill(scheme == .dark ? JapTheme.cardBgDark.opacity(0.92) : JapTheme.cardBgLight)
                .overlay(
                    Capsule().strokeBorder(JapTheme.cardBorder(scheme), lineWidth: 1)
                )
        )
    }

    private var barChartCard: some View {
        let points = manager.engine.chartSeries(for: selectedRange)
        let maxReps = max(points.map(\.repetitions).max() ?? 0, 1)
        let totalInRange = points.reduce(0) { $0 + $1.repetitions }

        return VStack(spacing: 12) {
            if totalInRange == 0 {
                VStack(spacing: 10) {
                    Image(systemName: "chart.bar")
                        .font(.system(size: 28, weight: .light))
                        .foregroundStyle(JapTheme.brightPurple.opacity(0.65))
                    Text("No chants recorded yet for this period")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(JapTheme.secondaryText(scheme))
                    Text("Tap the lotus counter to begin your daily practice.")
                        .font(.system(size: 12))
                        .foregroundStyle(JapTheme.secondaryText(scheme).opacity(0.75))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 170)
            } else {
                HStack(alignment: .bottom, spacing: 10) {
                    ForEach(points) { point in
                        let heightRatio = CGFloat(point.repetitions) / CGFloat(maxReps)
                        let barHeight = point.repetitions > 0 ? max(12, 134 * heightRatio) : 4

                        VStack(spacing: 6) {
                            Text(point.repetitions > 0 ? "\(point.repetitions)" : "0")
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .foregroundStyle(point.repetitions > 0 ? JapTheme.primaryText(scheme) : JapTheme.secondaryText(scheme).opacity(0.5))
                                .monospacedDigit()
                                .lineLimit(1)
                                .minimumScaleFactor(0.65)

                            ZStack(alignment: .bottom) {
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .fill(JapTheme.subtleFill(scheme))
                                    .frame(width: barWidth(count: points.count), height: 134)

                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .fill(
                                        point.repetitions > 0
                                            ? AnyShapeStyle(JapTheme.barGradient)
                                            : AnyShapeStyle(JapTheme.secondaryText(scheme).opacity(0.20))
                                    )
                                    .frame(width: barWidth(count: points.count), height: barHeight)
                                    .shadow(
                                        color: point.repetitions > 0 ? JapTheme.primaryPurple.opacity(0.42) : .clear,
                                        radius: 6,
                                        y: 2
                                    )
                            }

                            VStack(spacing: 1) {
                                Text(point.shortLabel)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(JapTheme.secondaryText(scheme))
                                Text(point.dayNumberLabel)
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundStyle(JapTheme.secondaryText(scheme).opacity(0.65))
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .animation(.spring(response: 0.35, dampingFraction: 0.8), value: selectedRange)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 18)
        .japGlassCard(cornerRadius: 20, borderOpacity: 0.16)
    }

    private func barWidth(count: Int) -> CGFloat {
        if count <= 6 { return 28 }
        if count <= 7 { return 24 }
        return 18
    }

    private var dailyProgressCard: some View {
        let week = manager.engine.dailySeries(days: 7)

        return VStack(spacing: 14) {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "calendar")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(JapTheme.brightPurple)
                    Text("Daily Progress")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(JapTheme.primaryText(scheme))
                }
                Spacer()
                Button {
                    showActivityList = true
                } label: {
                    HStack(spacing: 4) {
                        Text("View All")
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(JapTheme.lavender)
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 0) {
                ForEach(week) { day in
                    VStack(spacing: 7) {
                        ZStack {
                            if day.isCompletedDay {
                                Circle()
                                    .fill(JapTheme.pillSelectedGradient)
                                    .frame(width: 28, height: 28)
                                    .shadow(color: JapTheme.primaryPurple.opacity(0.45), radius: 5)
                                Image(systemName: "checkmark")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundStyle(.white)
                            } else if day.repetitions > 0 {
                                Circle()
                                    .strokeBorder(JapTheme.brightPurple, lineWidth: 2)
                                    .background(Circle().fill(JapTheme.primaryPurple.opacity(0.18)))
                                    .frame(width: 28, height: 28)
                                Circle()
                                    .fill(JapTheme.brightPurple)
                                    .frame(width: 8, height: 8)
                            } else {
                                Circle()
                                    .strokeBorder(JapTheme.secondaryText(scheme).opacity(0.32), lineWidth: 1.5)
                                    .frame(width: 28, height: 28)
                            }
                        }

                        Text(day.shortLabel)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(day.isCompletedDay ? JapTheme.primaryText(scheme) : JapTheme.secondaryText(scheme).opacity(0.8))
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel("\(day.shortLabel): \(day.isCompletedDay ? "completed round" : (day.repetitions > 0 ? "\(day.repetitions) repetitions" : "no activity"))")
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .japGlassCard(cornerRadius: 20, borderOpacity: 0.16)
    }

    private func streakText(_ days: Int) -> String {
        "\(days) \(days == 1 ? "Day" : "Days")"
    }
}
