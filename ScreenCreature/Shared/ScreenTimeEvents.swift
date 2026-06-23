//
//  ScreenTimeEvents.swift
//  ScreenCreature (Shared)
//
//  Shared contract between the app (which schedules per-bucket DeviceActivity
//  threshold events) and the NoizooMonitor extension (which reacts to them).
//  Event id encodes the bucket + minutes, e.g. "social_180".
//

import Foundation

enum ScreenTimeEvent {
    /// Name of the daily monitoring schedule.
    static let dailyActivity = "noizoo.daily"

    /// Per-bucket cumulative-usage thresholds (minutes).
    static let thresholds = [60, 180, 300]

    static func id(_ bucket: UsageBucket, _ minutes: Int) -> String {
        "\(bucket.rawValue)_\(minutes)"
    }

    /// Decode a reached event id back into its bucket + minutes.
    static func parse(_ rawValue: String) -> (bucket: UsageBucket, minutes: Int)? {
        let parts = rawValue.split(separator: "_")
        guard
            parts.count == 2,
            let bucket = UsageBucket(rawValue: String(parts[0])),
            let minutes = Int(parts[1])
        else {
            return nil
        }
        return (bucket, minutes)
    }
}
