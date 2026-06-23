//
//  ContentView.swift
//  ScreenCreature (App)
//
//  Owns the live CreatureState for the session. Reloads it from the App Group
//  on launch, when returning to the foreground, and on a light timer — so the
//  state written by the NoizooReport extension (Screen Time) shows up here.
//

import SwiftUI
import Combine

struct ContentView: View {
    @State private var state: CreatureState = CreatureStore.shared.load()
    @Environment(\.scenePhase) private var scenePhase

    // Cheap poll so the creature reflects whatever the report extension last
    // wrote while the app is open. CreatureState is Equatable, so unchanged
    // reloads don't disturb the animation.
    private let refreshTimer = Timer.publish(every: 2, on: .main, in: .common).autoconnect()

    var body: some View {
        CreatureHomeView(state: $state)
            .onAppear { reload() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { reload() }
            }
            .onReceive(refreshTimer) { _ in reload() }
    }

    private func reload() {
        let latest = CreatureStore.shared.load()
        if latest != state {
            state = latest
        }
    }
}

#Preview {
    ContentView()
}
