import SwiftUI

#if DEBUG
/// Developer aids for running the validation matrix (README) without
/// waiting 45 minutes per session. Behind the parent PIN and DEBUG only.
struct DebugSettingsView: View {
    @EnvironmentObject private var model: AppModel
    @State private var settings = ParentSettings()

    var body: some View {
        Form {
            Section {
                Toggle("Offer 1/2/5-minute durations", isOn: $settings.debugShortDurations)
            } footer: {
                Text("Short sessions ride on a padded 15-minute DeviceActivity schedule; the shield returns at the true end via the interval warning, notifications, and reconcile-on-open. On an untouched device it can be up to a minute late.")
            }

            Section("Raw state") {
                LabeledContent("State", value: stateDescription)
                LabeledContent("Day key", value: model.store.usage.dayKey)
                LabeledContent("Consumed", value: "\(model.store.usage.sessionsConsumed)")
                LabeledContent("Bonus", value: "\(model.store.usage.bonusSessions)")
                LabeledContent("Last known day", value: model.store.lastKnownDayKey ?? "—")
                if let session = model.store.activeSession {
                    LabeledContent("Session status", value: session.status.rawValue)
                    LabeledContent("Started", value: session.startDate.formatted(date: .omitted, time: .standard))
                    LabeledContent("Ends", value: session.endDate.formatted(date: .omitted, time: .standard))
                }
            }

            Section {
                Button("Force reconcile now") {
                    model.refresh()
                }
            }
        }
        .navigationTitle("Debug")
        .onAppear { settings = model.store.parentSettings }
        .onChange(of: settings.debugShortDurations) { _, _ in
            model.saveParentSettings(settings)
        }
    }

    private var stateDescription: String {
        switch model.state {
        case .notConfigured: return "notConfigured"
        case .locked(let remaining): return "locked(\(remaining))"
        case .sessionActive: return "sessionActive"
        case .dailyLimitReached: return "dailyLimitReached"
        case .parentUnlocked: return "parentUnlocked"
        }
    }
}
#endif
