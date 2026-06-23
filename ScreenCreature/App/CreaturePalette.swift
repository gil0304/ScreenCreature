//
//  CreaturePalette.swift
//  ScreenCreature (App)
//
//  One place for the app's colors. The chrome is intentionally light and
//  high-contrast (the creature art is a light-background sticker style), while
//  the creature itself sits on a dark "screen" panel so its additive glow and
//  glitch particles read properly.
//

import SwiftUI

enum CreaturePalette {
    // Light app background.
    static let backgroundTop = Color(red: 0.95, green: 0.96, blue: 0.99)
    static let backgroundBottom = Color(red: 0.88, green: 0.90, blue: 0.97)

    // Cards.
    static let card = Color.white
    static let cardShadow = Color.black.opacity(0.08)

    // The dark viewport the creature lives in.
    static let stageTop = Color(red: 0.15, green: 0.17, blue: 0.27)
    static let stageBottom = Color(red: 0.07, green: 0.08, blue: 0.14)

    // Text.
    static let textPrimary = Color(red: 0.11, green: 0.12, blue: 0.20)
    static let textSecondary = Color(red: 0.39, green: 0.42, blue: 0.52)

    // Accent (matches the creature's blue/indigo).
    static let accent = Color(red: 0.35, green: 0.41, blue: 0.95)

    static var backgroundGradient: LinearGradient {
        LinearGradient(colors: [backgroundTop, backgroundBottom],
                       startPoint: .top, endPoint: .bottom)
    }

    static var stageGradient: LinearGradient {
        LinearGradient(colors: [stageTop, stageBottom],
                       startPoint: .top, endPoint: .bottom)
    }
}

extension View {
    /// Standard white card treatment used across the app.
    func creatureCard(cornerRadius: CGFloat = 24) -> some View {
        self
            .background(CreaturePalette.card, in: RoundedRectangle(cornerRadius: cornerRadius))
            .shadow(color: CreaturePalette.cardShadow, radius: 10, y: 4)
    }
}
