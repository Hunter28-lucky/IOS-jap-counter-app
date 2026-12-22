import SwiftUI

/// Full activity session history list showing date, mantra, repetitions, and rounds.
public struct ActivityHistoryView: View {
    @EnvironmentObject private var manager: CounterManager
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss

    @State private var selectedMantraFilter: UUID? = nil

    public init() {}

    public var body: some View {
        let sessions = manager.engine.activityHistory(mantraID: selectedMantraFilter)

        ZStack {
            JapTheme.screenBackgroundGradient(scheme)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    // Mantra filter chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            filterChip(title: "All Mantras", isSelected: selectedMantraFilter == nil) {
                                selectedMantraFilter = nil
                            }
                            ForEach(manager.mantras) { mantra in
                                filterChip(
                                    title: mantra.name,
                                    isSelected: selectedMantraFilter == mantra.id
                                ) {
                                    selectedMantraFilter = mantra.id
                                }
                            }
                        }
                        .padding(.horizontal, 18)
                    }

                    if sessions.isEmpty {
                        VStack(spacing: 12) {
                            LotusGlyph(size: 48, glowing: true)
                            Text("No Sessions Yet")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(JapTheme.primaryText(scheme))
                            Text("Every chant you complete is automatically recorded here.")
                                .font(.system(size: 13))
                                .foregroundStyle(JapTheme.secondaryText(scheme))
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 60)
                        .padding(.horizontal, 32)
                    } else {
                        LazyVStack(spacing: 10) {
                            ForEach(sessions) { session in
                                HStack(spacing: 14) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .fill(JapTheme.primaryPurple.opacity(0.18))
                                            .frame(width: 44, height: 44)
                                        Image(systemName: session.completedRounds > 0 ? "checkmark.seal.fill" : "clock.fill")
                                            .font(.system(size: 19))
                                            .foregroundStyle(session.completedRounds > 0 ? JapTheme.brightPurple : JapTheme.secondaryText(scheme))
                                    }

                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(session.mantraName)
                                            .font(.system(size: 15, weight: .semibold))
                                            .foregroundStyle(JapTheme.primaryText(scheme))
                                            .lineLimit(1)
                                        Text(formattedDate(session.date))
                                            .font(.system(size: 12))
                                            .foregroundStyle(JapTheme.secondaryText(scheme))
                                    }

                                    Spacer()

                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text("\(session.repetitions) chants")
                                            .font(.system(size: 15, weight: .bold, design: .rounded))
                                            .foregroundStyle(JapTheme.primaryText(scheme))
                                            .monospacedDigit()
                                        Text("\(session.completedRounds) \(session.completedRounds == 1 ? "round" : "rounds")")
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundStyle(JapTheme.lavender)
                                    }
                                }
                                .padding(14)
                                .japGlassCard(cornerRadius: 16, borderOpacity: 0.14)
                            }
                        }
                        .padding(.horizontal, 18)
                    }
                }
                .padding(.vertical, 12)
            }
        }
        .navigationTitle("Activity History")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(JapTheme.lavender)
                }
            }
        }
    }

    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: isSelected ? .semibold : .medium))
                .foregroundStyle(isSelected ? .white : JapTheme.secondaryText(scheme))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? AnyShapeStyle(JapTheme.pillSelectedGradient) : AnyShapeStyle(JapTheme.subtleFill(scheme)))
                )
        }
        .buttonStyle(.plain)
    }

    private func formattedDate(_ date: Date) -> String {
        let df = DateFormatter()
        df.dateStyle = .medium
        return df.string(from: date)
    }
}
