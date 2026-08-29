import SwiftUI

/// Six-step setup wizard (spec §23). The draft policy is only persisted —
/// and shields only applied — at the final "Turn On" step.
struct OnboardingFlow: View {
    @EnvironmentObject private var model: AppModel
    @State private var step: Step = .intro
    @State private var draftPolicy = DailyPolicy()

    enum Step: Int {
        case intro, authorize, selectApps, configureRule, pin, ready
    }

    var body: some View {
        VStack {
            switch step {
            case .intro:
                IntroStepView { step = .authorize }
            case .authorize:
                AuthorizationStepView { step = .selectApps }
            case .selectApps:
                AppSelectionStepView(selection: $draftPolicy.selection) { step = .configureRule }
            case .configureRule:
                RuleConfigStepView(policy: $draftPolicy) { step = .pin }
            case .pin:
                PINSetupStepView { step = .ready }
            case .ready:
                ReadyStepView(policy: draftPolicy)
            }
        }
        .animation(.default, value: step.rawValue)
    }
}
