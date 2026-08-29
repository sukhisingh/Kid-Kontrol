import FamilyControls
import SwiftUI

/// Edit the daily rule and re-pick controlled apps. Saving reapplies shields
/// immediately via reconcile.
struct PolicySettingsView: View {
    @EnvironmentObject private var model: AppModel
    @State private var policy = DailyPolicy()
    @State private var showPicker = false
    @State private var loaded = false

    private var durationChoicesMinutes: [Int] {
        var choices = AppConstants.standardDurationsMinutes
        if model.store.parentSettings.debugShortDurations {
            choices = AppConstants.debugDurationsMinutes + choices
        }
        return choices
    }

    var body: some View {
        Form {
            Section("Sessions") {
                Stepper(value: $policy.sessionsPerDay, in: AppConstants.sessionsPerDayRange) {
                    LabeledContent("Sessions per day", value: "\(policy.sessionsPerDay)")
                }
                Picker("Session length", selection: $policy.sessionDurationSeconds) {
                    ForEach(durationChoicesMinutes, id: \.self) { minutes in
                        Text("\(minutes) min").tag(minutes * 60)
                    }
                }
                LabeledContent("Reset", value: "Midnight")
            }

            Section("Controlled apps") {
                Button("Choose Apps & Categories") {
                    showPicker = true
                }
            }

            Section("Session rules") {
                LabeledContent("Pausing", value: "Not allowed")
                LabeledContent("Session consumed", value: "When started")
                LabeledContent("Unused sessions roll over", value: "Off")
            }

            Section {
                Toggle("Screen Sessions enabled", isOn: $policy.isEnabled)
            } footer: {
                Text("Turning this off removes all shields until it's turned back on.")
            }
        }
        .navigationTitle("Sessions & Apps")
        .familyActivityPicker(isPresented: $showPicker, selection: $policy.selection)
        .onAppear {
            if !loaded {
                policy = model.store.policy ?? DailyPolicy()
                loaded = true
            }
        }
        .onDisappear {
            model.savePolicy(policy)
        }
    }
}
