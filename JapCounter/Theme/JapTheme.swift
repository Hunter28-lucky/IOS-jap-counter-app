import SwiftUI
import UIKit

public enum JapTheme {
    // Core Reference Palette
    public static let backgroundDark = Color(hex: 0x080711)
    public static let secondaryBgDark = Color(hex: 0x100D20)
    public static let cardBgDark = Color(hex: 0x151226)
    public static let cardElevatedDark = Color(hex: 0x1C1733)

    // Light Mode Companion Palette (clean serene lavender-white)
    public static let backgroundLight = Color(hex: 0xF6F4FB)
    public static let secondaryBgLight = Color(hex: 0xEDE8F7)
    public static let cardBgLight = Color(hex: 0xFFFFFF)

    // Shared Accents (faithful to reference image)
    public static let primaryPurple = Color(hex: 0xA855F7)
    public static let deepPurple = Color(hex: 0x7C3AED)
    public static let electricViolet = Color(hex: 0x9333EA)
    public static let brightPurple = Color(hex: 0xC084FC)
    public static let lavender = Color(hex: 0xD8B4FE)
    public static let softPinkGlow = Color(hex: 0xE879F9)
    public static let warmGold = Color(hex: 0xF5B742)
    public static let flameOrange = Color(hex: 0xFB923C)
    public static let successGreen = Color(hex: 0x4ADE80)

    // Typography Colors
    public static let secondaryTextDark = Color(hex: 0xA5A0B8)
    public static let tertiaryTextDark = Color(hex: 0x6E6885)
    public static let secondaryTextLight = Color(hex: 0x5D5675)

    // Adaptive helpers
    public static func background(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? backgroundDark : backgroundLight
    }

    public static func secondaryBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? secondaryBgDark : secondaryBgLight
    }

    public static func cardBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? cardBgDark.opacity(0.86) : cardBgLight
    }

    public static func cardBorder(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? lavender.opacity(0.16) : primaryPurple.opacity(0.15)
    }

    public static func primaryText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? .white : Color(hex: 0x161129)
    }

    public static func secondaryText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? secondaryTextDark : secondaryTextLight
    }

    public static func subtleFill(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.06) : primaryPurple.opacity(0.07)
    }

    // Signature Gradients
    public static let primaryButtonGradient = LinearGradient(
        colors: [Color(hex: 0x9333EA), Color(hex: 0x7E22CE), Color(hex: 0xA855F7)],
        startPoint: .leading,
        endPoint: .trailing
    )

    public static let pillSelectedGradient = LinearGradient(
        colors: [Color(hex: 0xA855F7), Color(hex: 0x7C3AED)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    public static let barGradient = LinearGradient(
        colors: [Color(hex: 0xC084FC), Color(hex: 0x9333EA), Color(hex: 0x5B21B6)],
        startPoint: .top,
        endPoint: .bottom
    )

    public static let ringAngularGradient = AngularGradient(
        gradient: Gradient(colors: [
            Color(hex: 0x6D28D9),
            Color(hex: 0xA855F7),
            Color(hex: 0xD8B4FE),
            Color(hex: 0xF5D0FE),
            Color(hex: 0xA855F7),
            Color(hex: 0x6D28D9)
        ]),
        center: .center,
        startAngle: .degrees(0),
        endAngle: .degrees(360)
    )

    public static func screenBackgroundGradient(_ scheme: ColorScheme) -> LinearGradient {
        if scheme == .dark {
            return LinearGradient(
                colors: [
                    Color(hex: 0x0A0817),
                    Color(hex: 0x080711),
                    Color(hex: 0x0D0A1C),
                    Color(hex: 0x080711)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        } else {
            return LinearGradient(
                colors: [
                    Color(hex: 0xF5F1FC),
                    Color(hex: 0xF8F6FD),
                    Color(hex: 0xEFE9FA)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }
}

public extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

public struct GlassCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    var cornerRadius: CGFloat = 18
    var borderOpacity: Double = 0.16

    public func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(scheme == .dark ? JapTheme.cardBgDark.opacity(0.84) : JapTheme.cardBgLight)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        scheme == .dark ? Color.white.opacity(0.05) : JapTheme.primaryPurple.opacity(0.02),
                                        Color.clear
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                JapTheme.lavender.opacity(scheme == .dark ? borderOpacity : 0.22),
                                JapTheme.primaryPurple.opacity(scheme == .dark ? borderOpacity * 0.45 : 0.10)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: scheme == .dark ? Color.black.opacity(0.42) : JapTheme.primaryPurple.opacity(0.08),
                radius: scheme == .dark ? 12 : 10,
                x: 0,
                y: 6
            )
    }
}

public extension View {
    func japGlassCard(cornerRadius: CGFloat = 18, borderOpacity: Double = 0.18) -> some View {
        modifier(GlassCardModifier(cornerRadius: cornerRadius, borderOpacity: borderOpacity))
    }
}
