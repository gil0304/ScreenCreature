//
//  CreatureStateResolver.swift
//  ScreenCreature (App)
//
//  Turns raw "usage" signals into a CreatureState. This is deliberately the
//  only place that decides a mood, so that a future Screen Time integration can
//  feed real numbers in here without touching any UI code.
//

import Foundation

enum CreatureStateResolver {
    static func resolve(
        screenLoad: Int,
        notificationLoad: Int,
        nightLevel: Int,
        focusLevel: Int
    ) -> CreatureState {
        let stress = min(100, Int(Double(screenLoad) * 0.6 + Double(notificationLoad) * 0.4))
        let energy = max(0, 100 - stress)

        let mood: CreatureMood

        if screenLoad >= 85 || notificationLoad >= 85 || stress >= 85 {
            mood = .glitch
        } else if nightLevel >= 65 {
            mood = .sleepy
        } else if focusLevel >= 70 {
            mood = .focused
        } else if screenLoad >= 65 || stress >= 60 {
            mood = .tired
        } else if energy >= 75 {
            mood = .happy
        } else {
            mood = .normal
        }

        return CreatureState(
            mood: mood,
            energy: energy,
            stress: stress,
            screenLoad: screenLoad,
            notificationLoad: notificationLoad,
            nightLevel: nightLevel,
            focusLevel: focusLevel,
            lastUpdated: Date()
        )
    }
}
