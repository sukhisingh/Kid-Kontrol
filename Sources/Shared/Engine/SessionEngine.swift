import Foundation

enum SessionError: Error, LocalizedError {
    case notConfigured
    case noSessionsRemaining
    case alreadyActive
    case deviceUnlockedByParent
    case monitoringFailed(Error)

    var errorDescription: String? {
        switch self {
        case .notConfigured:
            return "Screen Sessions isn't set up yet."
        case .noSessionsRemaining:
            return "No sessions left today."
        case .alreadyActive:
            return "A session is already running."
        case .deviceUnlockedByParent:
            return "A parent unlock is active — no session needed."
        case .monitoringFailed:
            return "Couldn't start the session. Please try again."
        }
    }
}

/// The deterministic state machine (spec §11). Everything is keyed off the
/// persisted absolute timestamps; `reconcile()` is idempotent and is called
/// at every entry point of every process — app launch, foregrounding, every
/// user action, and every DeviceActivity callback. Late or duplicate
/// callbacks are therefore harmless.
final class SessionEngine {
    static let shared = SessionEngine()

    let store: SharedStore
    private let shields: ShieldController
    private let scheduler: DeviceActivityScheduler

    init(store: SharedStore = .shared,
         shields: ShieldController = ShieldController(),
         scheduler: DeviceActivityScheduler = DeviceActivityScheduler()) {
        self.store = store
        self.shields = shields
        self.scheduler = scheduler
    }

    // MARK: - Reconcile (the single authority)

    @discardableResult
    func reconcile(now: Date = Date()) -> SessionState {
        guard let policy = store.policy, policy.isEnabled else {
            return .notConfigured
        }

        // Conservative day tracking: take the lexicographic max of today and
        // the last day we ever saw, so a backwards clock or timezone move can
        // never re-grant sessions (spec §17). Moving forward resets normally.
        let today = DateUtils.dayKey(for: now)
        let effectiveDay = max(today, store.lastKnownDayKey ?? today)
        store.lastKnownDayKey = effectiveDay

        // Expire an over-time session.
        if var session = store.activeSession, session.status == .active, now >= session.endDate {
            session.status = .completed
            store.activeSession = session
            scheduler.stopMonitoring()
            shields.applyShields(for: policy)
        }

        // Daily reset: counts and overrides only. A session that is still
        // live keeps running across midnight and finishes its wall-clock
        // time (spec: midnight crossover).
        if store.usage.dayKey < effectiveDay {
            store.usage = DailyUsage(dayKey: effectiveDay)
            store.overrideState = OverrideState()
            if store.activeSession?.status != .active {
                store.activeSession = nil
            }
        }

        // Compute state — order matters.
        if let session = store.activeSession, session.status == .active, now < session.endDate {
            // Self-healing: after a reboot or crash mid-session, re-clearing
            // here restores the unshielded state the session promised.
            shields.clearShields()
            return .sessionActive(session)
        }

        if let until = store.overrideState.unlockedUntil, now < until {
            shields.clearShields()
            return .parentUnlocked(until: until)
        }

        let allowed = policy.sessionsPerDay + store.usage.bonusSessions
        let remaining = max(0, allowed - store.usage.sessionsConsumed)
        shields.applyShields(for: policy)

        if store.overrideState.lockedUntilReset || remaining == 0 {
            return .dailyLimitReached
        }
        return .locked(remaining: remaining)
    }

    // MARK: - Session lifecycle

    /// Fail closed: the session is consumed and persisted before monitoring
    /// starts; if monitoring cannot start, everything rolls back and the
    /// shields are never lifted.
    @discardableResult
    func startSession(now: Date = Date()) throws -> ActiveSession {
        switch reconcile(now: now) {
        case .notConfigured:
            throw SessionError.notConfigured
        case .sessionActive:
            throw SessionError.alreadyActive
        case .parentUnlocked:
            throw SessionError.deviceUnlockedByParent
        case .dailyLimitReached:
            throw SessionError.noSessionsRemaining
        case .locked(let remaining):
            guard remaining > 0 else { throw SessionError.noSessionsRemaining }
        }

        guard let policy = store.policy else { throw SessionError.notConfigured }

        let session = ActiveSession(
            id: UUID(),
            startDate: now,
            endDate: now.addingTimeInterval(TimeInterval(policy.sessionDurationSeconds)),
            status: .active
        )

        // Consumed immediately at START (spec §14) — the timer decides when
        // access ends, not whether the session counts.
        var usage = store.usage
        usage.sessionsConsumed += 1
        store.usage = usage
        store.activeSession = session

        do {
            try scheduler.startMonitoring(from: session.startDate, to: session.endDate)
        } catch {
            usage.sessionsConsumed -= 1
            store.usage = usage
            store.activeSession = nil
            throw SessionError.monitoringFailed(error)
        }

        shields.clearShields()
        return session
    }

    /// Parent override. The consumed count is NOT refunded.
    func endSessionEarly(now: Date = Date()) {
        guard var session = store.activeSession, session.status == .active else { return }
        session.status = .endedEarly
        session.endDate = min(session.endDate, now)
        store.activeSession = session
        scheduler.stopMonitoring()
        if let policy = store.policy, policy.isEnabled {
            shields.applyShields(for: policy)
        }
    }

    // MARK: - Parent overrides

    func grantExtraSession(now: Date = Date()) {
        reconcile(now: now)
        var usage = store.usage
        usage.bonusSessions += 1
        store.usage = usage
        reconcile(now: now)
    }

    /// Extends the running session. On failure the session keeps its
    /// original end date (notifications and reconcile-on-entry still cover
    /// expiry even though the old monitor was replaced).
    func extendCurrentSession(by seconds: TimeInterval, now: Date = Date()) throws {
        guard var session = store.activeSession, session.status == .active,
              now < session.endDate else { return }
        let newEnd = session.endDate.addingTimeInterval(seconds)
        do {
            try scheduler.startMonitoring(from: now, to: newEnd)
        } catch {
            throw SessionError.monitoringFailed(error)
        }
        session.endDate = newEnd
        store.activeSession = session
        shields.clearShields()
    }

    func lockNow(now: Date = Date()) {
        if store.activeSession?.status == .active {
            endSessionEarly(now: now)
        }
        var override = store.overrideState
        override.lockedUntilReset = true
        override.unlockedUntil = nil
        store.overrideState = override
        reconcile(now: now)
    }

    /// Shields stay down until the start of the next day; does NOT consume sessions.
    func unlockUntilTomorrow(now: Date = Date()) {
        var override = store.overrideState
        override.lockedUntilReset = false
        override.unlockedUntil = DateUtils.startOfNextDay(after: now)
        store.overrideState = override
        reconcile(now: now)
    }

    func relock(now: Date = Date()) {
        var override = store.overrideState
        override.unlockedUntil = nil
        store.overrideState = override
        reconcile(now: now)
    }

    func resetTodayUsage(now: Date = Date()) {
        let today = DateUtils.dayKey(for: now)
        let effectiveDay = max(today, store.lastKnownDayKey ?? today)
        store.usage = DailyUsage(dayKey: effectiveDay)
        var override = store.overrideState
        override.lockedUntilReset = false
        store.overrideState = override
        reconcile(now: now)
    }
}
