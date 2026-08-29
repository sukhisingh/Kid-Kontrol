import SwiftUI

/// Final step: request notification permission (optional convenience), then
/// "Turn On" persists the policy and immediately shields the selected apps.
struct ReadyStepView: View {
    @EnvironmentObject private var model: AppModel
    let policy: DailyPolicy

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Text("Ready")
                .font(.largeTitle.bold())

            Text("Tomorrow's allowance:")
                .font(.headline)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                ForEach(0..<policy.sessionsPerDay, id: \.self) { _ in
                    Circle()
                        .fill(.tint)
                        .frame(width: 22, height: 22)
                }
            }

            Text("\(policy.sessionsPerDay) × \(policy.sessionDurationSeconds / 60)-minute sessions")
                .font(.title3)

            Spacer()

            Button {
                model.completeOnboarding(policy: policy)
            } label: {
                Text("Turn On Screen Sessions")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Text("The selected apps will be shielded right away.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(32)
        .frame(maxWidth: 520)
        .task {
            await model.requestNotificationAuthorization()
        }
    }
}
