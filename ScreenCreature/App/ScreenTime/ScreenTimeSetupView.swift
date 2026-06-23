//
//  ScreenTimeSetupView.swift
//  ScreenCreature (App)
//
//  One-time guided sorting: the user assigns their apps to a few buckets (SNS /
//  動画・ゲーム / 勉強・仕事). That lets the background monitor know which
//  category is being overused — so category-aware mood reaches the widget too.
//

import SwiftUI
import FamilyControls

struct ScreenTimeSetupView: View {
    @Bindable var monitor: ScreenTimeMonitorController

    @State private var editing: UsageBucket?
    @State private var draft = FamilyActivitySelection()
    @State private var showPicker = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("アプリを仕分け")
                .font(.headline)
                .foregroundStyle(CreaturePalette.textPrimary)
            Text("どのアプリが各カテゴリかを選んでね（初回だけ）。選ばなかったアプリは時間ベースで判定します。")
                .font(.caption)
                .foregroundStyle(CreaturePalette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            ForEach(UsageBucket.allCases) { bucket in
                Button {
                    editing = bucket
                    draft = monitor.selection(for: bucket)
                    showPicker = true
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(bucket.label)
                                .fontWeight(.semibold)
                                .foregroundStyle(CreaturePalette.textPrimary)
                            Text(bucket.hint)
                                .font(.caption2)
                                .foregroundStyle(CreaturePalette.textSecondary)
                        }
                        Spacer()
                        Text(monitor.isAssigned(bucket) ? "\(monitor.count(for: bucket))個" : "未設定")
                            .font(.caption)
                            .foregroundStyle(monitor.isAssigned(bucket) ? CreaturePalette.accent : CreaturePalette.textSecondary)
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.bordered)
                .tint(CreaturePalette.accent)
                .controlSize(.large)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .creatureCard()
        .familyActivityPicker(isPresented: $showPicker, selection: $draft)
        .onChange(of: showPicker) { _, isShown in
            // Picker dismissed → commit the draft to its bucket and (re)start.
            guard !isShown, let bucket = editing else { return }
            monitor.setSelection(draft, for: bucket)
            monitor.startMonitoring()
            editing = nil
        }
    }
}
