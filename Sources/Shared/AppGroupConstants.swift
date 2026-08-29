import Foundation

/// Identifiers shared by the main app and all Screen Time extensions.
/// If you rename the bundle-ID prefix, update `appGroupID` here AND the
/// app-group string in all four Config/*.entitlements files.
enum AppConstants {
    static let appGroupID = "group.com.kidkontrol.screensessions"

    /// Fixed DeviceActivity name. Only one session runs at a time, so every
    /// `startMonitoring` replaces the previous schedule and `stopMonitoring`
    /// is unambiguous — per-session names would leak stale monitors.
    static let activityName = "com.kidkontrol.session"

    /// DeviceActivity rejects monitoring intervals shorter than ~15 minutes.
    static let minimumMonitoringInterval: TimeInterval = 15 * 60

    /// Session duration choices offered to parents, in minutes.
    static let standardDurationsMinutes = [15, 30, 45, 60]

    /// Extra short durations for running the validation matrix in DEBUG.
    static let debugDurationsMinutes = [1, 2, 5]

    static let sessionsPerDayRange = 1...6
}

/// Keys in the App Group UserDefaults suite.
enum StoreKey: String {
    case dailyPolicy
    case dailyUsage
    case activeSession
    case parentSettings
    case overrideState
    case lastKnownDayKey
    case onboardingComplete
}

/// Stable local-notification identifiers so cancel/reschedule is an exact replace.
enum NotificationID {
    static let complete = "session.complete"

    static func warning(minutes: Int) -> String { "session.warning.\(minutes)" }

    static var all: [String] {
        [warning(minutes: 15), warning(minutes: 5), warning(minutes: 1), complete]
    }
}
