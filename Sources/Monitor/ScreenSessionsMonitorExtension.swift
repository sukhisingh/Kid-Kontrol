import DeviceActivity
import Foundation

/// Woken by the system for the per-session schedule, with or without the
/// main app running. Every callback funnels into `reconcile()`, which is
/// idempotent and timestamp-driven, so late, early, or duplicate callbacks
/// are all harmless. `intervalWillEndWarning` matters for debug-short
/// sessions: the schedule is padded to DeviceActivity's ~15-minute minimum
/// and the warning is aimed at the session's true end.
class ScreenSessionsMonitorExtension: DeviceActivityMonitor {
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        SessionEngine.shared.reconcile()
    }

    override func intervalWillEndWarning(for activity: DeviceActivityName) {
        super.intervalWillEndWarning(for: activity)
        SessionEngine.shared.reconcile()
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        SessionEngine.shared.reconcile()
    }
}
