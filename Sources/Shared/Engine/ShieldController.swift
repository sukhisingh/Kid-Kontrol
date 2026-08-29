import Foundation
import FamilyControls
import ManagedSettings

/// Thin wrapper over ManagedSettings — the actual enforcement layer.
/// Shields persist in the OS independent of any process lifecycle.
struct ShieldController {
    private let store = ManagedSettingsStore()

    func applyShields(for policy: DailyPolicy) {
        let selection = policy.selection
        store.shield.applications =
            selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
        store.shield.applicationCategories =
            selection.categoryTokens.isEmpty ? nil : .specific(selection.categoryTokens)
        store.shield.webDomains =
            selection.webDomainTokens.isEmpty ? nil : selection.webDomainTokens
        store.shield.webDomainCategories =
            selection.categoryTokens.isEmpty ? nil : .specific(selection.categoryTokens)
    }

    /// Clears everything this store ever set — guarantees no setting lingers
    /// when a session runs or the product is turned off.
    func clearShields() {
        store.clearAllSettings()
    }
}
