//
//  UsageBucket.swift
//  ScreenCreature (Shared)
//
//  The user sorts their apps into these buckets ONCE. Because we know which
//  bucket is which (we prompted for it), the NoizooMonitor can tell which
//  category crossed a usage threshold — the only way to get category-aware mood
//  all the way out to the widget (Screen Time hides category identity from the
//  monitor otherwise, and the report can't export it).
//

import Foundation

enum UsageBucket: String, CaseIterable, Identifiable, Hashable {
    case social         // SNS
    case entertainment  // 動画・ゲーム
    case productivity   // 勉強・仕事

    var id: String { rawValue }

    var label: String {
        switch self {
        case .social:        return "SNS"
        case .entertainment: return "動画・ゲーム"
        case .productivity:  return "勉強・仕事"
        }
    }

    var hint: String {
        switch self {
        case .social:        return "X / Instagram など"
        case .entertainment: return "YouTube / ゲーム / 配信 など"
        case .productivity:  return "メモ / 学習 / 仕事 など"
        }
    }

    var kind: UsageKind {
        switch self {
        case .social:        return .social
        case .entertainment: return .video      // → tired (games/video share this)
        case .productivity:  return .productivity
        }
    }
}
