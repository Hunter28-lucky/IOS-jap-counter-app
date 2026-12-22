import SwiftUI

/// Detailed analytics screen matching screen 6 ("More Stats") of the reference image.
public struct MoreStatsView: View {
    @EnvironmentObject private var manager: CounterManager
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss

    @State private var selectedPeriod: StatsPeriod = .overview

    public init() {}

    public var body: some View {
        let summary = manager.engine.periodSummary(for: selectedPeriod)

        ZStack {
            JapTheme.screenBackgroundGradient(scheme)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Segmented pills: Overview | Weekly | Monthly
                    HStack(spacing: 6) {
                        ForEach(StatsPeriod.allCases) { period in
                            let isSelected = selectedPeriod == period
                            Button {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                    selectedPeriod = period
                                }
                            } label: {
                                Text(period.rawValue)
                                    .font(.system(size: 14, weight: isSelected ? .semibold : .medium))
                                    .foregroundStyle(isSelected ? .white : JapTheme.secondaryText(scheme))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 36)
                                    .background(
                                        Group {
                                            if isSelected {
                                                Capsule().fill(JapTheme.pillSelectedGradient)
                                                    .shadow(color: JapTheme.primaryPurple.opacity(0.45), radius: 8)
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
                            .overlay(Capsule().strokeBorder(JapTheme.cardBorder(scheme), lineWidth: 1))
                    )

                    // Total Repetitions hero card
                    HStack(spacing: 16) {
                        Image(systemName: "chart.bar.fill")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(hex: 0xF5D0FE), JapTheme.primaryPurple],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .shadow(color: JapTheme.primaryPurple.opacity(0.55), radius: 8)

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Total Repetitions")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(JapTheme.secondaryText(scheme))
                            Text(summary.reps.formatted())
                                .font(.system(size: 34, weight: .bold, design: .rounded))
                                .foregroundStyle(JapTheme.primaryText(scheme))
                                .monospacedDigit()
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 22)
                    .japGlassCard(cornerRadius: 20, borderOpacity: 0.20)

                    // 2x2 stat grid
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        StatCard(
                            title: "Completed Rounds",
                            value: "\(summary.rounds)",
                            iconName: "trophy.fill",
                            iconColors: [JapTheme.warmGold, Color(hex: 0xD97706)]
                        )
                        StatCard(
                            title: "Current Streak",
                            value: "\(manager.currentStreak) \(manager.currentStreak == 1 ? "Day" : "Days")",
                            iconName: "flame.fill",
                            iconColors: [Color(hex: 0xFDBA74), Color(hex: 0xEA580C)]
                        )
                        StatCard(
                            title: "Longest Streak",
                            value: "\(manager.longestStreak) \(manager.longestStreak == 1 ? "Day" : "Days")",
                            iconName: "star.fill",
                            iconColors: [Color(hex: 0xFDE047), JapTheme.warmGold]
                        )
                        StatCard(
                            title: "Daily Average",
                            value: "\(summary.dailyAvg)",
                            iconName: "calendar",
                            iconColors: [JapTheme.lavender, JapTheme.primaryPurple]
                        )
                    }

                    // Glowing smooth purple line & area chart
                    SmoothAreaLineChart(points: summary.chart)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 18)
                        .japGlassCard(cornerRadius: 20, borderOpacity: 0.16)

                    // Per-mantra breakdown
                    perMantraBreakdownCard
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
        }
        .navigationTitle("More Stats")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(JapTheme.lavender)
                }
            }
        }
    }

    private var perMantraBreakdownCard: some View {
        let rows = manager.mantras.map { mantra in
            (mantra, manager.engine.repetitions(for: mantra.id), manager.engine.completedRounds(for: mantra.id))
        }.filter { $0.1 > 0 || $0.2 > 0 }

        return VStack(alignment: .leading, spacing: 12) {
            Text("By Mantra")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(JapTheme.primaryText(scheme))

            if rows.isEmpty {
                Text("Start chanting any mantra to see its individual progress here.")
                    .font(.system(size: 13))
                    .foregroundStyle(JapTheme.secondaryText(scheme))
            } else {
                ForEach(rows, id: \.0.id) { item in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.0.name)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(JapTheme.primaryText(scheme))
                            Text("\(item.2) \(item.2 == 1 ? "round" : "rounds") completed")
                                .font(.system(size: 12))
                                .foregroundStyle(JapTheme.secondaryText(scheme))
                        }
                        Spacer()
                        Text("\(item.1.formatted())")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(JapTheme.lavender)
                            .monospacedDigit()
                    }
                    .padding(.vertical, 6)
                }
            }
        }
        .padding(16)
        .japGlassCard(cornerRadius: 20, borderOpacity: 0.16)
    }
}

