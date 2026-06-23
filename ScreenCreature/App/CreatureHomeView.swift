//
//  CreatureHomeView.swift
//  ScreenCreature (App)
//
//  Clean main screen: title + the live SpriteKit Noizoo + one line. Everything
//  reads CreatureStore (written by NoizooMonitor with category awareness), so
//  the app and the widget always agree. Screen Time is requested once, then the
//  user sorts their apps into buckets once; after that it's automatic.
//

import SwiftUI

struct CreatureHomeView: View {
    @Binding var state: CreatureState

    @State private var screenTime = ScreenTimeAuthorizationManager()
    @State private var monitor = ScreenTimeMonitorController()

    var body: some View {
        ZStack {
            CreaturePalette.backgroundGradient
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 22) {
                    header
                    creatureStage
                    oneLiner
                    screenTimeSection
                    debugSection
                }
                .padding(20)
            }
        }
        .preferredColorScheme(.light)
        .task {
            await screenTime.requestOnce()
            startMonitoringIfNeeded()
        }
        .onChange(of: screenTime.status) { _, _ in startMonitoringIfNeeded() }
    }

    private func startMonitoringIfNeeded() {
        guard screenTime.status.isApproved, monitor.hasAnySelection, !monitor.isMonitoring else { return }
        monitor.startMonitoring()
    }

    // MARK: - Sections

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Screen Creature")
                .font(.largeTitle.bold())
                .foregroundStyle(CreaturePalette.textPrimary)
            Text("Noizoo / ノイズー")
                .font(.subheadline)
                .foregroundStyle(CreaturePalette.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var creatureStage: some View {
        NoizooSpriteView(state: state)
            .frame(height: 300)
            .frame(maxWidth: .infinity)
            .background(CreaturePalette.stageGradient, in: RoundedRectangle(cornerRadius: 32))
            .overlay(
                RoundedRectangle(cornerRadius: 32)
                    .strokeBorder(Color.white.opacity(0.07), lineWidth: 1)
            )
            .shadow(color: CreaturePalette.cardShadow, radius: 14, y: 6)
    }

    private var oneLiner: some View {
        Text(CreatureCommentProvider.comment(for: state))
            .font(.title3.weight(.semibold))
            .foregroundStyle(CreaturePalette.textPrimary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .creatureCard()
    }

    @ViewBuilder
    private var screenTimeSection: some View {
        if !screenTime.status.isApproved {
            permissionCard
        } else if !monitor.hasAnySelection {
            ScreenTimeSetupView(monitor: monitor)
        } else {
            HStack(spacing: 8) {
                Image(systemName: "dot.radiowaves.left.and.right")
                    .foregroundStyle(.green)
                Text("計測中（使い方からノイズーが変化）")
                    .font(.caption)
                    .foregroundStyle(CreaturePalette.textSecondary)
                Spacer()
            }
            .padding(.horizontal, 6)
        }
    }

    private var permissionCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("スマホの使い方からノイズーが変化します")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(CreaturePalette.textPrimary)
            Text("Screen Timeへのアクセスを許可してね（実機のみ・初回だけ）。")
                .font(.caption)
                .foregroundStyle(CreaturePalette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                Task { await screenTime.requestAuthorization() }
            } label: {
                Text("アクセスを許可")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(CreaturePalette.accent)
            .controlSize(.large)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .creatureCard()
    }

    private var debugSection: some View {
        DisclosureGroup("設定・デバッグ") {
            VStack(spacing: 14) {
                if screenTime.status.isApproved {
                    ScreenTimeSetupView(monitor: monitor)   // re-edit buckets later
                }
                CreatureDebugControlView(state: $state)
            }
            .padding(.top, 10)
        }
        .font(.footnote.weight(.medium))
        .tint(CreaturePalette.textSecondary)
        .padding(.horizontal, 6)
    }
}
