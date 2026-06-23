//
//  ScreenCreatureWidget.swift
//  ScreenCreatureWidget
//
//  Home-screen widget that mirrors the same CreatureState the app last wrote to
//  the App Group. Display is delegated to WidgetNoizooView.
//

import WidgetKit
import SwiftUI

struct CreatureWidgetEntry: TimelineEntry {
    let date: Date
    let state: CreatureState
}

struct ScreenCreatureProvider: TimelineProvider {
    func placeholder(in context: Context) -> CreatureWidgetEntry {
        CreatureWidgetEntry(date: Date(), state: .defaultValue)
    }

    func getSnapshot(in context: Context, completion: @escaping (CreatureWidgetEntry) -> Void) {
        completion(CreatureWidgetEntry(date: Date(), state: CreatureStore.shared.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CreatureWidgetEntry>) -> Void) {
        let state = CreatureStore.shared.load()
        let entry = CreatureWidgetEntry(date: Date(), state: state)

        // Refresh periodically as a safety net; the app also pokes WidgetKit via
        // WidgetCenter whenever it saves a new state.
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date())
            ?? Date().addingTimeInterval(1800)

        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }
}

struct ScreenCreatureWidget: Widget {
    let kind = "ScreenCreatureWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ScreenCreatureProvider()) { entry in
            WidgetNoizooView(state: entry.state)
                .containerBackground(for: .widget) {
                    WidgetNoizooBackground(mood: entry.state.mood)
                }
        }
        .configurationDisplayName("Screen Creature")
        .description("スマホの使い方から変化するNoizooを表示します。")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

#Preview(as: .systemSmall) {
    ScreenCreatureWidget()
} timeline: {
    CreatureWidgetEntry(date: .now, state: .defaultValue)
    CreatureWidgetEntry(date: .now, state: CreatureStateResolverPreview.glitch)
}

/// Tiny preview-only helper so the canvas can show a non-default mood without
/// depending on app-target code.
private enum CreatureStateResolverPreview {
    static let glitch = CreatureState(
        mood: .glitch,
        energy: 10,
        stress: 90,
        screenLoad: 95,
        notificationLoad: 80,
        nightLevel: 20,
        focusLevel: 10,
        lastUpdated: .now
    )
}
