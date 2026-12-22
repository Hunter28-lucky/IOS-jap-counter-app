import SwiftUI

/// Compact counter metric card matching "63 Remaining" and "42% Complete" in reference.
public struct CounterInfoCard: View {
    public let valueText: String
    public let label: String
    public let iconName: String
    public var showCurveAccent: Bool = false

    @Environment(\.colorScheme) private var scheme

    public init(
        valueText: String,
        label: String,
        iconName: String,
        showCurveAccent: Bool = false
    ) {
        self.valueText = valueText
        self.label = label
        self.iconName = iconName
        self.showCurveAccent = showCurveAccent
    }

    public var body: some View {
        ZStack(alignment: .bottomTrailing) {
            if showCurveAccent {
                CurveAccentShape()
                    .stroke(
                        LinearGradient(
                            colors: [JapTheme.primaryPurple.opacity(0.12), JapTheme.brightPurple.opacity(0.55)],
                            startPoint: .bottomLeading,
                            endPoint: .topTrailing
                        ),
                        style: StrokeStyle(lineWidth: 2, lineCap: .round)
                    )
                    .frame(height: 36)
                    .padding(.top, 22)
                    .opacity(0.65)
            }

            HStack(spacing: 12) {
                Image(systemName: iconName)
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [JapTheme.lavender, JapTheme.primaryPurple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: JapTheme.primaryPurple.opacity(0.45), radius: 6)

                VStack(alignment: .center, spacing: 1) {
                    Text(valueText)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(JapTheme.primaryText(scheme))
                        .monospacedDigit()
                        .contentTransition(.numericText())

                    Text(label)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(JapTheme.secondaryText(scheme))
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .japGlassCard(cornerRadius: 18, borderOpacity: 0.22)
    }
}

private struct CurveAccentShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 0, y: rect.height))
        p.addCurve(
            to: CGPoint(x: rect.width, y: rect.height * 0.1),
            control1: CGPoint(x: rect.width * 0.42, y: rect.height * 0.92),
            control2: CGPoint(x: rect.width * 0.65, y: rect.height * 0.35)
        )
        return p
    }
}

/// Stat card used on History and More Stats dashboards (Longest Streak, Current Streak, etc.).
public struct StatCard: View {
    public let title: String
    public let value: String
    public let iconName: String
    public let iconColors: [Color]

    @Environment(\.colorScheme) private var scheme

    public init(
        title: String,
        value: String,
        iconName: String,
        iconColors: [Color] = [JapTheme.warmGold, Color(hex: 0xD97706)]
    ) {
        self.title = title
        self.value = value
        self.iconName = iconName
        self.iconColors = iconColors
    }

    public var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill((iconColors.first ?? JapTheme.primaryPurple).opacity(0.16))
                    .frame(width: 40, height: 40)
                Image(systemName: iconName)
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: iconColors,
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: (iconColors.first ?? JapTheme.primaryPurple).opacity(0.45), radius: 5)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(JapTheme.secondaryText(scheme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Text(value)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(JapTheme.primaryText(scheme))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .japGlassCard(cornerRadius: 18, borderOpacity: 0.16)
    }
}
