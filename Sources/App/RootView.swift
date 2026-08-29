import SwiftUI

struct RootView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        if model.onboardingComplete {
            ChildDashboardView()
        } else {
            OnboardingFlow()
        }
    }
}
