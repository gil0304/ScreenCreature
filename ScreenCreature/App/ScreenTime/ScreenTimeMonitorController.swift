//
//  ScreenTimeMonitorController.swift
//  ScreenCreature (App)
//
//  Holds the per-bucket app selections (sorted once by the user) and registers
//  one daily DeviceActivity schedule with a usage-threshold event per bucket per
//  threshold. The NoizooMonitor reacts to those events with category awareness.
//

import Foundation
import FamilyControls
import DeviceActivity

@MainActor
@Observable
final class ScreenTimeMonitorController {

    /// One app selection per bucket. Persisted to the App Group.
    var selections: [UsageBucket: FamilyActivitySelection] = [:]

    private(set) var isMonitoring = false

    private let center = DeviceActivityCenter()
    private let activity = DeviceActivityName(ScreenTimeEvent.dailyActivity)
    private let defaults = UserDefaults(suiteName: AppGroupConfig.suiteName)

    init() {
        loadSelections()
        isMonitoring = center.activities.contains(activity)
    }

    // MARK: - Selection access

    func selection(for bucket: UsageBucket) -> FamilyActivitySelection {
        selections[bucket] ?? FamilyActivitySelection()
    }

    func setSelection(_ selection: FamilyActivitySelection, for bucket: UsageBucket) {
        selections[bucket] = selection
        saveSelections()
    }

    func count(for bucket: UsageBucket) -> Int {
        let s = selection(for: bucket)
        return s.applicationTokens.count + s.categoryTokens.count + s.webDomainTokens.count
    }

    func isAssigned(_ bucket: UsageBucket) -> Bool { count(for: bucket) > 0 }

    var hasAnySelection: Bool {
        UsageBucket.allCases.contains { isAssigned($0) }
    }

    private func saveSelections() {
        for bucket in UsageBucket.allCases {
            guard let sel = selections[bucket], let data = try? JSONEncoder().encode(sel) else { continue }
            defaults?.set(data, forKey: "sel_\(bucket.rawValue)")
        }
    }

    private func loadSelections() {
        for bucket in UsageBucket.allCases {
            guard
                let data = defaults?.data(forKey: "sel_\(bucket.rawValue)"),
                let sel = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
            else { continue }
            selections[bucket] = sel
        }
    }

    // MARK: - Monitoring

    /// (Re)register the daily schedule with a threshold event per assigned bucket.
    func startMonitoring() {
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )

        var events: [DeviceActivityEvent.Name: DeviceActivityEvent] = [:]
        for bucket in UsageBucket.allCases {
            let sel = selection(for: bucket)
            guard !sel.applicationTokens.isEmpty
                    || !sel.categoryTokens.isEmpty
                    || !sel.webDomainTokens.isEmpty else { continue }

            for minutes in ScreenTimeEvent.thresholds {
                let name = DeviceActivityEvent.Name(ScreenTimeEvent.id(bucket, minutes))
                events[name] = DeviceActivityEvent(
                    applications: sel.applicationTokens,
                    categories: sel.categoryTokens,
                    webDomains: sel.webDomainTokens,
                    threshold: DateComponents(minute: minutes)
                )
            }
        }

        guard !events.isEmpty else {
            isMonitoring = false
            return
        }

        do {
            center.stopMonitoring([activity])
            try center.startMonitoring(activity, during: schedule, events: events)
            isMonitoring = true
        } catch {
            isMonitoring = false
        }
    }

    func stopMonitoring() {
        center.stopMonitoring([activity])
        isMonitoring = false
    }
}
