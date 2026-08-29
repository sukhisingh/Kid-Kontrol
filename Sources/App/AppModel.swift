import Foundation
import SwiftUI

/// Observable facade over SessionEngine for the UI. All mutations go through
/// the engine; `state` is recomputed (never incrementally mutated) so the UI
/// can only ever show what the persisted timestamps say.
@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var state: SessionState = .notConfigured
    @Published var onboardingComplete: Bool
    @Published var lastError: String?

    let pinStore = PINStore()

    private let engine = SessionEngine.shared
    private let notifications = NotificationScheduler()

    var store: SharedStore { engine.store }

    init() {
        onboardingComplete = SharedStore.shared.onboardingComplete
        refresh()
    }

    /// Called at every entry point: launch, foregrounding, after any action.
    func refresh() {
        state = engine.reconcile()
    }

    // MARK: - Child actions

    func startSession() {
        do {
            let session = try engine.startSession()
            notifications.scheduleSessionNotifications(for: session, settings: store.parentSettings)
        } catch {
            lastError = error.localizedDescription
        }
        refresh()
    }

    // MARK: - Onboarding

    func requestNotificationAuthorization() async {
        _ = await notifications.requestAuthorization()
    }

    func completeOnboarding(policy: DailyPolicy) {
        var enabled = policy
        enabled.isEnabled = true
        store.policy = enabled
        store.onboardingComplete = true
        onboardingComplete = true
        refresh() // applies shields immediately (spec §23, screen 6)
    }

    // MARK: - Parent settings

    func savePolicy(_ policy: DailyPolicy) {
        store.policy = policy
        refresh()
    }

    func saveParentSettings(_ settings: ParentSettings) {
        store.parentSettings = settings
        if case .sessionActive(let session) = state {
            notifications.scheduleSessionNotifications(for: session, settings: settings)
        }
        refresh()
    }

    // MARK: - Parent overrides

    func addBonusSession() {
        engine.grantExtraSession()
        refresh()
    }

    func addFifteenMinutes() {
        do {
            try engine.extendCurrentSession(by: 15 * 60)
            if case .sessionActive(let session) = engine.reconcile() {
                notifications.scheduleSessionNotifications(for: session, settings: store.parentSettings)
            }
        } catch {
            lastError = error.localizedDescription
        }
        refresh()
    }

    func endCurrentSession() {
        engine.endSessionEarly()
        notifications.cancelAll()
        refresh()
    }

    func lockNow() {
        engine.lockNow()
        notifications.cancelAll()
        refresh()
    }

    func unlockUntilTomorrow() {
        engine.unlockUntilTomorrow()
        refresh()
    }

    func relock() {
        engine.relock()
        refresh()
    }

    func resetToday() {
        engine.resetTodayUsage()
        refresh()
    }
}
