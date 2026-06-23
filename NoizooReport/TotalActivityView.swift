//
//  TotalActivityView.swift
//  NoizooReport
//
//  The creature, rendered inside the report (where the Screen Time data lives).
//  This is the app's main creature while Screen Time is authorized, so the
//  time+category judgment is always reflected. Animation is SwiftUI (a report
//  extension can't run the app's SpriteKit scene), varied per mood.
//

import SwiftUI

struct TotalActivityView: View {
    let configuration: NoizooReportConfig

    @State private var animate = false

    // Inlined palette (the report target doesn't share CreaturePalette).
    private let stageTop = Color(red: 0.15, green: 0.17, blue: 0.27)
    private let stageBottom = Color(red: 0.07, green: 0.08, blue: 0.14)
    private let textPrimary = Color(red: 0.11, green: 0.12, blue: 0.20)
    private let textSecondary = Color(red: 0.39, green: 0.42, blue: 0.52)

    var body: some View {
        VStack(spacing: 16) {
            stage
            commentCard
            usageLine
        }
    }

    private var stage: some View {
        Image(CreatureAssetName.imageName(for: configuration.mood))
            .resizable()
            .scaledToFit()
            .frame(height: 200)
            .scaleEffect(animate ? scaleHigh : 1.0)
            .offset(y: animate ? -floatAmount : floatAmount)
            .rotationEffect(.degrees(animate ? tilt : -tilt))
            .opacity(restingOpacity)
            .frame(maxWidth: .infinity)
            .frame(height: 260)
            .background(
                LinearGradient(colors: [stageTop, stageBottom], startPoint: .top, endPoint: .bottom),
                in: RoundedRectangle(cornerRadius: 32)
            )
            .onAppear {
                withAnimation(.easeInOut(duration: animDuration).repeatForever(autoreverses: true)) {
                    animate = true
                }
            }
    }

    private var commentCard: some View {
        Text(configuration.comment)
            .font(.title3.weight(.semibold))
            .foregroundStyle(textPrimary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.white, in: RoundedRectangle(cornerRadius: 24))
    }

    private var usageLine: some View {
        HStack(spacing: 8) {
            Image(systemName: "hourglass").foregroundStyle(textSecondary)
            Text(usageText)
                .font(.caption)
                .foregroundStyle(textSecondary)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 4)
    }

    private var usageText: String {
        var s = "今日 約\(configuration.totalMinutes)分"
        if !configuration.dominantCategoryName.isEmpty {
            s += "・最多 \(configuration.dominantCategoryName)"
        }
        return s
    }

    // MARK: - Per-mood animation parameters

    private var animDuration: Double {
        switch configuration.mood {
        case .glitch: return 0.14
        case .happy:  return 0.5
        case .sleepy: return 2.4
        case .tired:  return 2.4
        case .focused: return 2.0
        case .normal: return 1.8
        }
    }

    private var floatAmount: CGFloat {
        switch configuration.mood {
        case .happy:  return 14
        case .glitch: return 4
        case .tired:  return 3
        case .sleepy: return 5
        default:      return 7
        }
    }

    private var scaleHigh: CGFloat {
        switch configuration.mood {
        case .happy:  return 1.07
        case .tired:  return 0.98
        default:      return 1.03
        }
    }

    private var tilt: Double {
        switch configuration.mood {
        case .sleepy: return 3
        case .glitch: return 2
        default:      return 0
        }
    }

    private var restingOpacity: Double {
        switch configuration.mood {
        case .sleepy: return 0.85
        case .tired:  return 0.92
        default:      return 1.0
        }
    }
}

#Preview {
    TotalActivityView(configuration: .init(totalMinutes: 215,
                                           dominantCategoryName: "ソーシャルネットワーキング",
                                           mood: .glitch,
                                           comment: "SNSの使いすぎでノイズーが暴走中…ひと休みしよ。"))
}
