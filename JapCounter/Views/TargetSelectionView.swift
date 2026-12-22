import SwiftUI

/// Target Selection modal closely matching screen 5 of the reference image.
public struct TargetSelectionView: View {
    @EnvironmentObject private var manager: CounterManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    @State private var selectedTarget: Int = 108
    @State private var customText: String = ""
    @FocusState private var isCustomFieldFocused: Bool

    private let presets = UserSettings.presetTargets

    public init() {}

    public var body: some View {
        ZStack {
            JapTheme.screenBackgroundGradient(scheme)
                .ignoresSafeArea()

            // Ambient purple glow halo matching reference backdrop
            if scheme == .dark {
                RadialGradient(
                    colors: [JapTheme.primaryPurple.opacity(0.28), Color.clear],
                    center: UnitPoint(x: 0.5, y: 0.20),
                    startRadius: 10,
                    endRadius: 230
                )
                .ignoresSafeArea()
            }

            VStack(spacing: 0) {
                // Header with X close button
                ZStack {
                    Text("Select Target")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(JapTheme.primaryText(scheme))

                    HStack {
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(JapTheme.primaryText(scheme).opacity(0.85))
                                .frame(width: 34, height: 34)
                                .background(Circle().fill(JapTheme.subtleFill(scheme)))
                        }
                        .buttonStyle(ScalePressButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)

                // Glowing bullseye target icon
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [JapTheme.primaryPurple.opacity(0.45), Color.clear],
                                center: .center,
                                startRadius: 8,
                                endRadius: 56
                            )
                        )
                        .frame(width: 112, height: 112)

                    Circle()
                        .stroke(JapTheme.brightPurple.opacity(0.55), lineWidth: 2)
                        .frame(width: 68, height: 68)

                    Image(systemName: "target")
                        .font(.system(size: 46, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: 0xF5D0FE), JapTheme.primaryPurple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: JapTheme.brightPurple.opacity(0.8), radius: 10)
                }
                .padding(.top, 16)

                Text("Choose your Jap target")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(JapTheme.primaryText(scheme))
                    .padding(.top, 6)

                // 3x2 target grid: 11 | 21 | 51, 108 | 216 | 1008
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3),
                    spacing: 12
                ) {
                    ForEach(presets, id: \.self) { value in
                        let isSelected = customText.isEmpty && selectedTarget == value
                        Button {
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.78)) {
                                selectedTarget = value
                                customText = ""
                                isCustomFieldFocused = false
                            }
                        } label: {
                            ZStack(alignment: .topTrailing) {
                                Text("\(value)")
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundStyle(isSelected ? .white : JapTheme.primaryText(scheme))
                                    .monospacedDigit()
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 54)
                                    .background(
                                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                                            .fill(
                                                isSelected
                                                    ? AnyShapeStyle(JapTheme.pillSelectedGradient)
                                                    : AnyShapeStyle(scheme == .dark ? JapTheme.cardBgDark.opacity(0.88) : JapTheme.cardBgLight)
                                            )
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                                            .strokeBorder(
                                                isSelected ? Color(hex: 0xF5D0FE).opacity(0.9) : JapTheme.cardBorder(scheme),
                                                lineWidth: isSelected ? 1.5 : 1
                                            )
                                    )
                                    .shadow(
                                        color: isSelected ? JapTheme.primaryPurple.opacity(0.55) : .clear,
                                        radius: 10
                                    )

                                if isSelected {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 15))
                                        .foregroundStyle(.white, JapTheme.primaryPurple)
                                        .offset(x: 5, y: -5)
                                }
                            }
                        }
                        .buttonStyle(ScalePressButtonStyle())
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 24)

                // Custom Number input
                VStack(alignment: .leading, spacing: 8) {
                    Text("Custom Number")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(JapTheme.secondaryText(scheme))
                        .frame(maxWidth: .infinity, alignment: .center)

                    TextField("Enter number...", text: $customText)
                        .keyboardType(.numberPad)
                        .focused($isCustomFieldFocused)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(JapTheme.primaryText(scheme))
                        .padding(.horizontal, 16)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(scheme == .dark ? JapTheme.cardBgDark.opacity(0.9) : JapTheme.cardBgLight)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(
                                    isCustomFieldFocused ? JapTheme.brightPurple : JapTheme.cardBorder(scheme),
                                    lineWidth: isCustomFieldFocused ? 1.5 : 1
                                )
                        )
                        .onChange(of: customText) { _, newValue in
                            let filtered = newValue.filter { $0.isNumber }
                            if filtered != newValue {
                                customText = filtered
                            }
                            if let val = Int(filtered), val > 0 {
                                selectedTarget = min(100_000, val)
                            }
                        }
                }
                .padding(.horizontal, 22)
                .padding(.top, 22)

                Spacer()

                PrimaryGradientButton(
                    title: "Set Target",
                    isEnabled: effectiveTarget >= 1
                ) {
                    manager.setTarget(effectiveTarget)
                    dismiss()
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 28)
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { isCustomFieldFocused = false }
                    .foregroundStyle(JapTheme.brightPurple)
            }
        }
        .onAppear {
            selectedTarget = manager.currentTarget
            if !presets.contains(manager.currentTarget) {
                customText = "\(manager.currentTarget)"
            }
        }
        .preferredColorScheme(manager.preferredColorScheme)
    }

    private var effectiveTarget: Int {
        if !customText.isEmpty {
            return min(100_000, max(0, Int(customText) ?? 0))
        }
        return selectedTarget
    }
}
