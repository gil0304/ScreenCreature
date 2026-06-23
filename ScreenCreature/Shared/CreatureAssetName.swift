//
//  CreatureAssetName.swift
//  ScreenCreature (Shared)
//
//  Maps a mood to the matching image set in the asset catalog. The names here
//  must never change — they are shared by the SpriteKit scene (app) and the
//  SwiftUI Image (widget). Extensions are intentionally omitted.
//

import Foundation

enum CreatureAssetName {
    static func imageName(for mood: CreatureMood) -> String {
        switch mood {
        case .normal:
            return "creature_normal"
        case .happy:
            return "creature_happy"
        case .focused:
            return "creature_focused"
        case .tired:
            return "creature_tired"
        case .sleepy:
            return "creature_sleepy"
        case .glitch:
            return "creature_glitch"
        }
    }
}
