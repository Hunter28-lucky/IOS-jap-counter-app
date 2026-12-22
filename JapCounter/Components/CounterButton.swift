import SwiftUI

/// Wide rounded control buttons used for Undo / Reset and primary purple CTAs.
public struct CounterActionButton: View {
    public let title: String
    public let systemImage: String
    public let isEnabled: Bool
    public let action: () -> Void

    @Environment(\.colorScheme) private var scheme

    public init(
        title: String,
        systemImage: String,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.isEnabled = isEnabled
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.system(size: 16, weight: .medium))
                Text(title)
                    .font(.system(size: 16, weight: .medium))
            }
            .foregroundStyle(isEnabled ? JapTheme.primaryText(scheme) : JapTheme.secondaryText(scheme).opacity(0.5))
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                Capsule(style: .continuous)
                    .fill(scheme == .dark ? Color(hex: 0x161228).opacity(0.92) : JapTheme.cardBgLight)
            )
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(
                        scheme == .dark
                            ? JapTheme.lavender.opacity(isEnabled ? 0.28 : 0.10)
                            : JapTheme.primaryPurple.opacity(isEnabled ? 0.25 : 0.10),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(ScalePressButtonStyle())
        .disabled(!isEnabled)
    }
}

/// Primary vibrant electric-purple pill button ("Continue", "Set Target").
public struct PrimaryGradientButton: View {
    public let title: String
    public let isEnabled: Bool
    public let action: () -> Void

    public init(title: String, isEnabled: Bool = true, action: @escaping () -> Void) {
        self.title = title
        self.isEnabled = isEnabled
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Color.white.opacity(isEnabled ? 1 : 0.55))
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    Capsule(style: .continuous)
                        .fill(JapTheme.primaryButtonGradient)
                        .opacity(isEnabled ? 1 : 0.45)
                )
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(0.35), JapTheme.lavender.opacity(0.15)],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(
                    color: JapTheme.primaryPurple.opacity(isEnabled ? 0.45 : 0.0),
                    radius: 16,
                    x: 0,
                    y: 6
                )
        }
        .buttonStyle(ScalePressButtonStyle())
        .disabled(!isEnabled)
    }
}

/// Responsive subtle press scale feedback for tactile native feel.
public struct ScalePressButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.965 : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}
