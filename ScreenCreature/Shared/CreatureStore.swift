//
//  CreatureStore.swift
//  ScreenCreature (Shared)
//
//  Single source of truth shared between the app, the widget, and the Screen
//  Time extensions via an App Group. Also tracks per-bucket usage levels for
//  today so the monitor can derive the dominant category + total.
//

import Foundation
import WidgetKit

/// The one place to change the App Group identifier. Must match every target's
/// `.entitlements`.
enum AppGroupConfig {
    static let suiteName = "group.com.gil.screencreature"
}

final class CreatureStore {
    static let shared = CreatureStore()

    private let key = "creature_state"
    private let bucketKey = "bucket_levels"
    private let bucketDateKey = "bucket_levels_date"

    private init() {}

    private var defaults: UserDefaults? {
        UserDefaults(suiteName: AppGroupConfig.suiteName)
    }

    // MARK: - Creature state

    func load() -> CreatureState {
        guard
            let data = defaults?.data(forKey: key),
            let state = try? JSONDecoder().decode(CreatureState.self, from: data)
        else {
            return .defaultValue
        }

        // Stale-day guard: don't keep showing yesterday's mood.
        if !Calendar.current.isDateInToday(state.lastUpdated) {
            return .defaultValue
        }

        return state
    }

    func save(_ state: CreatureState, reloadWidget: Bool = true) {
        guard let data = try? JSONEncoder().encode(state) else { return }
        defaults?.set(data, forKey: key)
        // WidgetKit reloads are budget-limited; skip the nudge for high-frequency
        // writes (e.g. the 5s debug auto-cycle) so it doesn't exhaust the budget.
        if reloadWidget {
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    // MARK: - Per-bucket usage levels (today)

    /// Highest threshold (minutes) reached per bucket today. Empty if a new day.
    func loadBucketLevels() -> [String: Int] {
        guard
            let stamp = defaults?.object(forKey: bucketDateKey) as? Date,
            Calendar.current.isDateInToday(stamp),
            let dict = defaults?.dictionary(forKey: bucketKey) as? [String: Int]
        else {
            return [:]
        }
        return dict
    }

    /// Record that `bucket` reached `minutes` today (monotonic per day).
    func recordBucket(_ bucket: String, minutes: Int) {
        var dict = loadBucketLevels()
        dict[bucket] = max(dict[bucket] ?? 0, minutes)
        defaults?.set(dict, forKey: bucketKey)
        defaults?.set(Date(), forKey: bucketDateKey)
    }

    func resetBucketLevels() {
        defaults?.set([String: Int](), forKey: bucketKey)
        defaults?.set(Date(), forKey: bucketDateKey)
    }
}
