//
//  CreatureDebugControlView.swift
//  ScreenCreature (App)
//
//  Stand-in for the future Screen Time integration: lets you drive the raw
//  signals by hand and either resolve a mood from them or force a mood
//  directly. Kept in its own view so it can be hidden for release builds.
//

import SwiftUI
import Combine

struct CreatureDebugControlView: View {
    @Binding var state: CreatureState

    // Slider values are edited locally and only committed on "反映" so dragging
    // a slider doesn't continuously churn the shared state or the animation.
    @State private var screenLoad: Double
    @State private var notificationLoad: Double
    @State private var nightLevel: Double
    @State private var focusLevel: Double
    @State private var autoCycle = false

    /// Fires the 5-second auto-cycle when `autoCycle` is on.
    private let cycleTimer = Timer.publish(every: 5, on: .main, in: .common).autoconnect()

    init(state: Binding<CreatureState>) {
        _state = state
        _screenLoad = State(initialValue: Double(state.wrappedValue.screenLoad))
        _notificationLoad = State(initialValue: Double(state.wrappedValue.notificationLoad))
        _nightLevel = State(initialValue: Double(state.wrappedValue.nightLevel))
        _focusLevel = State(initialValue: Double(state.wrappedValue.focusLevel))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Label("デバッグ操作", systemImage: "slider.horizontal.3")
                .font(.headline)
                .foregroundStyle(CreaturePalette.textPrimary)

            VStack(spacing: 12) {
                slider("screenLoad", value: $screenLoad)
                slider("notificationLoad", value: $notificationLoad)
                slider("nightLevel", value: $nightLevel)
                slider("focusLevel", value: $focusLevel)
            }

            Button(action: applyResolvedState) {
                Text("状態を反映")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(CreaturePalette.accent)
            .controlSize(.large)

            Toggle(isOn: $autoCycle) {
                Text("5秒ごとに自動で表情を切り替え")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(CreaturePalette.textSecondary)
            }
            .tint(CreaturePalette.accent)

            Text("手動で切り替え")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(CreaturePalette.textSecondary)

            moodButtons
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .creatureCard()
        .onReceive(cycleTimer) { _ in
            if autoCycle { advanceMood() }
        }
    }

    // MARK: - Subviews

    private func slider(_ label: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(CreaturePalette.textSecondary)
                Spacer()
                Text("\(Int(value.wrappedValue))")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(CreaturePalette.textPrimary)
            }
            Slider(value: value, in: 0...100, step: 1)
                .tint(CreaturePalette.accent)
        }
    }

    private var moodButtons: some View {
        // Three flexible columns so all six buttons fit on small screens.
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                  spacing: 10) {
            ForEach(CreatureMood.allCases) { mood in
                let isSelected = state.mood == mood
                Button {
                    forceMood(mood)
                } label: {
                    Text(mood.title)
                        .font(.footnote.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(isSelected ? Color.white : CreaturePalette.textPrimary)
                }
                .buttonStyle(.borderedProminent)
                .tint(isSelected ? CreaturePalette.accent : Color(white: 0.92))
                .controlSize(.regular)
            }
        }
    }

    // MARK: - Actions

    /// Resolve a fresh state from the slider signals and persist it.
    private func applyResolvedState() {
        let resolved = CreatureStateResolver.resolve(
            from: UsageSignals(
                screenLoad: Int(screenLoad),
                notificationLoad: Int(notificationLoad),
                nightLevel: Int(nightLevel),
                focusLevel: Int(focusLevel)
            )
        )
        commit(resolved)
    }

    /// Override just the mood, keeping the current signal values. Useful for
    /// eyeballing a specific animation regardless of the resolver.
    private func forceMood(_ mood: CreatureMood, reloadWidget: Bool = true) {
        var next = state
        next.mood = mood
        next.lastUpdated = Date()
        commit(next, reloadWidget: reloadWidget)
    }

    /// Debug: step to the next mood (used by the 5-second auto-cycle).
    private func advanceMood() {
        let count = CreatureMood.allCases.count
        let next = CreatureMood(rawValue: (state.mood.rawValue + 1) % count) ?? .normal
        // Auto-cycle drives the in-app creature only — no widget reload, so it
        // doesn't burn the budget the manual buttons rely on.
        forceMood(next, reloadWidget: false)
    }

    private func commit(_ newState: CreatureState, reloadWidget: Bool = true) {
        state = newState
        // Keep the sliders in sync in case resolve() clamped/derived values.
        screenLoad = Double(newState.screenLoad)
        notificationLoad = Double(newState.notificationLoad)
        nightLevel = Double(newState.nightLevel)
        focusLevel = Double(newState.focusLevel)
        CreatureStore.shared.save(newState, reloadWidget: reloadWidget)
    }
}
