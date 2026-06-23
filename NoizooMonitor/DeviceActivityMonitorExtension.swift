//
//  DeviceActivityMonitorExtension.swift
//  NoizooMonitor
//
//  Background writer with CATEGORY awareness. Each event id encodes which bucket
//  (SNS / 動画・ゲーム / 勉強・仕事) crossed which usage threshold. We accumulate
//  per-bucket levels for the day, derive the dominant category + total, run the
//  shared UsageMoodPolicy, and persist via CreatureStore (which reloads the
//  widget). This is what gets category-aware mood all the way to the widget.
//
//  Class name must match NSExtensionPrincipalClass in Info.plist.
//

import DeviceActivity

class DeviceActivityMonitorExtension: DeviceActivityMonitor {

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        CreatureStore.shared.resetBucketLevels()   // new day
        recompute()
    }

    override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventDidReachThreshold(event, activity: activity)
        if let parsed = ScreenTimeEvent.parse(event.rawValue) {
            CreatureStore.shared.recordBucket(parsed.bucket.rawValue, minutes: parsed.minutes)
        }
        recompute()
    }

    /// Derive dominant category + total from today's bucket levels and save.
    private func recompute() {
        let levels = CreatureStore.shared.loadBucketLevels()      // [bucketRaw: minutes]
        let total = levels.values.reduce(0, +)
        let dominantRaw = levels.max { $0.value < $1.value }?.key
        let dominantKind = dominantRaw.flatMap { UsageBucket(rawValue: $0)?.kind } ?? .other

        let previous = CreatureStore.shared.load()
        let state = UsageMoodPolicy.state(totalMinutes: total, dominantKind: dominantKind, previous: previous)
        CreatureStore.shared.save(state)
    }
}
