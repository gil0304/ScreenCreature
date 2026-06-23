//
//  NoizooSpriteScene.swift
//  ScreenCreature (App)
//
//  The living Noizoo. A single sprite (the completed per-mood PNG) is animated
//  differently for each mood, backed by an additive "aura" glow and a pool of
//  small particle nodes used for the focused / glitch effects.
//

import SpriteKit

final class NoizooSpriteScene: SKScene {

    // MARK: - Nodes

    private var creatureNode: SKSpriteNode?
    private var auraNode: SKShapeNode?
    private let particleContainer = SKNode()
    private var particleNodes: [SKShapeNode] = []

    // MARK: - Tuning

    private let creatureSize = CGSize(width: 240, height: 240)
    private let auraRadius: CGFloat = 130
    private let particleCount = 14

    // MARK: - State

    private(set) var currentState: CreatureState = .defaultValue
    /// The mood currently being animated. Lets us skip re-running an animation
    /// when only non-mood fields (e.g. a slider value) change.
    private var animatedMood: CreatureMood?

    // MARK: - Lifecycle

    override func didMove(to view: SKView) {
        backgroundColor = .clear
        scaleMode = .resizeFill
        setupNodesIfNeeded()
        apply(state: currentState, force: true)
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        guard creatureNode != nil else { return }
        // Re-center everything for the new size and replay the current mood.
        apply(state: currentState, force: true)
    }

    // MARK: - Public API

    func apply(state: CreatureState) {
        apply(state: state, force: false)
    }

    private func apply(state: CreatureState, force: Bool) {
        currentState = state
        setupNodesIfNeeded()

        guard let creatureNode else { return }

        // Only the mood drives the visuals, so skip the (potentially janky)
        // animation restart when the mood has not changed.
        guard force || animatedMood != state.mood else { return }
        animatedMood = state.mood

        creatureNode.texture = SKTexture(imageNamed: CreatureAssetName.imageName(for: state.mood))
        // Setting a texture resets the node to the texture's pixel size, so pin
        // it back to our intended on-screen size every time.
        creatureNode.size = creatureSize

        resetNodes(for: state.mood)
        runMoodAnimation(for: state.mood)
    }

    // MARK: - Setup

    private var sceneCenter: CGPoint {
        CGPoint(x: size.width / 2, y: size.height / 2)
    }

    private func setupNodesIfNeeded() {
        guard creatureNode == nil else { return }

        let aura = SKShapeNode(circleOfRadius: auraRadius)
        aura.fillColor = .white
        aura.strokeColor = .clear
        aura.glowWidth = 24
        aura.blendMode = .add
        aura.alpha = 0
        aura.zPosition = -1
        aura.position = sceneCenter
        addChild(aura)
        auraNode = aura

        let node = SKSpriteNode(imageNamed: CreatureAssetName.imageName(for: currentState.mood))
        node.size = creatureSize
        node.position = sceneCenter
        node.zPosition = 1
        addChild(node)
        creatureNode = node

        particleContainer.position = sceneCenter
        particleContainer.zPosition = 2
        addChild(particleContainer)

        for _ in 0..<particleCount {
            let dot = SKShapeNode(rectOf: CGSize(width: 6, height: 6), cornerRadius: 1)
            dot.strokeColor = .clear
            dot.blendMode = .add
            dot.alpha = 0
            particleContainer.addChild(dot)
            particleNodes.append(dot)
        }
    }

    /// Base (resting) position for the creature for a given mood. Tired Noizoo
    /// sits a little lower; everything else rests at center.
    private func basePosition(for mood: CreatureMood) -> CGPoint {
        let center = sceneCenter
        switch mood {
        case .tired:
            return CGPoint(x: center.x, y: center.y - 22)
        default:
            return center
        }
    }

    /// Clears every transient animation/transform back to a neutral resting
    /// pose before the mood-specific animation layers its own actions on top.
    private func resetNodes(for mood: CreatureMood) {
        guard let creatureNode else { return }

        let base = basePosition(for: mood)

        creatureNode.removeAllActions()
        creatureNode.position = base
        creatureNode.setScale(1.0)
        creatureNode.zRotation = 0
        creatureNode.alpha = 1.0

        auraNode?.removeAllActions()
        auraNode?.position = base

        particleContainer.removeAllActions()
        particleContainer.position = base
        particleContainer.zRotation = 0
        for dot in particleNodes {
            dot.removeAllActions()
            dot.alpha = 0
            dot.position = .zero
        }
    }

    // MARK: - Animation dispatch

