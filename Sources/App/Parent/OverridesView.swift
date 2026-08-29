import SwiftUI

/// Parent overrides (spec §13). All reached only through the PIN gate.
struct OverridesView: View {
    @EnvironmentObject private var model: AppModel

    private var sessionIsActive: Bool {
        if case .sessionActive = model.state { return true }
        return false
    }

    private var isParentUnlocked: Bool {
        if case .parentUnlocked = model.state { return true }
        return false
    }

    var body: some View {
        List {
            Section("Give more time") {
                Button("Add one session today") {
                    model.addBonusSession()
                }
                Button("Add 15 minutes to current session") {
                    model.addFifteenMinutes()
                }
                .disabled(!sessionIsActive)
            }

            Section("Restrict") {
                Button("End current session now") {
                    model.endCurrentSession()
                }
                .disabled(!sessionIsActive)
                Button("Lock now (until tomorrow)", role: .destructive) {
                    model.lockNow()
                }
            }

            Section("Open up") {
                if isParentUnlocked {
                    Button("Re-lock now") {
                        model.relock()
                    }
                } else {
                    Button("Unlock everything until tomorrow") {
                        model.unlockUntilTomorrow()
                    }
                }
                Button("Reset today's sessions") {
                    model.resetToday()
                }
            }
        }
        .navigationTitle("Overrides")
    }
}
