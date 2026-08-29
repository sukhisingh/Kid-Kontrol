import SwiftUI

@main
struct ScreenSessionsApp: App {
    @StateObject private var model = AppModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
        }
        .onChange(of: scenePhase) { _, newPhase in
            // Reconcile at every foregrounding: this is the primary recovery
            // path when a DeviceActivity callback fired late (or not at all)
            // while the device was idle.
            if newPhase == .active {
                model.refresh()
            }
        }
    }
}
