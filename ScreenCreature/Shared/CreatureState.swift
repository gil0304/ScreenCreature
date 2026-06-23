//
//  CreatureState.swift
//  ScreenCreature (Shared)
//
//  The full snapshot of Noizoo's condition. Persisted to the App Group so the
//  widget reads exactly the same state the app last wrote.
//
//  Every numeric field is expressed on a 0...100 scale.
//

import Foundation

struct CreatureState: Codable, Equatable {
    var mood: CreatureMood
    var energy: Int
    var stress: Int
    var screenLoad: Int
    var notificationLoad: Int
    var nightLevel: Int
    var focusLevel: Int
    /// Short label of the most-used category today (e.g. "SNS"), for the
    /// one-line comment. nil when unknown (e.g. background, no category).
    var topCategory: String? = nil
    var lastUpdated: Date

    static let defaultValue = CreatureState(
        mood: .normal,
        energy: 60,
        stress: 20,
        screenLoad: 30,
        notificationLoad: 20,
        nightLevel: 0,
        focusLevel: 40,
        lastUpdated: Date()
    )
}
