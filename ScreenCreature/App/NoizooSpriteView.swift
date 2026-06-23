//
//  NoizooSpriteView.swift
//  ScreenCreature (App)
//
//  Bridges the SpriteKit scene into SwiftUI. The scene is created once and kept
//  alive for the lifetime of the view; mood changes are pushed in via onChange.
//

import SwiftUI
import SpriteKit

struct NoizooSpriteView: View {
    let state: CreatureState

    @State private var scene: NoizooSpriteScene = {
        let scene = NoizooSpriteScene(size: CGSize(width: 320, height: 320))
        scene.scaleMode = .resizeFill
        scene.backgroundColor = .clear
        return scene
    }()

    var body: some View {
        SpriteView(scene: scene, options: [.allowsTransparency])
            .background(Color.clear)
            .onAppear {
                scene.apply(state: state)
            }
            .onChange(of: state) { _, newValue in
                scene.apply(state: newValue)
            }
    }
}