    private func runMoodAnimation(for mood: CreatureMood) {
        guard let creatureNode else { return }
        switch mood {
        case .normal:  animateNormal(creatureNode)
        case .happy:   animateHappy(creatureNode)
        case .focused: animateFocused(creatureNode)
        case .tired:   animateTired(creatureNode)
        case .sleepy:  animateSleepy(creatureNode)
        case .glitch:  animateGlitch(creatureNode)
        }
    }

    // MARK: - Per-mood animations

    private func animateNormal(_ node: SKSpriteNode) {
        hideAura()
        hideParticles()

        node.run(breathe(min: 1.0, max: 1.04, duration: 1.7), withKey: "scale")
        node.run(verticalBob(amplitude: 6, duration: 1.9), withKey: "move")
    }

    private func animateHappy(_ node: SKSpriteNode) {
        showAura(color: SKColor(red: 1.0, green: 0.83, blue: 0.42, alpha: 1.0),
                 baseAlpha: 0.38, pulse: true)
        hideParticles()

        node.run(breathe(min: 1.0, max: 1.08, duration: 0.55), withKey: "scale")

        // A light, springy hop (ease-out up, ease-in down).
        let up = SKAction.moveBy(x: 0, y: 18, duration: 0.42)
        up.timingMode = .easeOut
        let down = SKAction.moveBy(x: 0, y: -18, duration: 0.42)
        down.timingMode = .easeIn
        let settle = SKAction.wait(forDuration: 0.12)
        node.run(.repeatForever(.sequence([up, down, settle])), withKey: "move")
    }

    private func animateFocused(_ node: SKSpriteNode) {
        showAura(color: SKColor(red: 0.42, green: 0.78, blue: 1.0, alpha: 1.0),
                 baseAlpha: 0.18, pulse: false)

        node.run(verticalBob(amplitude: 3, duration: 2.4), withKey: "move")

        // A small, orderly ring of particles slowly orbiting — calm and tidy.
        let ringCount = 6
        let radius: CGFloat = 96
        for (index, dot) in particleNodes.enumerated() {
            guard index < ringCount else { continue }
            let angle = (CGFloat(index) / CGFloat(ringCount)) * 2 * .pi
            dot.fillColor = SKColor(red: 0.6, green: 0.9, blue: 1.0, alpha: 1.0)
            dot.position = CGPoint(x: cos(angle) * radius, y: sin(angle) * radius)
            dot.run(.fadeAlpha(to: 0.5, duration: 0.8))
        }
        let spin = SKAction.rotate(byAngle: 2 * .pi, duration: 14)
        particleContainer.run(.repeatForever(spin), withKey: "spin")
    }

    private func animateTired(_ node: SKSpriteNode) {
        hideAura()
        hideParticles()

        node.alpha = 0.9
        node.setScale(0.96)
        // Heavy, slow, shallow bob.
        node.run(verticalBob(amplitude: 3, duration: 2.6), withKey: "move")
    }

    private func animateSleepy(_ node: SKSpriteNode) {
        hideAura()
        hideParticles()

        // Slow alpha breathing.
        let fadeDown = SKAction.fadeAlpha(to: 0.75, duration: 1.8)
        fadeDown.timingMode = .easeInEaseOut
        let fadeUp = SKAction.fadeAlpha(to: 0.9, duration: 1.8)
        fadeUp.timingMode = .easeInEaseOut
        node.run(.repeatForever(.sequence([fadeDown, fadeUp])), withKey: "alpha")

        // Gentle side-to-side sway.
        let swayRight = SKAction.moveBy(x: 10, y: 0, duration: 1.9)
        swayRight.timingMode = .easeInEaseOut
        let swayLeft = SKAction.moveBy(x: -10, y: 0, duration: 1.9)
        swayLeft.timingMode = .easeInEaseOut
        node.run(.repeatForever(.sequence([swayRight, swayLeft])), withKey: "move")

        // Tilt ±2°, drifting like a nodding head.
        let tilt = 2 * CGFloat.pi / 180
        let rotateRight = SKAction.rotate(toAngle: tilt, duration: 2.1)
        rotateRight.timingMode = .easeInEaseOut
        let rotateLeft = SKAction.rotate(toAngle: -tilt, duration: 2.1)
        rotateLeft.timingMode = .easeInEaseOut
        node.run(.repeatForever(.sequence([rotateRight, rotateLeft])), withKey: "rotate")
    }

