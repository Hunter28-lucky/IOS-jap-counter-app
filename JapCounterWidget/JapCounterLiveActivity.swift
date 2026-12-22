import ActivityKit
import WidgetKit
import SwiftUI

struct JapCounterLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: JapCounterActivityAttributes.self) { context in
            // Lock Screen / Banner Live Activity with our custom Lotus logo
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(red: 0.659, green: 0.333, blue: 0.969).opacity(0.45), .clear],
                                center: .center,
                                startRadius: 4,
                                endRadius: 28
                            )
                        )
                        .frame(width: 50, height: 50)
                    SharedLotusMark(size: 30)
                }

                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text(context.state.mantraName)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Spacer()
                        Text("Round \(context.state.roundsToday + 1)")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color(red: 0.847, green: 0.706, blue: 0.996))
                    }

                    // Glowing purple progress bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.white.opacity(0.14))
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.659, green: 0.333, blue: 0.969),
                                            Color(red: 0.847, green: 0.706, blue: 0.996)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(8, geo.size.width * context.state.progress))
                        }
                    }
                    .frame(height: 6)

                    HStack {
                        Text("\(context.state.currentCount) / \(context.state.targetCount)")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .monospacedDigit()
                        Spacer()
                        Text("\(context.state.remaining) left · \(context.state.totalToday) today")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color(red: 0.647, green: 0.627, blue: 0.722))
                            .monospacedDigit()
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .activityBackgroundTint(Color(red: 0.055, green: 0.043, blue: 0.114))
            .activitySystemActionForegroundColor(Color(red: 0.847, green: 0.706, blue: 0.996))
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 6) {
                        SharedLotusMark(size: 20)
                        Text("Jap")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("\(context.state.percentage)%")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(Color(red: 0.753, green: 0.518, blue: 0.988))
                        .monospacedDigit()
                        .padding(.trailing, 4)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.state.mantraName)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color(red: 0.847, green: 0.706, blue: 0.996))
                        .lineLimit(1)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 6) {
                        HStack {
                            Text("\(context.state.currentCount)")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                            Text("/ \(context.state.targetCount)")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(Color(red: 0.647, green: 0.627, blue: 0.722))
                            Spacer()
                            Text("Round \(context.state.roundsToday + 1) · \(context.state.remaining) left")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(Color(red: 0.647, green: 0.627, blue: 0.722))
                        }
                        .monospacedDigit()

                        ProgressView(value: context.state.progress)
                            .tint(Color(red: 0.659, green: 0.333, blue: 0.969))
                    }
                    .padding(.horizontal, 6)
                }
            } compactLeading: {
                SharedLotusMark(size: 18)
                    .padding(.leading, 2)
            } compactTrailing: {
                Text("\(context.state.currentCount)/\(context.state.targetCount)")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(red: 0.847, green: 0.706, blue: 0.996))
                    .monospacedDigit()
            } minimal: {
                SharedLotusMark(size: 16)
            }
            .keylineTint(Color(red: 0.659, green: 0.333, blue: 0.969))
        }
    }
}
