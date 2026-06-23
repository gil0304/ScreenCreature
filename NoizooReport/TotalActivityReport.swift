//
//  TotalActivityReport.swift
//  NoizooReport
//
//  Reads device-wide usage (no app picking), totals today's minutes, resolves
//  the mood via the SHARED UsageMoodPolicy (time + dominant category), and hands
//  it to TotalActivityView — which RENDERS the creature itself. Because a report
//  extension can't reliably hand data back to the app on iOS 26, drawing the
//  creature here is the only way the category-aware judgment is guaranteed to
//  show. (The save below is best-effort and harmless.)
//

import DeviceActivity
import ExtensionKit
import ManagedSettings
import SwiftUI

extension DeviceActivityReport.Context {
    static let totalActivity = Self("Total Activity")
}

struct NoizooReportConfig {
    var totalMinutes: Int
    var dominantCategoryName: String
    var mood: CreatureMood
    var comment: String
}

struct TotalActivityReport: DeviceActivityReportScene {
    let context: DeviceActivityReport.Context = .totalActivity
    let content: (NoizooReportConfig) -> TotalActivityView

    func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> NoizooReportConfig {
        var totalSeconds: TimeInterval = 0
        var secondsByCategory: [String: TimeInterval] = [:]

        for await datum in data {
            for await segment in datum.activitySegments {
                totalSeconds += segment.totalActivityDuration
                for await category in segment.categories {
                    let name = category.category.localizedDisplayName ?? "その他"
                    secondsByCategory[name, default: 0] += category.totalActivityDuration
                }
            }
        }

        let totalMinutes = Int(totalSeconds / 60)
        let dominantName = secondsByCategory.max { $0.value < $1.value }?.key ?? ""

        let previous = CreatureStore.shared.load()
        let state = UsageMoodPolicy.state(totalMinutes: totalMinutes, dominantName: dominantName, previous: previous)

        return NoizooReportConfig(
            totalMinutes: totalMinutes,
            dominantCategoryName: dominantName,
            mood: state.mood,
            comment: CreatureCommentProvider.comment(for: state)
        )
    }
}
