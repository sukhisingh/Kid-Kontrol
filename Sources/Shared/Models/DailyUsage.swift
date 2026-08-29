import Foundation

/// Today's consumption. `dayKey` is a local-calendar "yyyy-MM-dd" string —
/// lexicographically comparable, so conservative day logic is simple string max.
struct DailyUsage: Codable, Equatable {
    var dayKey: String
    /// Incremented the moment START is pressed (spec §14) — never refunded.
    var sessionsConsumed: Int = 0
    /// Extra sessions granted by a parent override today; resets daily.
    var bonusSessions: Int = 0
}