private struct SmoothAreaLineChart: View {
    let points: [DailyStatPoint]
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let values = points.map { Double($0.repetitions) }
        let maxVal = max(values.max() ?? 0, 10)
        let midVal = Int((maxVal / 2.0).rounded())

        VStack(alignment: .leading, spacing: 12) {
            Text("Activity Trend")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(JapTheme.primaryText(scheme))

            HStack(alignment: .top, spacing: 10) {
                // Y axis labels
                VStack {
                    Text("\(Int(maxVal.rounded()))")
                    Spacer()
                    Text("\(midVal)")
                    Spacer()
                    Text("0")
                }
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(JapTheme.secondaryText(scheme))
                .frame(width: 30, height: 148, alignment: .trailing)

                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height
                    let count = max(points.count, 2)
                    let coords: [CGPoint] = points.enumerated().map { idx, pt in
                        let x = points.count == 1 ? w / 2 : (CGFloat(idx) / CGFloat(count - 1)) * w
                        let y = h - CGFloat(Double(pt.repetitions) / maxVal) * (h - 14) - 7
                        return CGPoint(x: x, y: y)
                    }

                    ZStack {
                        // Subtle horizontal grid lines
                        ForEach([0.0, 0.5, 1.0], id: \.self) { frac in
                            Path { p in
                                let y = h * CGFloat(frac)
                                p.move(to: CGPoint(x: 0, y: y))
                                p.addLine(to: CGPoint(x: w, y: y))
                            }
                            .stroke(JapTheme.secondaryText(scheme).opacity(0.14), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        }

                        if coords.count >= 2 {
                            // Area fill
                            Path { p in
                                p.move(to: CGPoint(x: coords[0].x, y: h))
                                p.addLine(to: coords[0])
                                for i in 1..<coords.count {
                                    let prev = coords[i - 1]
                                    let curr = coords[i]
                                    let midX = (prev.x + curr.x) / 2
                                    p.addCurve(to: curr, control1: CGPoint(x: midX, y: prev.y), control2: CGPoint(x: midX, y: curr.y))
                                }
                                p.addLine(to: CGPoint(x: coords.last!.x, y: h))
                                p.closeSubpath()
                            }
                            .fill(
                                LinearGradient(
                                    colors: [JapTheme.primaryPurple.opacity(0.36), JapTheme.primaryPurple.opacity(0.02)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )

                            // Glowing curve line
                            Path { p in
                                p.move(to: coords[0])
                                for i in 1..<coords.count {
                                    let prev = coords[i - 1]
                                    let curr = coords[i]
                                    let midX = (prev.x + curr.x) / 2
                                    p.addCurve(to: curr, control1: CGPoint(x: midX, y: prev.y), control2: CGPoint(x: midX, y: curr.y))
                                }
                            }
                            .stroke(
                                LinearGradient(
                                    colors: [JapTheme.brightPurple, Color(hex: 0xF5D0FE), JapTheme.primaryPurple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                style: StrokeStyle(lineWidth: 2.8, lineCap: .round)
                            )
                            .shadow(color: JapTheme.brightPurple.opacity(0.7), radius: 6)
                        }

                        // Data dots (only show every dot when <= 10 points so monthly view stays clean)
                        if coords.count <= 10 {
                            ForEach(Array(coords.enumerated()), id: \.offset) { _, pt in
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 7, height: 7)
                                    .shadow(color: JapTheme.brightPurple, radius: 5)
                                    .position(pt)
                            }
                        }
                    }
                }
                .frame(height: 148)
            }

            // X axis labels
            HStack {
                Spacer().frame(width: 36)
                ForEach(xAxisLabels(), id: \.self) { lbl in
                    Text(lbl)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(JapTheme.secondaryText(scheme))
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private func xAxisLabels() -> [String] {
        if points.count <= 7 {
            return points.map { $0.shortLabel }
        }
        let step = max(1, points.count / 6)
        return stride(from: 0, to: points.count, by: step).map { points[$0].shortLabel }
    }
}
