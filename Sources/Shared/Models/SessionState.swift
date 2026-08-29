import Foundation

/// The single state the whole UI switches on. Computed (never stored) by
/// `SessionEngine.reconcile()` from the persisted timestamps and counts.
enum SessionState: Equatable {
    case notConfigured
    case locked(remaining: Int)
    case sessionActive(ActiveSession)
    case dailyLimitReached
    case parentUnlocked(until: Date)
}
