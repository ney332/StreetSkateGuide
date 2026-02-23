//
//  GameStateModel.swift
//  spriteGame
//
//  Created by Lorran on 19/02/26.
//
import SwiftUI
import SpriteKit

class SkateScene: SKScene, @MainActor SKPhysicsContactDelegate {

    // Weak ref to state model
    weak var gameState: GameStateModel?

    // ── Node references ────────────────────────────────────────
    var skaterNode:      SKNode!
    var bodySprite:      SKSpriteNode!
    var groundNode:      SKNode!

    // Parallax layers
    var bgLayer:    SKNode!   // City far
    var midLayer:   SKNode!   // Buildings mid
    var nearLayer:  SKNode!   // Trees / lamps
    var floorLayer: SKNode!   // Asphalt + lines (full speed)

    // ── Game state ────────────────────────────────────────────
    var isOnGround       = true
    var isJumping        = false
    var isInvincible     = false
    var gameRunning      = false
    var obstacleTimer:   TimeInterval = 0
    var obstacleInterval:TimeInterval = 2.2
    var secondTimer:     TimeInterval = 0
    var lastUpdateTime:  TimeInterval = 0
    var distance:        Float        = 0
    var frameIndex       = 0
    var animTimer:       TimeInterval = 0
    var jumpAnimIndex    = 0
    var jumpAnimTimer:   TimeInterval = 0
    var speedMultiplier: CGFloat      = 1.0
    var comboLostTimer:  TimeInterval = 0

    // ── Physics categories ────────────────────────────────────
    let skaterCategory:   UInt32 = 0x1 << 0
    let groundCategory:   UInt32 = 0x1 << 1
    let obstacleCategory: UInt32 = 0x1 << 2

    // ── Run animation frames (pixel art drawn programmatically) ─
    // Each frame is a 10×14 pixel map
    let runFrames = [
          "run1",
          "run2",
          "run3",
          "run3"
      ]

    let jumpFrames: [[String]] = [
        // Crouch (pre-jump)
        [
            ".OOOO.....",
            ".OOOOO....",
            ".OOOOO....",
            "..OOO.....",
            "OOOOOOO...",
            "..OOOOO...",
            ".OO.OO....",
            ".O...O....",
            ".........",
            ".........",
            ".........",
            ".........",
            ".........",
            "........."
        ],
        // Rise 1
        [
            ".OOOO.....",
            ".OOOOO....",
            ".OOOOO....",
            "..OOO.....",
            "OOOOOOO...",
            "..OOO.....",
            "..OO.O....",
            "..O..O....",
            ".OO.......",
            ".........",
            ".........",
            ".........",
            ".........",
            "........."
        ],
        // Peak
        [
            ".OOOO.....",
            ".OOOOO....",
            ".OOOOO....",
            "..OOO.....",
            "OOOOOOO...",
            "..OOO.....",
            ".OO.OOO...",
            ".O.....O..",
            ".........",
            ".........",
            ".........",
            ".........",
            ".........",
            "........."
        ],
        // Fall
        [
            ".OOOO.....",
            ".OOOOO....",
            ".OOOOO....",
            "..OOO.....",
            "OOOOOOO...",
            "..OOO.....",
            "..OO.O....",
            "..O..O....",
            "....OO....",
            ".........",
            ".........",
            ".........",
            ".........",
            "........."
        ]
    ]

