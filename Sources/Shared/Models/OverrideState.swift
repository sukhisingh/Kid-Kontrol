import Foundation

/// Parent overrides. Both expire at the daily reset.
struct OverrideState: Codable, Equatable {
    /// "Unlock until tomorrow": shields stay down until this instant,
    /// without consuming sessions.
    var unlockedUntil: Date? = nil
    /// "Lock now": no further sessions until the daily reset.
    var lockedUntilReset: Bool = false
}
