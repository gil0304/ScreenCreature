//
//  UsageSignalProvider.swift
//  ScreenCreature (App)
//
//  The seam between "where usage numbers come from" and "how a mood is decided".
//  CreatureStateResolver only ever sees a UsageSignals value, so a real Screen
//  Time pipeline can replace the mock without touching the resolver or any UI.
//

import Foundation

/// The four raw signals (each 0...100) that drive Noizoo's mood.
struct UsageSignals: Equatable {
    var screenLoad: Int
    var notificationLoad: Int
    var nightLevel: Int
    var focusLevel: Int

    static let neutral = UsageSignals(
        screenLoad: 30,
        notificationLoad: 20,
        nightLevel: 0,
        focusLevel: 40
    )

    init(screenLoad: Int, notificationLoad: Int, nightLevel: Int, focusLevel: Int) {
        self.screenLoad = screenLoad
        self.notificationLoad = notificationLoad
        self.nightLevel = nightLevel
        self.focusLevel = focusLevel
    }

    /// Pull the signal values back out of an existing state (e.g. to seed the
    /// debug sliders from what was last persisted).
    init(state: CreatureState) {
        screenLoad = state.screenLoad
        notificationLoad = state.notificationLoad
        nightLevel = state.nightLevel
        focusLevel = state.focusLevel
    }
}

protocol UsageSignalProvider {
    func currentSignals() async -> UsageSignals
}

/// Stand-in provider until real Screen Time data is wired in. The debug
/// controls are effectively a hand-driven version of this.
struct MockUsageSignalProvider: UsageSignalProvider {
    var signals: UsageSignals = .neutral
    func currentSignals() async -> UsageSignals { signals }
}

extension CreatureStateResolver {
    /// Convenience overload so callers can hand the resolver a whole signal
    /// bundle. This is the single entry point a Screen Time integration targets.
    static func resolve(from signals: UsageSignals) -> CreatureState {
        resolve(
            screenLoad: signals.screenLoad,
            notificationLoad: signals.notificationLoad,
            nightLevel: signals.nightLevel,
            focusLevel: signals.focusLevel
        )
    }
}
