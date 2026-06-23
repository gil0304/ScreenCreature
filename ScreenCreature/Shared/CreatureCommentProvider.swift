//
//  CreatureCommentProvider.swift
//  ScreenCreature (Shared)
//
//  The one-line message shown under Noizoo. Friendly and non-judgemental, and
//  it names the overused category when known (e.g. "今日はSNSを使いすぎかも").
//

import Foundation

enum CreatureCommentProvider {
    static func comment(for state: CreatureState) -> String {
        let cat = state.topCategory

        switch state.mood {
        case .normal:
            return "ノイズーはスマホの中をふわふわ漂ってるよ。"
        case .happy:
            return "今日はいい感じ。ノイズーもごきげんだよ。"
        case .focused:
            if let cat {
                return "\(cat)に集中できてるね。いい調子。"
            }
            return "集中できてるみたい。いい調子だね。"
        case .tired:
            if let cat {
                return "今日は\(cat)を使いすぎかも。ちょっと休もうか。"
            }
            return "ちょっとスマホ疲れみたい。少し休もう。"
        case .sleepy:
            return "もう夜だね。そろそろ画面を閉じて休もうか。"
        case .glitch:
            if let cat {
                return "\(cat)の使いすぎでノイズーが暴走中…ひと休みしよ。"
            }
            return "使いすぎでノイズーが暴走中。少し休憩しよう。"
        }
    }
}
