//
//  UsageMoodPolicy.swift
//  ScreenCreature (Shared)
//
//  THE single source of truth for the mood, from TOTAL usage + the DOMINANT
//  category. Everything (hero, widget, background) reads whatever this writes to
//  CreatureStore, so they always agree.
//
//  Rules:
//    • Night (~22:00–05:00) AND 3h+        → sleepy   (top priority, any category)
//    • < 1h                                → happy
//    • dominant = 勉強/仕事 (productivity) → focused  (long is fine)
//    • dominant = SNS (social)             → 3h+ glitch, else normal
//    • dominant = 動画/ゲーム/その他        → 1–3h normal, 3–5h tired, 5h+ glitch
//

import Foundation

enum UsageKind {
    case social, video, games, productivity, other
}

enum UsageMoodPolicy {

    static let overuseMinutes = 180

    static func classify(_ localizedName: String) -> UsageKind {
        let n = localizedName.lowercased()
        func has(_ keys: [String]) -> Bool { keys.contains { n.contains($0) } }

        if has(["social", "ソーシャル", "sns"]) { return .social }
        if has(["game", "ゲーム"]) { return .games }
        if has(["entertain", "エンタ", "video", "ビデオ", "動画", "ストリーミング", "music", "音楽"]) { return .video }
        if has(["produc", "仕事", "効率", "finance", "ファイナンス", "education", "教育",
                "reading", "読書", "information", "情報", "business", "ビジネス"]) { return .productivity }
        return .other
    }

    static func shortLabel(for kind: UsageKind) -> String? {
        switch kind {
        case .social:       return "SNS"
        case .video:        return "動画・ゲーム"
        case .games:        return "ゲーム"
        case .productivity: return "勉強・仕事"
        case .other:        return nil
        }
    }

    static func mood(totalMinutes: Int, dominantKind: UsageKind, nightLevel: Int) -> CreatureMood {
        if nightLevel >= 65 && totalMinutes >= overuseMinutes { return .sleepy }
        if totalMinutes < 60 { return .happy }

        switch dominantKind {
        case .productivity:
            return .focused
        case .social:
            return totalMinutes >= overuseMinutes ? .glitch : .normal
        case .games, .video, .other:
            if totalMinutes < 180 { return .normal }
            if totalMinutes < 300 { return .tired }
            return .glitch
        }
    }

    /// Primary builder — the monitor passes the dominant bucket's kind directly.
    static func state(totalMinutes: Int,
                      dominantKind: UsageKind,
                      previous: CreatureState,
                      date: Date = Date()) -> CreatureState {
        let night = NightLevel.current(date: date)
        let screenLoad = min(100, totalMinutes * 100 / 360)
        let stress = min(100, screenLoad)

        return CreatureState(
            mood: mood(totalMinutes: totalMinutes, dominantKind: dominantKind, nightLevel: night),
            energy: max(0, 100 - stress),
            stress: stress,
            screenLoad: screenLoad,
            notificationLoad: previous.notificationLoad,
            nightLevel: night,
            focusLevel: previous.focusLevel,
            topCategory: shortLabel(for: dominantKind),
            lastUpdated: date
        )
    }

    /// Convenience for callers that only have a localized category name.
    static func state(totalMinutes: Int,
                      dominantName: String = "",
                      previous: CreatureState,
                      date: Date = Date()) -> CreatureState {
        state(totalMinutes: totalMinutes,
              dominantKind: classify(dominantName),
              previous: previous,
              date: date)
    }
}
