import Foundation

/// A session is wall-clock time: the absolute `endDate` is the only authority
/// on when it ends. UI countdowns derive from it every tick; it survives
/// force quit and reboot because it lives in the App Group store.
struct ActiveSession: Codable, Equatable {
    let id: UUID
    let startDate: Date
    /// Mutable: the parent "+15 minutes" override extends it.
    var endDate: Date
    var status: Status

    enum Status: String, Codable {
        case active
        case completed
        case endedEarly
    }
}