    private func animateGlitch(_ node: SKSpriteNode) {
        hideAura()

        let base = basePosition(for: .glitch)

        // Quick bounded jitter — kept small so it reads as noise, not nausea.
        let jitter = SKAction.run { [weak node] in
            node?.position = CGPoint(
                x: base.x + CGFloat.random(in: -5...5),
                y: base.y + CGFloat.random(in: -5...5)
            )
        }
        node.run(.repeatForever(.sequence([jitter, .wait(forDuration: 0.05)])), withKey: "move")

        // Subtle alpha flicker.
        let flickerDown = SKAction.fadeAlpha(to: 0.8, duration: 0.06)
        let flickerUp = SKAction.fadeAlpha(to: 1.0, duration: 0.06)
        node.run(.repeatForever(.sequence([
            flickerDown, flickerUp, .wait(forDuration: 0.12)
        ])), withKey: "alpha")

        // Occasional one-frame scale pop.
        let pop = SKAction.sequence([
            .wait(forDuration: 0.9, withRange: 0.6),
            .scale(to: 1.06, duration: 0.04),
            .scale(to: 1.0, duration: 0.06)
        ])
        node.run(.repeatForever(pop), withKey: "scale")

        scatterGlitchParticles()
    }

    // MARK: - Aura helpers

    private func showAura(color: SKColor, baseAlpha: CGFloat, pulse: Bool) {
        guard let auraNode else { return }
        auraNode.removeAllActions()
        auraNode.fillColor = color

        if pulse {
            let grow = SKAction.group([
                .fadeAlpha(to: baseAlpha, duration: 1.0),
                .scale(to: 1.15, duration: 1.0)
            ])
            grow.timingMode = .easeInEaseOut
            let shrink = SKAction.group([
                .fadeAlpha(to: baseAlpha * 0.5, duration: 1.0),
                .scale(to: 1.0, duration: 1.0)
            ])
            shrink.timingMode = .easeInEaseOut
            auraNode.run(.repeatForever(.sequence([grow, shrink])), withKey: "pulse")
        } else {
            auraNode.setScale(1.0)
            auraNode.run(.fadeAlpha(to: baseAlpha, duration: 0.4))
        }
    }

    private func hideAura() {
        guard let auraNode else { return }
        auraNode.removeAllActions()
        auraNode.run(.fadeAlpha(to: 0, duration: 0.25))
    }

    // MARK: - Particle helpers

    private func hideParticles() {
        particleContainer.removeAction(forKey: "spin")
        particleContainer.zRotation = 0
        for dot in particleNodes {
            dot.removeAllActions()
            dot.run(.fadeAlpha(to: 0, duration: 0.2))
        }
    }

    private func scatterGlitchParticles() {
        let palette: [SKColor] = [
            SKColor(red: 1.0, green: 0.3, blue: 0.55, alpha: 1.0),
            SKColor(red: 0.35, green: 0.95, blue: 1.0, alpha: 1.0),
            SKColor(red: 0.8, green: 0.9, blue: 0.4, alpha: 1.0)
        ]

        for dot in particleNodes {
            dot.removeAllActions()
            dot.fillColor = palette.randomElement() ?? .white

            let blink = SKAction.run { [weak dot] in
                dot?.position = CGPoint(
                    x: CGFloat.random(in: -120...120),
                    y: CGFloat.random(in: -120...120)
                )
                dot?.alpha = CGFloat.random(in: 0.35...0.9)
            }
            let hold = SKAction.wait(forDuration: 0.08, withRange: 0.06)
            let off = SKAction.fadeAlpha(to: 0, duration: 0.06)
            let pause = SKAction.wait(forDuration: 0.18, withRange: 0.22)
            dot.run(.repeatForever(.sequence([blink, hold, off, pause])))
        }
    }

    // MARK: - Reusable building blocks

    /// A scale "breathing" loop between `min` and `max`.
    private func breathe(min: CGFloat, max: CGFloat, duration: TimeInterval) -> SKAction {
        let up = SKAction.scale(to: max, duration: duration)
        up.timingMode = .easeInEaseOut
        let down = SKAction.scale(to: min, duration: duration)
        down.timingMode = .easeInEaseOut
        return .repeatForever(.sequence([up, down]))
    }

    /// A vertical floating loop that returns to its starting point each cycle.
    private func verticalBob(amplitude: CGFloat, duration: TimeInterval) -> SKAction {
        let up = SKAction.moveBy(x: 0, y: amplitude, duration: duration)
        up.timingMode = .easeInEaseOut
        let down = SKAction.moveBy(x: 0, y: -amplitude, duration: duration)
        down.timingMode = .easeInEaseOut
        return .repeatForever(.sequence([up, down]))
    }
}