    // MARK: Scene lifecycle
    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.06, green: 0.06, blue: 0.14, alpha: 1)
        physicsWorld.gravity        = CGVector(dx: 0, dy: -18)
        physicsWorld.contactDelegate = self

        buildLayers()
        buildGround()
        buildSkater()
        buildHUDExtras()
        startGame()
    }

    // MARK: Build layers (parallax)
    func buildLayers() {
        bgLayer    = SKNode(); bgLayer.zPosition    = 0
        midLayer   = SKNode(); midLayer.zPosition   = 1
        nearLayer  = SKNode(); nearLayer.zPosition  = 2
        floorLayer = SKNode(); floorLayer.zPosition = 3
        addChild(bgLayer)
        addChild(midLayer)
        addChild(nearLayer)
        addChild(floorLayer)

        buildBackground()
        buildMidBuildings()
        buildNearElements()
    }

    // Sky gradient + far city
    func buildBackground() {
        // Sky
        let skyGrad = SKShapeNode(rect: CGRect(x: -size.width, y: 0,
                                               width: size.width * 4, height: size.height))
        skyGrad.fillColor   = UIColor(red: 0.08, green: 0.06, blue: 0.18, alpha: 1)
        skyGrad.strokeColor = .clear
        skyGrad.zPosition   = -1
        bgLayer.addChild(skyGrad)

        // Stars
        for _ in 0..<80 {
            let star = SKShapeNode(circleOfRadius: CGFloat.random(in: 0.5...2))
            star.fillColor   = .white.withAlphaComponent(CGFloat.random(in: 0.2...0.9))
            star.strokeColor = .clear
            star.position    = CGPoint(x: CGFloat.random(in: -100...size.width * 3),
                                       y: CGFloat.random(in: size.height * 0.35...size.height))
            bgLayer.addChild(star)
        }

        // Far buildings (silhouette)
        let buildings: [(CGFloat, CGFloat, CGFloat)] = [
            (50, 120, 55), (150, 100, 45), (240, 140, 60),
            (340, 90,  40), (420, 160, 70), (530, 110, 45),
            (620, 145, 55), (720, 95,  42), (800, 165, 65),
            (900, 105, 48), (980, 150, 58), (1070, 90, 40)
        ]
        let floorY = groundY()
        for (x, h, w) in buildings {
            let bld = SKShapeNode(rect: CGRect(x: x - w / 2, y: floorY,
                                               width: w, height: h))
            bld.fillColor   = UIColor(red: 0.08, green: 0.05, blue: 0.16, alpha: 1)
            bld.strokeColor = UIColor(red: 0, green: 1, blue: 0.8, alpha: 0.12)
            bld.lineWidth   = 1
            bgLayer.addChild(bld)

            // Windows
            let rows = Int(h / 20), cols = Int(w / 15)
            for r in 0..<rows {
                for c in 0..<cols {
                    guard Int.random(in: 0...1) == 1 else { continue }
                    let win = SKShapeNode(rect: CGRect(x: 0, y: 0, width: 4, height: 5))
                    let yellow = Bool.random()
                    win.fillColor = yellow
                        ? UIColor(red: 1, green: 0.9, blue: 0.4, alpha: 0.6)
                        : UIColor(red: 0.4, green: 0.8, blue: 1, alpha: 0.4)
                    win.strokeColor = .clear
                    win.position    = CGPoint(
                        x: x - w / 2 + CGFloat(c) * 12 + 6,
                        y: floorY + CGFloat(r) * 18 + 8
                    )
                    bgLayer.addChild(win)
                }
            }
        }

        // Neon line at horizon
        let horizLine = SKShapeNode()
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -200, y: groundY()))
        path.addLine(to: CGPoint(x: size.width * 3, y: groundY()))
        horizLine.path        = path
        horizLine.strokeColor = UIColor(red: 0, green: 1, blue: 0.8, alpha: 0.25)
        horizLine.lineWidth   = 2
        bgLayer.addChild(horizLine)
    }

    // Mid buildings
    func buildMidBuildings() {
        let floorY = groundY()
        for i in 0..<30 {
            let h    = CGFloat.random(in: 60...110)
            let w    = CGFloat.random(in: 30...55)
            let xPos = CGFloat(i * 80) - 100
            let bld  = SKShapeNode(rect: CGRect(x: 0, y: 0, width: w, height: h))
            bld.fillColor   = UIColor(red: CGFloat.random(in: 0.1...0.25),
                                       green: CGFloat.random(in: 0.05...0.15),
                                       blue: CGFloat.random(in: 0.2...0.4),
                                       alpha: 0.8)
            bld.strokeColor = UIColor(red: 0.4, green: 0.2, blue: 0.8, alpha: 0.3)
            bld.lineWidth   = 1
            bld.position    = CGPoint(x: xPos, y: floorY)
            bld.name        = "mid_building"
            midLayer.addChild(bld)
        }
    }

    // Near elements (trees, lamps)
    func buildNearElements() {
        for i in 0..<50 {
            let xPos = CGFloat(i * 120) - 200
            if i % 3 == 0 {
                let tree = makeTree()
                tree.position = CGPoint(x: xPos, y: groundY() + 2)
                tree.name     = "near_element"
                nearLayer.addChild(tree)
            }
            if i % 4 == 1 {
                let lamp = makeLamp()
                lamp.position = CGPoint(x: xPos + 60, y: groundY() + 2)
                lamp.name     = "near_element"
                nearLayer.addChild(lamp)
            }
        }
    }

    func makeTree() -> SKNode {
        let root = SKNode()
        let trunk = SKShapeNode(rect: CGRect(x: -4, y: 0, width: 8, height: 28))
        trunk.fillColor   = UIColor(red: 0.3, green: 0.18, blue: 0.06, alpha: 1)
        trunk.strokeColor = .clear
        root.addChild(trunk)

        for layer in 0..<3 {
            let r = CGFloat(28 - layer * 7)
            let foliage = SKShapeNode(circleOfRadius: r)
            foliage.fillColor   = UIColor(red: 0.05, green: CGFloat(0.3 + Double(layer) * 0.1),
                                           blue: 0.08, alpha: 1)
            foliage.strokeColor = UIColor(red: 0, green: 0.8, blue: 0.2, alpha: 0.3)
            foliage.lineWidth   = 1
            foliage.position    = CGPoint(x: 0, y: CGFloat(20 + layer * 12))
            root.addChild(foliage)
        }
        return root
    }

    func makeLamp() -> SKNode {
        let root = SKNode()
        let pole = SKShapeNode(rect: CGRect(x: -3, y: 0, width: 6, height: 50))
        pole.fillColor   = UIColor(white: 0.3, alpha: 1)
        pole.strokeColor = .clear
        root.addChild(pole)

        let bulb = SKShapeNode(circleOfRadius: 6)
        bulb.fillColor   = UIColor(red: 1, green: 0.9, blue: 0.3, alpha: 0.9)
        bulb.strokeColor = .clear
        bulb.position    = CGPoint(x: 0, y: 52)

        // Glow
        let glow = SKShapeNode(circleOfRadius: 14)
        glow.fillColor   = UIColor(red: 1, green: 0.9, blue: 0.3, alpha: 0.12)
        glow.strokeColor = .clear
        glow.position    = CGPoint(x: 0, y: 52)
        root.addChild(glow)
        root.addChild(bulb)

        return root
    }

    // MARK: Ground
    func buildGround() {
        let gY    = groundY()
        let thick: CGFloat = 20

        // Physics ground
        let ground = SKNode()
        let body   = SKPhysicsBody(edgeFrom: CGPoint(x: -2000, y: gY),
                                    to:      CGPoint(x:  5000, y: gY))
        body.categoryBitMask    = groundCategory
        body.collisionBitMask   = skaterCategory
        body.contactTestBitMask = skaterCategory
        body.friction           = 0.5
        ground.physicsBody      = body
        addChild(ground)
        groundNode = ground

        // Visual asphalt strip (scrolling)
        for i in 0..<40 {
            let xPos = CGFloat(i * 120) - 200
            let tile = SKShapeNode(rect: CGRect(x: 0, y: gY - thick, width: 120, height: thick))
            tile.fillColor   = UIColor(red: 0.14, green: 0.14, blue: 0.18, alpha: 1)
            tile.strokeColor = .clear
            tile.position.x  = xPos
            tile.name        = "floor_tile"
            floorLayer.addChild(tile)

            // Center dashed line
            let dash = SKShapeNode(rect: CGRect(x: 10, y: gY - 2, width: 80, height: 3))
            dash.fillColor   = UIColor(red: 1, green: 0.85, blue: 0, alpha: 0.5)
            dash.strokeColor = .clear
            dash.position.x  = xPos
            dash.name        = "floor_tile"
            floorLayer.addChild(dash)

            // Neon edge
            let edge = SKShapeNode(rect: CGRect(x: 0, y: gY, width: 120, height: 2))
            edge.fillColor   = UIColor(red: 0, green: 1, blue: 0.8, alpha: 0.4)
            edge.strokeColor = .clear
            edge.position.x  = xPos
            edge.name        = "floor_tile"
            floorLayer.addChild(edge)
        }
    }

    // MARK: Skater
    func buildSkater() {
        skaterNode = SKNode()
        skaterNode.position  = CGPoint(x: size.width * 0.2, y: groundY() + 50)
        skaterNode.zPosition = 10
        skaterNode.name      = "skater"

        // Sprite built from texture generated from pixel art
        bodySprite = SKSpriteNode(texture: makeRunTexture(frameIndex: 0))
        bodySprite.setScale(0.5)   // Scale up pixel art
        bodySprite.anchorPoint = CGPoint(x: 0.5, y: 0)

        // Shadow
        let shadow = SKShapeNode(ellipseOf: CGSize(width: 40, height: 8))
        shadow.fillColor   = UIColor.black.withAlphaComponent(0.3)
        shadow.strokeColor = .clear
        shadow.position    = CGPoint(x: 2, y: -2)
        shadow.name        = "shadow"
        skaterNode.addChild(shadow)

        // Skateboard
//        let boardNode = buildSkateboardSprite()
//        boardNode.position = CGPoint(x: 0, y: 0)
//        boardNode.name     = "skateboard"
//        skaterNode.addChild(boardNode)

        skaterNode.addChild(bodySprite)

        // Physics body
        let pBody = SKPhysicsBody(rectangleOf: CGSize(width: 28, height: 50),
                                   center:     CGPoint(x: 0, y: 25))
        pBody.categoryBitMask    = skaterCategory
        pBody.collisionBitMask   = groundCategory
        pBody.contactTestBitMask = groundCategory | obstacleCategory
        pBody.allowsRotation     = false
        pBody.restitution        = 0
        pBody.mass               = 1
        pBody.friction           = 0.5
        skaterNode.physicsBody   = pBody

        addChild(skaterNode)
    }
