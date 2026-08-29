import Foundation

/// Typed Codable-JSON storage over the App Group UserDefaults suite.
/// Both the main app and every extension read/write through this — nothing
/// meaningful may live only in memory.
final class SharedStore {
    static let shared = SharedStore()

    private let defaults: UserDefaults
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(defaults: UserDefaults? = nil) {
        // Falling back to .standard only happens if the App Group is
        // misconfigured; state would then not be shared with extensions,
        // but reconcile-on-entry still keeps each process fail-closed.
        self.defaults = defaults
            ?? UserDefaults(suiteName: AppConstants.appGroupID)
            ?? .standard

        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .iso8601
        encoder = enc

        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        decoder = dec
    }

    // MARK: - Generic helpers

    private func read<T: Codable>(_ key: StoreKey) -> T? {
        guard let data = defaults.data(forKey: key.rawValue) else { return nil }
        return try? decoder.decode(T.self, from: data)
    }

    private func write<T: Codable>(_ value: T?, key: StoreKey) {
        guard let value else {
            defaults.removeObject(forKey: key.rawValue)
            return
        }
        if let data = try? encoder.encode(value) {
            defaults.set(data, forKey: key.rawValue)
        }
    }

    // MARK: - Typed accessors

    var policy: DailyPolicy? {
        get { read(.dailyPolicy) }
        set { write(newValue, key: .dailyPolicy) }
    }

    var usage: DailyUsage {
        get { read(.dailyUsage) ?? DailyUsage(dayKey: DateUtils.dayKey(for: Date())) }
        set { write(newValue, key: .dailyUsage) }
    }

    var activeSession: ActiveSession? {
        get { read(.activeSession) }
        set { write(newValue, key: .activeSession) }
    }

    var parentSettings: ParentSettings {
        get { read(.parentSettings) ?? ParentSettings() }
        set { write(newValue, key: .parentSettings) }
    }

    var overrideState: OverrideState {
        get { read(.overrideState) ?? OverrideState() }
        set { write(newValue, key: .overrideState) }
    }

    var lastKnownDayKey: String? {
        get { defaults.string(forKey: StoreKey.lastKnownDayKey.rawValue) }
        set { defaults.set(newValue, forKey: StoreKey.lastKnownDayKey.rawValue) }
    }

    var onboardingComplete: Bool {
        get { defaults.bool(forKey: StoreKey.onboardingComplete.rawValue) }
        set { defaults.set(newValue, forKey: StoreKey.onboardingComplete.rawValue) }
    }
}
