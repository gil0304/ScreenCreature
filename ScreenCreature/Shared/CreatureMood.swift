//
//  CreatureMood.swift
//  ScreenCreature (Shared)
//
//  The six moods Noizoo can be in. Shared between the app and the widget.
//

import Foundation

enum CreatureMood: Int, Codable, CaseIterable, Identifiable {
    case normal = 0
    case happy = 1
    case focused = 2
    case tired = 3
    case sleepy = 4
    case glitch = 5

    var id: Int { rawValue }

    /// English label, used for debug buttons.
    var title: String {
        switch self {
        case .normal:
            return "Normal"
        case .happy:
            return "Happy"
        case .focused:
            return "Focused"
        case .tired:
            return "Tired"
        case .sleepy:
            return "Sleepy"
        case .glitch:
            return "Glitch"
        }
    }

    /// Japanese label shown to the user in the app and widget.
    var japaneseLabel: String {
        switch self {
        case .normal:
            return "ふつう"
        case .happy:
            return "ごきげん"
        case .focused:
            return "集中中"
        case .tired:
            return "つかれ気味"
        case .sleepy:
            return "ねむい"
        case .glitch:
            return "ノイズ中"
        }
    }
}