//
//    func buildSkateboardSprite() -> SKNode {
//        let root = SKNode()
//
//        // Deck
//        let deck = SKShapeNode(rect: CGRect(x: -22, y: -4, width: 44, height: 5),
//                                cornerRadius: 2)
//        deck.fillColor   = UIColor(red: 1, green: 0.24, blue: 0.55, alpha: 1)
//        deck.strokeColor = UIColor(red: 1, green: 0.5, blue: 0.7, alpha: 0.5)
//        deck.lineWidth   = 1
//        root.addChild(deck)
//
//        // Wheels
//        for xOff: CGFloat in [-14, 14] {
//            let wheel = SKShapeNode(circleOfRadius: 5)
//            wheel.fillColor   = UIColor(red: 0.15, green: 0.15, blue: 0.25, alpha: 1)
//            wheel.strokeColor = UIColor(red: 0, green: 1, blue: 0.8, alpha: 0.8)
//            wheel.lineWidth   = 1.5
//            wheel.position    = CGPoint(x: xOff, y: -7)
//            wheel.name        = "wheel"
//            root.addChild(wheel)
//        }
//
//        // Trucks
//        for xOff: CGFloat in [-14, 14] {
//            let truck = SKShapeNode(rect: CGRect(x: -7, y: -5, width: 14, height: 2))
//            truck.fillColor   = UIColor(white: 0.7, alpha: 0.9)
//            truck.strokeColor = .clear
//            truck.position    = CGPoint(x: xOff, y: -3)
//            root.addChild(truck)
//        }
//
//        return root
//    }

    func buildHUDExtras() {
        // Speed lines node (decorative)
        for i in 0..<6 {
            let line = SKShapeNode()
            let path = CGMutablePath()
            let yPos = CGFloat.random(in: groundY() + 5...groundY() + 80)
            let len  = CGFloat.random(in: 40...120)
            path.move(to: CGPoint(x: size.width * 0.3 - len, y: yPos))
            path.addLine(to: CGPoint(x: size.width * 0.3, y: yPos))
            line.path        = path
            line.strokeColor = UIColor(red: 0, green: 1, blue: 0.8,
                                        alpha: CGFloat.random(in: 0.05...0.2))
            line.lineWidth   = CGFloat.random(in: 1...2)
            line.zPosition   = 9
            line.name        = "speedline_\(i)"
            addChild(line)
        }
    }

    // MARK: Pixel texture generation
    func makeRunTexture(frameIndex: Int) -> SKTexture {
//        let pixels = runFrames[frameIndex % runFrames.count]
//        return pixelTexture(pixels: pixels,
//                            onColor:  UIColor(red: 0, green: 1, blue: 0.8, alpha: 1),
//                            offColor: UIColor.clear,
//                            pixelSize: 4)
        return SKTexture(imageNamed: runFrames[frameIndex % runFrames.count])
    }

    func makeJumpTexture(frameIndex: Int) -> SKTexture {
//        let pixels = jumpFrames[frameIndex % jumpFrames.count]
//        return pixelTexture(pixels: pixels,
//                            onColor:  UIColor(red: 1, green: 0.8, blue: 0, alpha: 1),
//                            offColor: UIColor.clear,
//                            pixelSize: 4)
        return SKTexture(imageNamed: "skater\(frameIndex % 4)")
        
    }

    func pixelTexture(pixels: [String], onColor: UIColor, offColor: UIColor,
                      pixelSize: CGFloat) -> SKTexture {
        let cols   = pixels[0].count
        let rows   = pixels.count
        let width  = CGFloat(cols) * pixelSize
        let height = CGFloat(rows) * pixelSize
        let size   = CGSize(width: width, height: height)

        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            for (r, row) in pixels.enumerated() {
                for (c, ch) in row.enumerated() {
                    let color = ch == "O" ? onColor : offColor
                    color.setFill()
                    // Flip Y so row 0 is top
                    let rect = CGRect(x: CGFloat(c) * pixelSize,
                                      y: CGFloat(rows - 1 - r) * pixelSize,
                                      width: pixelSize, height: pixelSize)
                    ctx.fill(rect)
                }
            }
        }
        return SKTexture(image: image)
    }

    // MARK: Game start
    func startGame() {
        gameRunning = true
        obstacleTimer = 0
        secondTimer   = 0
        lastUpdateTime = 0
    }

    // MARK: Update loop
    override func update(_ currentTime: TimeInterval) {
        guard gameRunning else { return }

        let dt = lastUpdateTime == 0 ? 0 : currentTime - lastUpdateTime
        lastUpdateTime = currentTime

        // ── Restart check ─────────────────────────────────────
        if gameState?.restartRequested == true {
            gameState?.restartRequested = false
            restartGame()
            return
        }

        // ── Jump input ────────────────────────────────────────
        if gameState?.jumpRequested == true {
            gameState?.jumpRequested = false
            performJump()
        }

        // ── Ground check ──────────────────────────────────────
        let velY = skaterNode.physicsBody?.velocity.dy ?? 0
        isOnGround = abs(velY) < 5 && skaterNode.position.y <= groundY() + 55

        if isOnGround { isJumping = false }

        // ── Frame animation ───────────────────────────────────
        animTimer += dt
        if isJumping {
            jumpAnimTimer += dt
            if jumpAnimTimer > 0.12 {
                jumpAnimTimer = 0
                jumpAnimIndex = (jumpAnimIndex + 1) % jumpFrames.count
                bodySprite.texture = makeJumpTexture(frameIndex: jumpAnimIndex)
            }
        } else {
            if animTimer > 0.10 {
                animTimer  = 0
                frameIndex = (frameIndex + 1) % runFrames.count
                bodySprite.texture = makeRunTexture(frameIndex: frameIndex)
            }
        }

        // ── Wheel spin ────────────────────────────────────────
        skaterNode.childNode(withName: "skateboard")?.children
            .filter { $0.name == "wheel" }
            .forEach { ($0 as? SKShapeNode)?.zRotation -= 0.25 * speedMultiplier }

        // ── Parallax scroll ───────────────────────────────────
        let baseSpeed: CGFloat = 220
        let speed = baseSpeed * speedMultiplier
        bgLayer.position.x    -= speed * 0.08 * CGFloat(dt)
        midLayer.position.x   -= speed * 0.25 * CGFloat(dt)
        nearLayer.position.x  -= speed * 0.55 * CGFloat(dt)
        floorLayer.position.x -= speed * 1.00 * CGFloat(dt)

        // ── Wrap layers ───────────────────────────────────────
        wrapLayer(bgLayer,    tileWidth: 1200, speed: speed * 0.08 * CGFloat(dt))
        wrapLayer(floorLayer, tileWidth: 4800, speed: speed * CGFloat(dt))

        // ── Obstacles ─────────────────────────────────────────
        obstacleTimer += dt
        if obstacleTimer > obstacleInterval / speedMultiplier {
            obstacleTimer = 0
            spawnObstacle()
            obstacleInterval = Double.random(in: 1.6...3.0)
        }

        // Move obstacles
        enumerateChildNodes(withName: "obstacle") { node, _ in
            node.position.x -= speed * CGFloat(dt)
            if node.position.x < -100 {
                node.removeFromParent()
                // Score for passing obstacle
                DispatchQueue.main.async {
                    self.gameState?.score += 10 * max(1, self.gameState?.combo ?? 1)
                    self.gameState?.combo  = min((self.gameState?.combo ?? 0) + 1, 8)
                    self.gameState?.currentTrick = self.randomTrickName()
                    self.gameState?.showTrick    = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        self.gameState?.showTrick = false
                    }
                }
            }
        }

        // ── Invincibility blink ───────────────────────────────
        if isInvincible {
            skaterNode.alpha = sin(currentTime * 20) > 0 ? 1 : 0.3
        } else {
            skaterNode.alpha = 1
        }

        // ── Timer countdown ───────────────────────────────────
        secondTimer += dt
        if secondTimer >= 1 {
            secondTimer -= 1
            DispatchQueue.main.async {
                if let gs = self.gameState, gs.timeLeft > 0 {
                    gs.timeLeft -= 1
                    if gs.timeLeft == 0 { self.endGame() }
                }
            }
        }

        // ── Speed up over time ─────────────────────────────────
        distance += Float(speed * CGFloat(dt))
        speedMultiplier = 1.0 + CGFloat(distance / 8000)
        speedMultiplier = min(speedMultiplier, 2.5)

        // ── Speed lines opacity ───────────────────────────────
        for i in 0..<6 {
            if let line = childNode(withName: "speedline_\(i)") as? SKShapeNode {
                line.alpha = (speedMultiplier - 1) * 0.5
            }
        }
    }

    // MARK: Jump
    func performJump() {
        guard isOnGround else { return }
        isJumping     = true
        isOnGround    = false
        jumpAnimIndex = 0
        jumpAnimTimer = 0

        // Jump force
        let jumpImpulse: CGFloat = 28 * speedMultiplier.clamped(to: 1...1.8)
        skaterNode.physicsBody?.applyImpulse(CGVector(dx: 0, dy: jumpImpulse))

        // Jump sound effect (haptic)
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()

        // Particle burst
        let emitter = makeJumpParticles()
        emitter.position = skaterNode.position
        emitter.zPosition = 11
        addChild(emitter)
        let wait   = SKAction.wait(forDuration: 0.6)
        let remove = SKAction.removeFromParent()
        emitter.run(SKAction.sequence([wait, remove]))
    }

    func makeJumpParticles() -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture       = SKTexture(imageNamed: "")
        emitter.particleBirthRate     = 80
        emitter.numParticlesToEmit    = 20
        emitter.particleLifetime      = 0.4
        emitter.particleLifetimeRange = 0.2
        emitter.particlePositionRange = CGVector(dx: 20, dy: 5)
        emitter.particleSpeed         = 60
        emitter.particleSpeedRange    = 30
        emitter.emissionAngle         = .pi / 2
        emitter.emissionAngleRange    = .pi / 3
        emitter.particleAlpha         = 0.9
        emitter.particleAlphaRange    = 0.3
        emitter.particleAlphaSpeed    = -2.5
        emitter.particleScale         = 0.04
        emitter.particleScaleRange    = 0.02
        emitter.particleScaleSpeed    = -0.05
        emitter.particleColor         = UIColor(red: 0, green: 1, blue: 0.8, alpha: 1)
        emitter.particleColorBlendFactor = 1
        emitter.particleBlendMode     = .add
        return emitter
    }

    // MARK: Obstacle spawning
    func spawnObstacle() {
        let roll = Int.random(in: 0...2)
        let obs: SKNode
        switch roll {
        case 0: obs = makeConeObstacle()
        case 1: obs = makeRailObstacle()
        default: obs = makeRampObstacle()
        }
        obs.position = CGPoint(x: size.width + 100, y: groundY())
        obs.name     = "obstacle"
        obs.zPosition = 5

        // Physics
        let pSize  = CGSize(width: 28, height: 40)
        let pBody  = SKPhysicsBody(rectangleOf: pSize, center: CGPoint(x: 0, y: 20))
        pBody.categoryBitMask    = obstacleCategory
        pBody.collisionBitMask   = 0
        pBody.contactTestBitMask = skaterCategory
        pBody.isDynamic          = false
        obs.physicsBody          = pBody

        addChild(obs)
    }

    func makeConeObstacle() -> SKNode {
        let root = SKNode()
        // Cone body (triangle shape using path)
        let path = CGMutablePath()
        path.move(to:    CGPoint(x:  0, y: 40))
        path.addLine(to: CGPoint(x: -15, y: 0))
        path.addLine(to: CGPoint(x:  15, y: 0))
        path.closeSubpath()
        let cone = SKShapeNode(path: path)
        cone.fillColor   = UIColor(red: 1, green: 0.45, blue: 0, alpha: 1)
        cone.strokeColor = UIColor(red: 1, green: 0.7, blue: 0.1, alpha: 0.8)
        cone.lineWidth   = 1.5
        root.addChild(cone)

        // White stripes
        for i in 1...3 {
            let stripe = SKShapeNode(rect: CGRect(x: -12 + CGFloat(i) * 2,
                                                   y: CGFloat(i) * 9,
                                                   width: 20 - CGFloat(i) * 4, height: 3))
            stripe.fillColor   = UIColor.white.withAlphaComponent(0.8)
            stripe.strokeColor = .clear
            root.addChild(stripe)
        }

        // Base
        let base = SKShapeNode(rect: CGRect(x: -18, y: -4, width: 36, height: 4))
        base.fillColor   = UIColor(white: 0.15, alpha: 1)
        base.strokeColor = .clear
        root.addChild(base)

        // Glow
        let glow = SKShapeNode(path: path)
        glow.fillColor   = .clear
        glow.strokeColor = UIColor(red: 1, green: 0.6, blue: 0, alpha: 0.3)
        glow.lineWidth   = 6
        glow.glowWidth   = 8
        root.addChild(glow)

        return root
    }

    func makeRailObstacle() -> SKNode {
        let root = SKNode()
        // Rail bar
        let bar = SKShapeNode(rect: CGRect(x: -40, y: 28, width: 80, height: 8), cornerRadius: 4)
        bar.fillColor   = UIColor(white: 0.75, alpha: 1)
        bar.strokeColor = UIColor(white: 0.9, alpha: 0.5)
        bar.lineWidth   = 1
        bar.glowWidth   = 3
        root.addChild(bar)

        // Supports
        for xOff: CGFloat in [-28, 28] {
            let support = SKShapeNode(rect: CGRect(x: -3, y: 0, width: 6, height: 30))
            support.fillColor   = UIColor(white: 0.5, alpha: 1)
            support.strokeColor = .clear
            support.position.x  = xOff
            root.addChild(support)
        }

        // Neon glow on bar
        let glow = SKShapeNode(rect: CGRect(x: -40, y: 28, width: 80, height: 8), cornerRadius: 4)
        glow.fillColor   = .clear
        glow.strokeColor = UIColor(red: 0.6, green: 0.4, blue: 1, alpha: 0.5)
        glow.lineWidth   = 2
        glow.glowWidth   = 10
        root.addChild(glow)

        return root
    }

    func makeRampObstacle() -> SKNode {
        let root = SKNode()
        let path = CGMutablePath()
        path.move(to:    CGPoint(x: -25, y: 0))
        path.addLine(to: CGPoint(x:  25, y: 0))
        path.addLine(to: CGPoint(x:  25, y: 35))
        path.closeSubpath()
        let ramp = SKShapeNode(path: path)
        ramp.fillColor   = UIColor(red: 0.25, green: 0.1, blue: 0.45, alpha: 1)
        ramp.strokeColor = UIColor(red: 0.6, green: 0.3, blue: 1, alpha: 0.6)
        ramp.lineWidth   = 1.5
        ramp.glowWidth   = 4
        root.addChild(ramp)

        // Surface arrows
        for i in 0..<3 {
            let arrow = SKShapeNode()
            let ap = CGMutablePath()
            let startX = CGFloat(-15 + i * 12)
            let startY = CGFloat(i * 9 + 5)
            ap.move(to:    CGPoint(x: startX,     y: startY))
            ap.addLine(to: CGPoint(x: startX + 8, y: startY + 10))
            arrow.path        = ap
            arrow.strokeColor = UIColor(red: 1, green: 0.5, blue: 1, alpha: 0.5)
            arrow.lineWidth   = 1
            root.addChild(arrow)
        }

        return root
    }

    // MARK: Collision detection
    func didBegin(_ contact: SKPhysicsContact) {
        let maskA = contact.bodyA.categoryBitMask
        let maskB = contact.bodyB.categoryBitMask

        if (maskA == skaterCategory && maskB == obstacleCategory) ||
           (maskA == obstacleCategory && maskB == skaterCategory) {
            handleObstacleHit()
        }
    }

    func handleObstacleHit() {
        guard !isInvincible else { return }
        isInvincible = true

        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.error)

        // Screen shake
        let shake = SKAction.sequence([
            SKAction.moveBy(x:  8, y: 3, duration: 0.04),
            SKAction.moveBy(x: -8, y:-3, duration: 0.04),
            SKAction.moveBy(x:  5, y: 2, duration: 0.03),
            SKAction.moveBy(x: -5, y:-2, duration: 0.03),
            SKAction.moveBy(x:  0, y: 0, duration: 0)
        ])
        camera?.run(shake)

        DispatchQueue.main.async {
            self.gameState?.lives -= 1
            self.gameState?.combo  = 0
            if (self.gameState?.lives ?? 0) <= 0 { self.endGame() }
        }

        // Hit particles
        let blast = makeHitParticles()
        blast.position  = skaterNode.position
        blast.zPosition = 15
        addChild(blast)
        let seq = SKAction.sequence([SKAction.wait(forDuration: 0.8),
                                     SKAction.removeFromParent()])
        blast.run(seq)

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.isInvincible = false
        }
    }

    func makeHitParticles() -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleBirthRate     = 200
        emitter.numParticlesToEmit    = 40
        emitter.particleLifetime      = 0.5
        emitter.particleLifetimeRange = 0.3
        emitter.particlePositionRange = CGVector(dx: 30, dy: 30)
        emitter.particleSpeed         = 120
        emitter.particleSpeedRange    = 60
        emitter.emissionAngle         = .pi / 2
        emitter.emissionAngleRange    = .pi * 2
        emitter.particleAlpha         = 1
        emitter.particleAlphaSpeed    = -2.0
        emitter.particleScale         = 0.06
        emitter.particleScaleRange    = 0.04
        emitter.particleScaleSpeed    = -0.1
        emitter.particleColor         = UIColor(red: 1, green: 0.24, blue: 0.55, alpha: 1)
        emitter.particleColorBlendFactor = 1
        emitter.particleBlendMode     = .add
        return emitter
    }

    // MARK: Helpers
    func groundY() -> CGFloat { size.height * 0.2 }

    func wrapLayer(_ layer: SKNode, tileWidth: CGFloat, speed: CGFloat) {
        if layer.position.x < -tileWidth { layer.position.x += tileWidth }
    }

    func randomTrickName() -> String {
        ["OLLIE!", "KICKFLIP!", "SHOVE-IT!", "HEELFLIP!", "360!", "NOLLIE!"].randomElement()!
    }

    func endGame() {
        gameRunning = false
        DispatchQueue.main.async { self.gameState?.isGameOver = true }
    }

    func restartGame() {
        // Remove all obstacles
        enumerateChildNodes(withName: "obstacle") { node, _ in node.removeFromParent() }

        // Reset state
        DispatchQueue.main.async {
            self.gameState?.score    = 0
            self.gameState?.lives    = 3
            self.gameState?.combo    = 0
            self.gameState?.timeLeft = 60
            self.gameState?.isGameOver = false
        }

        skaterNode.position = CGPoint(x: size.width * 0.2, y: groundY() + 50)
        skaterNode.physicsBody?.velocity = .zero

        // Reset layers
        bgLayer.position.x    = 0
        midLayer.position.x   = 0
        nearLayer.position.x  = 0
        floorLayer.position.x = 0

        obstacleTimer   = 0
        obstacleInterval = 2.2
        secondTimer     = 0
        lastUpdateTime  = 0
        distance        = 0
        speedMultiplier = 1.0
        isInvincible    = false
        isJumping       = false

        gameRunning = true
    }
}

final class GameStateModel: ObservableObject {
    @Published var score:            Int  = 0
    @Published var lives:            Int  = 3
    @Published var combo:            Int  = 0
    @Published var timeLeft:         Int  = 60
    @Published var isGameOver:       Bool = false
    @Published var jumpRequested:    Bool = false
    @Published var restartRequested: Bool = false
    @Published var currentTrick:     String = ""
    @Published var showTrick:        Bool = false
}

