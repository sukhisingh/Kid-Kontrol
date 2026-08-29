import Foundation

struct ParentSettings: Codable {
    var notifyWarnings: Bool = true
    /// Minutes-remaining marks for warning notifications.
    var warningMinutes: [Int] = [15, 5, 1]
    var notifyOnComplete: Bool = true
    /// Unlocks 1/2/5-minute durations in parent settings for running the
    /// validation test matrix (DEBUG builds only surface the toggle).
    var debugShortDurations: Bool = false
}
