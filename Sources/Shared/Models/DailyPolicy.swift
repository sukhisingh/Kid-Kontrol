import Foundation
import FamilyControls

/// The parent-configured rule. `selection` holds Apple's privacy-preserving
/// tokens for the shielded apps/categories/websites; it is Codable and is
/// persisted as part of this policy blob in the App Group.
struct DailyPolicy: Codable {
    var sessionsPerDay: Int = 3
    var sessionDurationSeconds: Int = 45 * 60
    /// Local hour at which the daily allowance resets. V1 fixes this at 0
    /// (midnight); kept in the model for future flexibility.
    var resetHour: Int = 0
    var selection = FamilyActivitySelection()
    /// False until onboarding finishes; nothing is shielded while false.
    var isEnabled: Bool = false
}
