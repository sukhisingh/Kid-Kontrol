import SwiftUI

struct ParentModeView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var settings = ParentSettings()

    var body: some View {
        List {
            Section("Today") {
                statusRow
            }

            Section {
                NavigationLink("Sessions & Controlled Apps") {
                    PolicySettingsView()
                }
                NavigationLink("Overrides") {
                    OverridesView()
                }
            }

            Section("Notifications") {
                Toggle("Time-remaining warnings", isOn: $settings.notifyWarnings)
                Toggle("Session-complete alert", isOn: $settings.notifyOnComplete)
            }

            #if DEBUG
            Section("Developer") {
                NavigationLink("Debug & Validation Tests") {
                    DebugSettingsView()
                }
            }
            #endif
        }
        .navigationTitle("Parent Settings")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") { dismiss() }
            }
        }
        .onAppear {
            settings = model.store.parentSettings
        }
        .onChange(of: settings.notifyWarnings) { _, _ in save() }
        .onChange(of: settings.notifyOnComplete) { _, _ in save() }
    }

    private var statusRow: some View {
        let usage = model.store.usage
        let allowed = (model.store.policy?.sessionsPerDay ?? 0) + usage.bonusSessions
        return LabeledContent("Sessions used",
                              value: "\(min(usage.sessionsConsumed, allowed)) of \(allowed)")
    }

    private func save() {
        model.saveParentSettings(settings)
    }
}
