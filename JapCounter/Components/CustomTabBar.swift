import SwiftUI

/// Custom bottom navigation bar matching the reference image:
/// Counter (lotus icon), History (bar chart), Settings (gear) with active electric-violet glow bar.
public struct CustomTabBar: View {
    @Binding public var activeTab: AppTab
    @Environment(\.colorScheme) private var scheme
    @Namespace private var tabNamespace

    public init(activeTab: Binding<AppTab>) {
        self._activeTab = activeTab
    }

    public var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.clear,
                            JapTheme.lavender.opacity(scheme == .dark ? 0.18 : 0.14),
                            Color.clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 1)

            HStack(spacing: 0) {
                ForEach(AppTab.allCases) { tab in
                    let isSelected = activeTab == tab
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                            activeTab = tab
                        }
                    } label: {
                        VStack(spacing: 5) {
                            tabIcon(for: tab, isSelected: isSelected)
                                .frame(height: 24)

                            Text(tab.title)
                                .font(.system(size: 11, weight: isSelected ? .semibold : .medium))
                                .foregroundStyle(
                                    isSelected
                                        ? (scheme == .dark ? JapTheme.lavender : JapTheme.primaryPurple)
                                        : JapTheme.secondaryText(scheme).opacity(0.75)
                                )

                            ZStack {
                                if isSelected {
                                    Capsule()
                                        .fill(
                                            LinearGradient(
                                                colors: [JapTheme.brightPurple, JapTheme.primaryPurple],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .frame(width: 58, height: 3)
                                        .shadow(color: JapTheme.primaryPurple.opacity(0.8), radius: 6)
                                        .matchedGeometryEffect(id: "activeTabIndicator", in: tabNamespace)
                                } else {
                                    Color.clear.frame(width: 58, height: 3)
                                }
                            }
                            .padding(.top, 1)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 10)
                        .padding(.bottom, 2)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(tab.title)
                    .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
                }
            }
            .padding(.horizontal, 14)
        }
        .background(
            (scheme == .dark ? Color(hex: 0x090712).opacity(0.95) : Color.white.opacity(0.94))
                .ignoresSafeArea(edges: .bottom)
        )
    }

    @ViewBuilder
    private func tabIcon(for tab: AppTab, isSelected: Bool) -> some View {
        switch tab {
        case .counter:
            LotusGlyph(
                size: 26,
                glowing: isSelected,
                color: isSelected ? nil : JapTheme.secondaryText(scheme).opacity(0.7)
            )
        case .history:
            Image(systemName: "chart.bar.fill")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(
                    isSelected
                        ? AnyShapeStyle(
                            LinearGradient(
                                colors: [Color(hex: 0xF5D0FE), JapTheme.primaryPurple],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        : AnyShapeStyle(JapTheme.secondaryText(scheme).opacity(0.7))
                )
                .shadow(color: isSelected ? JapTheme.primaryPurple.opacity(0.65) : .clear, radius: 6)
        case .settings:
            Image(systemName: "gearshape.fill")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(
                    isSelected
                        ? AnyShapeStyle(
                            LinearGradient(
                                colors: [Color(hex: 0xF5D0FE), JapTheme.primaryPurple],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        : AnyShapeStyle(JapTheme.secondaryText(scheme).opacity(0.7))
                )
                .shadow(color: isSelected ? JapTheme.primaryPurple.opacity(0.65) : .clear, radius: 6)
        }
    }
}
