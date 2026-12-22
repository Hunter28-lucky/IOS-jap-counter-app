import SwiftUI

/// Crisp layered glowing lotus emblem used in header, summary cards, and tab bar.
/// Uses the exact same multi-petal SharedLotusMark shown in the Dynamic Island & Lock Screen.
public struct LotusGlyph: View {
    public var size: CGFloat = 28
    public var glowing: Bool = true
    public var color: Color? = nil

    public init(size: CGFloat = 28, glowing: Bool = true, color: Color? = nil) {
        self.size = size
        self.glowing = glowing
        self.color = color
    }

    public var body: some View {
        ZStack {
            if glowing {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                JapTheme.primaryPurple.opacity(0.45),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: size * 0.82
                        )
                    )
                    .frame(width: size * 1.42, height: size * 1.42)
            }

            SharedLotusMark(size: size, tintColor: color)
                .shadow(color: glowing ? JapTheme.brightPurple.opacity(0.55) : .clear, radius: glowing ? size * 0.16 : 0)
        }
        .frame(width: size * 1.15, height: size * 0.90)
        .accessibilityHidden(true)
    }
}
