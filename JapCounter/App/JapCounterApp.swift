import SwiftUI
import UIKit

final class JapCounterAppDelegate: NSObject, UIApplicationDelegate {
    var onTerminate: (() -> Void)?

    func applicationWillTerminate(_ application: UIApplication) {
        MainActor.assumeIsolated {
            onTerminate?()
        }
        LiveActivityManager.endAllSynchronouslyForTermination()
    }
}

@main
struct JapCounterApp: App {
    @UIApplicationDelegateAdaptor(JapCounterAppDelegate.self) private var appDelegate
    @StateObject private var manager = CounterManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(manager)
                .onAppear {
                    appDelegate.onTerminate = { [weak manager] in
                        manager?.flushPersistence()
                    }
                }
        }
    }
}
