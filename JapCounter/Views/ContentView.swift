import SwiftUI

public struct ContentView: View {
    @EnvironmentObject private var manager: CounterManager
    @Environment(\.scenePhase) private var scenePhase

    public init() {}

    public var body: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                Group {
                    switch manager.activeTab {
                    case .counter:
                        CounterView()
                    case .history:
                        HistoryView()
                    case .settings:
                        SettingsView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                CustomTabBar(activeTab: $manager.activeTab)
            }

            // Transient confirmation toast
            if let toast = manager.statusToast {
                Text(toast)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(
                        Capsule()
                            .fill(Color(hex: 0x1E163A).opacity(0.95))
                            .overlay(Capsule().strokeBorder(JapTheme.lavender.opacity(0.35), lineWidth: 1))
                            .shadow(color: JapTheme.primaryPurple.opacity(0.45), radius: 10)
                    )
                    .padding(.top, 10)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .allowsHitTesting(false)
            }
        }
        .preferredColorScheme(manager.preferredColorScheme)
        .fullScreenCover(item: $manager.completionToPresent) { summary in
            CompletionView(summary: summary) {
                manager.continueNextRound()
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .active:
                manager.isAppActive = true
                manager.hapticManager.prepare()
            case .inactive, .background:
                manager.isAppActive = false
                manager.flushPersistence()
            @unknown default:
                break
            }
        }
    }
}
