//
//  WidgetNoizooView.swift
//  ScreenCreatureWidget
//
//  The widget never uses SpriteKit — it just shows the per-mood PNG plus a
//  short label on a soft, mood-tinted background. Colors are set explicitly so
//  the text stays readable on the Home Screen in both light and dark mode.
//

import SwiftUI
import WidgetKit

/// Readable text colors that don't flip with the system appearance (the widget
/// background is always light).
private enum WidgetPalette {
    static let textPrimary = Color(red: 0.11, green: 0.12, blue: 0.20)
    static let textSecondary = Color(red: 0.36, green: 0.39, blue: 0.50)
}

struct WidgetNoizooView: View {
    @Environment(\.widgetFamily) private var family
    let state: CreatureState

    var body: some View {
        switch family {
        case .systemMedium:
            mediumLayout
        default:
            smallLayout
        }
    }

    // MARK: - Layouts

    private var smallLayout: some View {
        VStack(spacing: 6) {
            creatureImage
                .frame(maxHeight: 92)

            Text(state.mood.japaneseLabel)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(WidgetPalette.textPrimary)
                .lineLimit(1)
                .contentTransition(.opacity)

            Text(shortComment(for: state.mood))
                .font(.caption2)
                .foregroundStyle(WidgetPalette.textSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
    }

    private var mediumLayout: some View {
        HStack(spacing: 14) {
            creatureImage
                .frame(maxWidth: 116, maxHeight: 116)

            VStack(alignment: .leading, spacing: 6) {
                Text("Noizoo")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(WidgetPalette.textSecondary)
                Text(state.mood.japaneseLabel)
                    .font(.headline)
                    .foregroundStyle(WidgetPalette.textPrimary)
                    .lineLimit(1)
                    .contentTransition(.opacity)
                Text(CreatureCommentProvider.comment(for: state))
                    .font(.caption)
                    .foregroundStyle(WidgetPalette.textSecondary)
                    .lineLimit(3)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Pieces

    private var creatureImage: some View {
        Image(CreatureAssetName.imageName(for: state.mood))
            .resizable()
            .scaledToFit()
            // Animate the swap when the mood changes between timeline entries
            // (WidgetKit animates entry changes on iOS 17+): a soft crossfade
            // with a little scale pop.
            .id(state.mood)
            .transition(.scale(scale: 0.82).combined(with: .opacity))
    }

    private func shortComment(for mood: CreatureMood) -> String {
        switch mood {
        case .normal:
            return "ふわふわ中"
        case .happy:
            return "調子よさそう"
        case .focused:
            return "ノイズ整列"
        case .tired:
            return "つかれ気味"
        case .sleepy:
            return "夜行性"
        case .glitch:
            return "ノイズ暴走"
        }
    }
}

/// Soft, light, mood-tinted backdrop used behind the creature via
/// `containerBackground`. Light on purpose: the creature art is drawn for a
/// light background (it carries its own soft drop shadow).
struct WidgetNoizooBackground: View {
    let mood: CreatureMood

    var body: some View {
        LinearGradient(
            colors: tint,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var tint: [Color] {
        switch mood {
        case .normal:
            return [Color(red: 0.92, green: 0.94, blue: 0.99), Color(red: 0.85, green: 0.89, blue: 0.97)]
        case .happy:
            return [Color(red: 0.99, green: 0.95, blue: 0.84), Color(red: 0.98, green: 0.90, blue: 0.78)]
        case .focused:
            return [Color(red: 0.87, green: 0.95, blue: 0.97), Color(red: 0.80, green: 0.91, blue: 0.95)]
        case .tired:
            return [Color(red: 0.93, green: 0.92, blue: 0.95), Color(red: 0.87, green: 0.85, blue: 0.90)]
        case .sleepy:
            return [Color(red: 0.90, green: 0.91, blue: 0.98), Color(red: 0.82, green: 0.84, blue: 0.95)]
        case .glitch:
            return [Color(red: 0.98, green: 0.89, blue: 0.93), Color(red: 0.95, green: 0.83, blue: 0.90)]
        }
    }
}
