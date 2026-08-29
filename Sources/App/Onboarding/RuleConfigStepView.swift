import SwiftUI

struct RuleConfigStepView: View {
    @Binding var policy: DailyPolicy
    var onContinue: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Text("Create Daily Rule")
                .font(.largeTitle.bold())

            Form {
                Section("Sessions per day") {
                    Stepper(value: $policy.sessionsPerDay, in: AppConstants.sessionsPerDayRange) {
                        Text("\(policy.sessionsPerDay) sessions")
                            .font(.title3.monospacedDigit())
                    }
                }

                Section("Session length") {
                    Picker("Length", selection: $policy.sessionDurationSeconds) {
                        ForEach(AppConstants.standardDurationsMinutes, id: \.self) { minutes in
                            Text("\(minutes) min").tag(minutes * 60)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    LabeledContent("Daily total",
                                   value: "\(policy.sessionsPerDay * policy.sessionDurationSeconds / 60) minutes")
                    LabeledContent("Resets", value: "Midnight")
                }
            }
            .frame(maxHeight: 380)
            .scrollContentBackground(.hidden)

            Button {
                onContinue()
            } label: {
                Text("Continue")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding(24)
        .frame(maxWidth: 520)
    }
}
