import Foundation
import DeviceActivity

/// Schedules the per-session DeviceActivity interval so the Monitor extension
/// gets woken to reshield even when the main app is dead.
///
/// DeviceActivity rejects intervals shorter than ~15 minutes, so short
/// (debug) sessions pad the interval end and use `warningTime` to make
/// `intervalWillEndWarning` fire at the *real* session end. Callbacks are
/// device-usage-coupled and may fire late regardless — the stored
/// `endDate` + `SessionEngine.reconcile()` remain the authority.
struct DeviceActivityScheduler {
    private let activity = DeviceActivityName(AppConstants.activityName)

    func startMonitoring(from start: Date, to end: Date) throws {
        let paddedEnd = max(end, start.addingTimeInterval(AppConstants.minimumMonitoringInterval))

        var warningTime: DateComponents?
        if paddedEnd > end {
            // Padded short session: warn (and reconcile) at the true end.
            let minutes = max(1, Int((paddedEnd.timeIntervalSince(end) / 60).rounded()))
            warningTime = DateComponents(minute: minutes)
        }

        let calendar = Calendar.current
        let components: Set<Calendar.Component> = [.year, .month, .day, .hour, .minute, .second]
        let schedule = DeviceActivitySchedule(
            intervalStart: calendar.dateComponents(components, from: start),
            intervalEnd: calendar.dateComponents(components, from: paddedEnd),
            repeats: false,
            warningTime: warningTime
        )

        let center = DeviceActivityCenter()
        // Replace semantics: one fixed name, one live schedule at a time.
        center.stopMonitoring([activity])
        try center.startMonitoring(activity, during: schedule)
    }

    func stopMonitoring() {
        DeviceActivityCenter().stopMonitoring([activity])
    }
}
