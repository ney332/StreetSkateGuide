//import SwiftUI
import SceneKit
import SwiftUI

struct GameView3D: View {
    let onExit: () -> Void
    
    @State private var score = 0
    @State private var obstacles: [Obstacle3D] = []
    @State private var timeRemaining = 60
    @State private var gameStarted = false
    @State private var gameOver = false
    @State private var showInstructions = true
    @State private var currentTrick: TrickAnimation = .none
    @State private var comboMultiplier = 1
    @State private var lastTrickTime: Date?
    @State private var showTrickName = false
    @State private var lastPerformedTrick: SkateTrick?
    @State private var isInvincible = false
    @State private var lives = 3
    @State private var skaterXPosition: Float = -5
    @State private var skaterYPosition: Float = 0
    @State private var skaterSpeed: Float = 0.15
    @State private var cameraOffset: Float = 0  // Para mover o cenário
    @State private var isTrickAnimating = false
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    let gameTimer = Timer.publish(every: 0.02, on: .main, in: .common).autoconnect()
    
    enum TrickAnimation {
        case none
        case ollie
        case shoveIt
        case kickflip
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Scene 3D
                if !showInstructions && !gameOver {
                    Game3DSceneView(
                        obstacles: $obstacles,
                        skaterXPosition: $skaterXPosition,
                        skaterYPosition: $skaterYPosition,
                        currentTrick: $currentTrick,
                        isInvincible: $isInvincible,
                        isTrickAnimating: $isTrickAnimating,
                        cameraOffset: $cameraOffset
                    )
                    .ignoresSafeArea()
                } else {
                    // Background para menus
                    LinearGradient(
                        colors: [
                            Color(red: 0.3, green: 0.6, blue: 1.0),
                            Color(red: 0.5, green: 0.75, blue: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea()
                }
                
                VStack(spacing: 0) {
                    if !showInstructions {
                        // Header do jogo
                        GameHeader(
                            score: score,
                            timeRemaining: timeRemaining,
                            comboMultiplier: comboMultiplier,
                            lives: lives,
                            onExit: {
                                gameOver = true
                            }
                        )
                    }
                    
                    Spacer()
                    
                    // Área de conteúdo
                    if showInstructions {
                        GameInstructions3D(onStart: {
                            withAnimation {
                                showInstructions = false
                                gameStarted = true
                                spawnObstacle()
                            }
                        })
                    } else if gameOver {
                        GameOver(score: score, onRestart: restartGame, onExit: onExit)
                    } else {
                        // Controles
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                GameControls(
                                    onOllie: { performTrick(.ollie) },
                                    onShoveIt: { performTrick(.shoveIt) },
                                    onKickflip: { performTrick(.kickflip) }
                                )
                                .frame(width: min(geometry.size.width * 0.25, 300))
                                .padding(.trailing, 30)
                                .padding(.bottom, 30)
                            }
                        }
                    }
                }
                
                // Notificação de manobra
                if showTrickName, let trick = lastPerformedTrick {
                    VStack {
                        TrickNotification(trick: trick, multiplier: comboMultiplier)
                            .transition(.scale.combined(with: .opacity))
                            .padding(.top, 100)
                        Spacer()
                    }
                    .zIndex(100)
                }
            }
            .onReceive(timer) { _ in
                if gameStarted && !gameOver && !showInstructions {
                    if timeRemaining > 0 {
                        timeRemaining -= 1
                    } else {
                        endGame()
                    }
                }
            }
            .onReceive(gameTimer) { _ in
                if gameStarted && !gameOver && !showInstructions {
                    updateGame()
                }
            }
        }
    }
    
    func updateGame() {
        // Mover skatista para frente (eixo X positivo)
        skaterXPosition += skaterSpeed
        
        // Atualizar offset da câmera/cenário para seguir o jogador
        cameraOffset = skaterXPosition
        
        // Não remover obstáculos, verificar quando passam do skatista
        for index in obstacles.indices.reversed() {
            // Remover obstáculos que já passaram muito para trás do skatista
            if obstacles[index].xPosition < skaterXPosition - 10 {
                obstacles.remove(at: index)
            }
        }
        
        // Spawn novos obstáculos à frente
        if obstacles.isEmpty || (obstacles.last!.xPosition - skaterXPosition) < 30 {
            spawnObstacle()
        }
        
        // Verificar colisões
        checkCollisions()
    }
    
    func spawnObstacle() {
        let types: [ObstacleType] = [.cone, .rail, .ramp]
        let randomType = types.randomElement()!
        let randomLane = Float.random(in: -2.0...2.0) // Variação no eixo Z (laterais)
        let nextXPosition = skaterXPosition + 40 + Float.random(in: 0...10)
        obstacles.append(Obstacle3D(type: randomType, xPosition: nextXPosition, zPosition: randomLane))
    }
    
    func checkCollisions() {
        guard !isInvincible else { return }
        
        for obstacle in obstacles {
            let horizontalDistance = abs(obstacle.xPosition - skaterXPosition)
            let lateralDistance = abs(obstacle.zPosition - 0) // Skatista sempre em Z=0
            
            // Colidiu se estiver próximo no eixo X e Z
            if horizontalDistance < 1.5 && lateralDistance < 1.2 {
                // Verificar se pulou alto o suficiente (altura relativa)
                if skaterYPosition < 1.2 {
                    hitObstacle()
                }
            }
        }
    }
    
    func hitObstacle() {
        isInvincible = true
        lives -= 1
        comboMultiplier = 1
        
        if lives <= 0 {
            endGame()
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            isInvincible = false
        }
    }
    
    func performTrick(_ trick: SkateTrick) {
        guard gameStarted, !gameOver, currentTrick == .none, !isTrickAnimating else { return }
        
        isTrickAnimating = true
        
        switch trick {
        case .ollie:
            currentTrick = .ollie
        case .shoveIt:
            currentTrick = .shoveIt
        case .kickflip:
            currentTrick = .kickflip
        }
        
        // Pular
        withAnimation(.easeOut(duration: 0.35)) {
            skaterYPosition = 2.5
        }
        
        // Voltar ao chão
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            withAnimation(.easeIn(duration: 0.3)) {
                skaterYPosition = 0
                currentTrick = .none
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isTrickAnimating = false
            }
        }
        
        // Pontuar
        let now = Date()
        if let lastTime = lastTrickTime, now.timeIntervalSince(lastTime) < 2.5 {
            comboMultiplier = min(comboMultiplier + 1, 5)
        } else {
            comboMultiplier = 1
        }
        lastTrickTime = now
        
        let basePoints: Int
        switch trick {
        case .ollie: basePoints = 100
        case .shoveIt: basePoints = 150
        case .kickflip: basePoints = 200
        }
        
        let points = basePoints * comboMultiplier
        score += points
        
        // Mostrar notificação
        lastPerformedTrick = trick
        showTrickName = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation {
                showTrickName = false
            }
        }
    }
    
    func endGame() {
        gameOver = true
        gameStarted = false
    }
    
    func restartGame() {
        score = 0
        timeRemaining = 60
        gameOver = false
        gameStarted = true
        comboMultiplier = 1
        lastTrickTime = nil
        obstacles.removeAll()
        lives = 3
        isInvincible = false
        skaterXPosition = -5
        skaterYPosition = 0  // Altura relativa ao chão
        cameraOffset = 0
        spawnObstacle()
    }
}

// MARK: - Models
struct Obstacle3D: Identifiable {
    let id = UUID()
    let type: ObstacleType
    var xPosition: Float  // Posição à frente (profundidade)
    var zPosition: Float  // Posição lateral (esquerda/direita)
}

// MARK: - 3D Scene View
struct Game3DSceneView: UIViewRepresentable {
    @Binding var obstacles: [Obstacle3D]
    @Binding var skaterXPosition: Float
    @Binding var skaterYPosition: Float
    @Binding var currentTrick: GameView3D.TrickAnimation
    @Binding var isInvincible: Bool
    @Binding var isTrickAnimating: Bool
    @Binding var cameraOffset: Float
    
    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.scene = createScene()
        scnView.autoenablesDefaultLighting = true
        scnView.allowsCameraControl = false
        scnView.backgroundColor = UIColor(red: 0.5, green: 0.75, blue: 1.0, alpha: 1.0)
        scnView.antialiasingMode = .multisampling4X
        
        // Armazenar referência
        context.coordinator.scnView = scnView
        
        return scnView
    }
    
    func updateUIView(_ scnView: SCNView, context: Context) {
        guard let scene = scnView.scene else { return }
        
        // Manter skatista fixo na tela (posição visual fixa)
        let screenPositionX: Float = -3  // Posição fixa na tela
        
        if let skaterNode = scene.rootNode.childNode(withName: "skater", recursively: true) {
            skaterNode.position.x = screenPositionX
            skaterNode.position.y = 1.5 + skaterYPosition
            skaterNode.opacity = isInvincible ? 0.5 : 1.0
        }
        
        if let skateboardNode = scene.rootNode.childNode(withName: "skateboard", recursively: true) {
            skateboardNode.position.x = screenPositionX
            skateboardNode.position.y = 0.3 + skaterYPosition
            skateboardNode.opacity = isInvincible ? 0.5 : 1.0
        }
        
        // PARALLAX: Mover camadas do cenário em velocidades diferentes
        context.coordinator.updateParallax(cameraOffset: cameraOffset, scene: scene)
        
        // Atualizar animação de trick
        context.coordinator.updateTrickAnimation(currentTrick: currentTrick, scene: scene)
        
        // Atualizar obstáculos (movem na velocidade total)
        context.coordinator.updateObstacles(obstacles: obstacles, scene: scene, cameraOffset: cameraOffset)
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator {
        var scnView: SCNView?
        var obstacleNodes: [UUID: SCNNode] = [:]
        var currentAnimatingTrick: GameView3D.TrickAnimation = .none
        
        func updateParallax(cameraOffset: Float, scene: SCNScene) {
            // Camada 1: Céu (não se move)
            // Camada 2: Nuvens (se movem muito lentamente - 10% da velocidade)
            scene.rootNode.childNodes(passingTest: { node, _ in
                node.name == "cloud"
            }).forEach { node in
                if let originalX = node.value(forKey: "originalX") as? Float {
                    node.position.x = originalX - (cameraOffset * 0.1)
                }
            }
            
            // Camada 3: Prédios distantes (20% da velocidade)
            scene.rootNode.childNodes(passingTest: { node, _ in
                node.name == "building_far"
            }).forEach { node in
                if let originalX = node.value(forKey: "originalX") as? Float {
                    node.position.x = originalX - (cameraOffset * 0.2)
                }
            }
            
            // Camada 4: Prédios médios (40% da velocidade)
            scene.rootNode.childNodes(passingTest: { node, _ in
                node.name == "building_mid"
            }).forEach { node in
                if let originalX = node.value(forKey: "originalX") as? Float {
                    node.position.x = originalX - (cameraOffset * 0.4)
                }
            }
            
            // Camada 5: Árvores e postes (70% da velocidade)
            scene.rootNode.childNodes(passingTest: { node, _ in
                node.name == "tree" || node.name == "lamp"
            }).forEach { node in
                if let originalX = node.value(forKey: "originalX") as? Float {
                    node.position.x = originalX - (cameraOffset * 0.7)
                }
            }
            
            // Camada 6: Chão e linhas (100% da velocidade - movem junto com obstáculos)
            scene.rootNode.childNodes(passingTest: { node, _ in
                node.name == "ground" || node.name == "line" || node.name == "marker" || node.name == "sidewalk"
            }).forEach { node in
                if let originalX = node.value(forKey: "originalX") as? Float {
                    node.position.x = originalX - cameraOffset
                }
            }
        }
        
        func updateTrickAnimation(currentTrick: GameView3D.TrickAnimation, scene: SCNScene) {
            guard currentTrick != currentAnimatingTrick else { return }
            currentAnimatingTrick = currentTrick
            
            guard let skaterNode = scene.rootNode.childNode(withName: "skater", recursively: true),
                  let skateboardNode = scene.rootNode.childNode(withName: "skateboard", recursively: true) else { return }
            
            // Remover animações anteriores
            skaterNode.removeAllActions()
            skateboardNode.removeAllActions()
            
            switch currentTrick {
            case .ollie:
                let rotate = SCNAction.rotateBy(x: 0, y: 0, z: 0.2, duration: 0.35)
                let rotateBack = SCNAction.rotateBy(x: 0, y: 0, z: -0.2, duration: 0.35)
                skateboardNode.runAction(SCNAction.sequence([rotate, rotateBack]))
                
            case .shoveIt:
                // Giro horizontal (em torno do eixo Y - vertical)
                let rotate = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 0.7)
                skateboardNode.runAction(rotate)
                
            case .kickflip:
                // Giro no eixo Z (lateral)
                let skateSpin = SCNAction.rotateBy(x: 0, y: 0, z: CGFloat.pi * 2, duration: 0.7)
                let bodyRotate = SCNAction.rotateBy(x: 0, y: 0.6, z: 0, duration: 0.7)
                let bodyBack = SCNAction.rotateBy(x: 0, y: -0.6, z: 0, duration: 0.3)
                
                skateboardNode.runAction(skateSpin)
                skaterNode.runAction(SCNAction.sequence([bodyRotate, bodyBack]))
                
            case .none:
                break
            }
        }
        
        func updateObstacles(obstacles: [Obstacle3D], scene: SCNScene, cameraOffset: Float) {
            // Remover obstáculos que não existem mais
            let currentIDs = Set(obstacles.map { $0.id })
            let nodesToRemove = obstacleNodes.keys.filter { !currentIDs.contains($0) }
            
            for id in nodesToRemove {
                obstacleNodes[id]?.removeFromParentNode()
                obstacleNodes.removeValue(forKey: id)
            }
            
            // Atualizar ou criar obstáculos
            for obstacle in obstacles {
                if let node = obstacleNodes[obstacle.id] {
                    // Atualizar posição relativa à câmera
                    node.position.x = obstacle.xPosition - cameraOffset
                    node.position.z = obstacle.zPosition
                    node.position.y = 0.4
                } else {
                    // Criar novo obstáculo
                    let node = create3DObstacle(type: obstacle.type)
                    node.position = SCNVector3(obstacle.xPosition - cameraOffset, 0.4, obstacle.zPosition)
                    scene.rootNode.addChildNode(node)
                    obstacleNodes[obstacle.id] = node
                }
            }
        }
    }
    
    func createScene() -> SCNScene {
        let scene = SCNScene()
        
        // Câmera - Side View fixa (estilo plataforma 2.5D)
        let cameraNode = SCNNode()
        cameraNode.name = "camera"
        cameraNode.camera = SCNCamera()
        cameraNode.camera?.fieldOfView = 65
        cameraNode.camera?.zNear = 0.1
        cameraNode.camera?.zFar = 100
        // Câmera completamente de lado, olhando para o eixo X
        cameraNode.position = SCNVector3(x: 0, y: 4, z: 12)
        cameraNode.eulerAngles = SCNVector3(x: -0.2, y: 0, z: 0)
        scene.rootNode.addChildNode(cameraNode)
        
        // Luz ambiente
        let ambientLight = SCNNode()
        ambientLight.light = SCNLight()
        ambientLight.light!.type = .ambient
        ambientLight.light!.color = UIColor(white: 0.7, alpha: 1.0)
        scene.rootNode.addChildNode(ambientLight)
        
        // Luz direcional (sol)
        let sunLight = SCNNode()
        sunLight.light = SCNLight()
        sunLight.light!.type = .directional
        sunLight.light!.color = UIColor(white: 1.0, alpha: 1.0)
        sunLight.light!.intensity = 1000
        sunLight.light!.castsShadow = true
        sunLight.light!.shadowRadius = 5
        sunLight.light!.shadowColor = UIColor.black.withAlphaComponent(0.5)
        sunLight.position = SCNVector3(x: 0, y: 20, z: 15)
        sunLight.eulerAngles = SCNVector3(x: -.pi / 4, y: 0, z: 0)
        scene.rootNode.addChildNode(sunLight)
        
        // === CAMADA 1: Céu de fundo (muito longe) ===
        let skyPlane = SCNNode()
        let skyGeometry = SCNPlane(width: 60, height: 20)
        let skyMaterial = SCNMaterial()
        skyMaterial.diffuse.contents = UIColor(red: 0.4, green: 0.7, blue: 1.0, alpha: 1.0)
        skyGeometry.materials = [skyMaterial]
        skyPlane.geometry = skyGeometry
        skyPlane.position = SCNVector3(x: 0, y: 8, z: -30)
        skyPlane.name = "sky"
        scene.rootNode.addChildNode(skyPlane)
        
        // Nuvens de fundo
        for i in 0..<8 {
            let cloud = createCloud()
            let xPos = Float(i * 15) - 20
            cloud.position = SCNVector3(
                x: xPos,
                y: Float.random(in: 10...15),
                z: Float.random(in: -28...(-25))
            )
            cloud.scale = SCNVector3(2, 2, 2)
            cloud.name = "cloud"
            cloud.setValue(xPos, forKey: "originalX")
            scene.rootNode.addChildNode(cloud)
        }
        
        // === CAMADA 2: Prédios distantes ===
        for i in 0..<20 {
            let building = createBuilding()
            let height = Float.random(in: 8...18)
            let xPos = Float(i * 8) - 30
            building.position = SCNVector3(
                x: xPos,
                y: height / 2,
                z: Float.random(in: -20...(-15))
            )
            building.scale = SCNVector3(1.5, height, 1.5)
            building.name = "building_far"
            building.setValue(xPos, forKey: "originalX")
            scene.rootNode.addChildNode(building)
        }
        
        // === CAMADA 3: Prédios médios ===
        for i in 0..<25 {
            let building = createBuilding()
            let height = Float.random(in: 6...12)
            let xPos = Float(i * 6) - 25
            building.position = SCNVector3(
                x: xPos,
                y: height / 2,
                z: Float.random(in: -12...(-8))
            )
            building.scale = SCNVector3(1.2, height, 1.2)
            building.geometry?.firstMaterial?.diffuse.contents = UIColor(
                red: 0.4,
                green: 0.3,
                blue: 0.6,
                alpha: 0.7
            )
            building.name = "building_mid"
            building.setValue(xPos, forKey: "originalX")
            scene.rootNode.addChildNode(building)
        }
        
        // === CAMADA 4: Elementos próximos (árvores, postes) ===
        for i in 0..<30 {
            if i % 3 == 0 {
                let tree = createTree()
                let xPos = Float(i * 4) - 20
                tree.position = SCNVector3(
                    x: xPos,
                    y: 0,
                    z: Float.random(in: -6...(-4))
                )
                tree.name = "tree"
                tree.setValue(xPos, forKey: "originalX")
                scene.rootNode.addChildNode(tree)
            }
            
            if i % 4 == 0 {
                let lamp = createStreetLamp()
                let xPos = Float(i * 5) - 15
                lamp.position = SCNVector3(
                    x: xPos,
                    y: 0,
                    z: -3
                )
                lamp.name = "lamp"
                lamp.setValue(xPos, forKey: "originalX")
                scene.rootNode.addChildNode(lamp)
            }
        }
        
        // === CAMADA 5: Chão da pista (plano principal) ===
        let ground = SCNNode()
        let groundGeometry = SCNPlane(width: 200, height: 8)
        let groundMaterial = SCNMaterial()
        groundMaterial.diffuse.contents = UIColor.darkGray
        groundMaterial.specular.contents = UIColor.white
        groundMaterial.specular.intensity = 0.2
        groundGeometry.materials = [groundMaterial]
        ground.geometry = groundGeometry
        ground.eulerAngles = SCNVector3(x: -.pi / 2, y: 0, z: 0)
        ground.position = SCNVector3(x: 50, y: 0, z: 0)
        ground.name = "ground"
        ground.setValue(Float(50), forKey: "originalX")
        scene.rootNode.addChildNode(ground)
        
        // Linhas da pista (side view)
        for i in 0..<40 {
            let line = SCNNode()
            let lineGeometry = SCNBox(width: 2, height: 0.05, length: 0.3, chamferRadius: 0)
            let lineMaterial = SCNMaterial()
            lineMaterial.diffuse.contents = UIColor.white
            lineMaterial.emission.contents = UIColor.white.withAlphaComponent(0.3)
            lineGeometry.materials = [lineMaterial]
            line.geometry = lineGeometry
            let xPos = Float(i * 5) - 20
            line.position = SCNVector3(x: xPos, y: 0.03, z: 0)
            line.name = "line"
            line.setValue(xPos, forKey: "originalX")
            scene.rootNode.addChildNode(line)
        }
        
        // Marcações laterais da pista
        for z: Float in [-3, 3] {
            for i in 0..<40 {
                let marker = SCNNode()
                let markerGeometry = SCNBox(width: 0.5, height: 0.05, length: 0.2, chamferRadius: 0)
                let markerMaterial = SCNMaterial()
                markerMaterial.diffuse.contents = UIColor.yellow
                markerGeometry.materials = [markerMaterial]
                marker.geometry = markerGeometry
                let xPos = Float(i * 5) - 20
                marker.position = SCNVector3(x: xPos, y: 0.03, z: z)
                marker.name = "marker"
                marker.setValue(xPos, forKey: "originalX")
                scene.rootNode.addChildNode(marker)
            }
        }
        
        // Calçadas laterais
        for z: Float in [-4, 4] {
            let sidewalk = SCNNode()
            let sidewalkGeometry = SCNPlane(width: 200, height: 2)
            let sidewalkMaterial = SCNMaterial()
            sidewalkMaterial.diffuse.contents = UIColor(white: 0.6, alpha: 1.0)
            sidewalkGeometry.materials = [sidewalkMaterial]
            sidewalk.geometry = sidewalkGeometry
            sidewalk.eulerAngles = SCNVector3(x: -.pi / 2, y: 0, z: 0)
            sidewalk.position = SCNVector3(x: 50, y: 0.1, z: z)
            sidewalk.name = "sidewalk"
            sidewalk.setValue(Float(50), forKey: "originalX")
            scene.rootNode.addChildNode(sidewalk)
        }
        
        // Skatista - começa à esquerda na visão lateral
        let skater = createSkater()
        skater.name = "skater"
        skater.position = SCNVector3(x: -5, y: 1.5, z: 0)
        skater.eulerAngles = SCNVector3(x: 0, y: .pi / 2, z: 0) // Virado para direita
        scene.rootNode.addChildNode(skater)
        
        // Skateboard
        let skateboard = createSkateboard()
        skateboard.name = "skateboard"
        skateboard.position = SCNVector3(x: -5, y: 0.3, z: 0)
        skateboard.eulerAngles = SCNVector3(x: 0, y: .pi / 2, z: 0) // Virado para direita
        scene.rootNode.addChildNode(skateboard)
        
        return scene
    }
    
    func createSkater() -> SCNNode {
        let skaterGroup = SCNNode()
        
        // Cabeça
        let head = SCNNode()
        let headGeometry = SCNSphere(radius: 0.35)
        let headMaterial = SCNMaterial()
        headMaterial.diffuse.contents = UIColor(red: 1.0, green: 0.8, blue: 0.7, alpha: 1.0)
        headGeometry.materials = [headMaterial]
        head.geometry = headGeometry
        head.position = SCNVector3(x: 0, y: 2.3, z: 0)
        skaterGroup.addChildNode(head)
        
        // Cabelo
        let hair = SCNNode()
        let hairGeometry = SCNSphere(radius: 0.37)
        let hairMaterial = SCNMaterial()
        hairMaterial.diffuse.contents = UIColor.black
        hairGeometry.materials = [hairMaterial]
        hair.geometry = hairGeometry
        hair.position = SCNVector3(x: 0, y: 2.45, z: 0)
        hair.scale = SCNVector3(1, 0.8, 1)
        skaterGroup.addChildNode(hair)
        
        // Rabo de cavalo
        let ponytail = SCNNode()
        let ponytailGeometry = SCNCapsule(capRadius: 0.08, height: 0.6)
        let ponytailMaterial = SCNMaterial()
        ponytailMaterial.diffuse.contents = UIColor.black
        ponytailGeometry.materials = [ponytailMaterial]
        ponytail.geometry = ponytailGeometry
        ponytail.position = SCNVector3(x: -0.3, y: 2.3, z: -0.1)
        ponytail.eulerAngles = SCNVector3(x: 0, y: 0, z: -0.5)
        skaterGroup.addChildNode(ponytail)
        
        // Corpo
        let body = SCNNode()
        let bodyGeometry = SCNBox(width: 0.5, height: 0.8, length: 0.3, chamferRadius: 0.05)
        let bodyMaterial = SCNMaterial()
        bodyMaterial.diffuse.contents = UIColor.purple
        bodyGeometry.materials = [bodyMaterial]
        body.geometry = bodyGeometry
        body.position = SCNVector3(x: 0, y: 1.5, z: 0)
        skaterGroup.addChildNode(body)
        
        // Braço esquerdo
        let leftArm = SCNNode()
        let armGeometry = SCNCapsule(capRadius: 0.1, height: 0.6)
        let armMaterial = SCNMaterial()
        armMaterial.diffuse.contents = UIColor.purple
        armGeometry.materials = [armMaterial]
        leftArm.geometry = armGeometry
        leftArm.position = SCNVector3(x: 0.35, y: 1.6, z: 0)
        leftArm.eulerAngles = SCNVector3(x: 0, y: 0, z: 0.3)
        skaterGroup.addChildNode(leftArm)
        
        // Braço direito
        let rightArm = SCNNode()
        rightArm.geometry = armGeometry
        rightArm.position = SCNVector3(x: -0.35, y: 1.6, z: 0)
        rightArm.eulerAngles = SCNVector3(x: 0, y: 0, z: -0.3)
        skaterGroup.addChildNode(rightArm)
        
        // Perna esquerda
        let leftLeg = SCNNode()
        let legGeometry = SCNCapsule(capRadius: 0.12, height: 0.9)
        let legMaterial = SCNMaterial()
        legMaterial.diffuse.contents = UIColor.blue
        legGeometry.materials = [legMaterial]
        leftLeg.geometry = legGeometry
        leftLeg.position = SCNVector3(x: 0.15, y: 0.65, z: 0)
        skaterGroup.addChildNode(leftLeg)
        
        // Perna direita
        let rightLeg = SCNNode()
        rightLeg.geometry = legGeometry
        rightLeg.position = SCNVector3(x: -0.15, y: 0.65, z: 0)
        skaterGroup.addChildNode(rightLeg)
        
        // Pé esquerdo
        let leftFoot = SCNNode()
        let footGeometry = SCNBox(width: 0.15, height: 0.1, length: 0.3, chamferRadius: 0.02)
        let footMaterial = SCNMaterial()
        footMaterial.diffuse.contents = UIColor.white
        footGeometry.materials = [footMaterial]
        leftFoot.geometry = footGeometry
        leftFoot.position = SCNVector3(x: 0.15, y: 0.25, z: 0.05)
        skaterGroup.addChildNode(leftFoot)
        
        // Pé direito
        let rightFoot = SCNNode()
        rightFoot.geometry = footGeometry
        rightFoot.position = SCNVector3(x: -0.15, y: 0.25, z: 0.05)
        skaterGroup.addChildNode(rightFoot)
        
        return skaterGroup
    }
    
    func createSkateboard() -> SCNNode {
        let skateGroup = SCNNode()
        
        // Deck (tábua)
        let deck = SCNNode()
        let deckGeometry = SCNBox(width: 0.4, height: 0.05, length: 1.2, chamferRadius: 0.02)
        let deckMaterial = SCNMaterial()
        deckMaterial.diffuse.contents = UIColor(red: 1.0, green: 0.4, blue: 0.6, alpha: 1.0)
        deckGeometry.materials = [deckMaterial]
        deck.geometry = deckGeometry
        skateGroup.addChildNode(deck)
        
        // Trucks (eixos)
        for z: Float in [-0.4, 0.4] {
            let truck = SCNNode()
            let truckGeometry = SCNCylinder(radius: 0.05, height: 0.5)
            let truckMaterial = SCNMaterial()
            truckMaterial.diffuse.contents = UIColor.gray
            truckGeometry.materials = [truckMaterial]
            truck.geometry = truckGeometry
            truck.position = SCNVector3(x: 0, y: -0.05, z: z)
            truck.eulerAngles = SCNVector3(x: 0, y: 0, z: .pi / 2)
            skateGroup.addChildNode(truck)
        }
        
        // Rodas
        for x: Float in [-0.22, 0.22] {
            for z: Float in [-0.4, 0.4] {
                let wheel = SCNNode()
                let wheelGeometry = SCNCylinder(radius: 0.08, height: 0.06)
                let wheelMaterial = SCNMaterial()
                wheelMaterial.diffuse.contents = UIColor.darkGray
                wheelGeometry.materials = [wheelMaterial]
                wheel.geometry = wheelGeometry
                wheel.position = SCNVector3(x: x, y: -0.08, z: z)
                wheel.eulerAngles = SCNVector3(x: 0, y: 0, z: .pi / 2)
                skateGroup.addChildNode(wheel)
            }
        }
        
        return skateGroup
    }
    
    func createBuilding() -> SCNNode {
        let building = SCNNode()
        let buildingGeometry = SCNBox(width: 3, height: 1, length: 3, chamferRadius: 0.1)
        let buildingMaterial = SCNMaterial()
        buildingMaterial.diffuse.contents = UIColor(red: 0.5, green: 0.3, blue: 0.6, alpha: 0.5)
        buildingGeometry.materials = [buildingMaterial]
        building.geometry = buildingGeometry
        
        // Adicionar janelas
        let windowsNode = SCNNode()
        for row in 0..<3 {
            for col in 0..<2 {
                let window = SCNNode()
                let windowGeometry = SCNBox(width: 0.4, height: 0.3, length: 0.1, chamferRadius: 0)
                let windowMaterial = SCNMaterial()
                windowMaterial.diffuse.contents = UIColor.yellow.withAlphaComponent(0.6)
                windowMaterial.emission.contents = UIColor.yellow.withAlphaComponent(0.3)
                windowGeometry.materials = [windowMaterial]
                window.geometry = windowGeometry
                window.position = SCNVector3(
                    x: Float(col) * 0.8 - 0.4,
                    y: Float(row) * 0.25 - 0.25,
                    z: 1.6
                )
                windowsNode.addChildNode(window)
            }
        }
        building.addChildNode(windowsNode)
        
        return building
    }
    
    func createCloud() -> SCNNode {
        let cloudGroup = SCNNode()
        
        for i in 0..<3 {
            let sphere = SCNNode()
            let sphereGeometry = SCNSphere(radius: CGFloat.random(in: 0.5...0.8))
            let cloudMaterial = SCNMaterial()
            cloudMaterial.diffuse.contents = UIColor.white.withAlphaComponent(0.9)
            sphereGeometry.materials = [cloudMaterial]
            sphere.geometry = sphereGeometry
            sphere.position = SCNVector3(
                x: Float(i) * 0.6,
                y: Float.random(in: -0.2...0.2),
                z: 0
            )
            cloudGroup.addChildNode(sphere)
        }
        
        return cloudGroup
    }
    
    func createTree() -> SCNNode {
        let treeGroup = SCNNode()
        
        // Tronco
        let trunk = SCNNode()
        let trunkGeometry = SCNCylinder(radius: 0.15, height: 2.0)
        let trunkMaterial = SCNMaterial()
        trunkMaterial.diffuse.contents = UIColor.brown
        trunkGeometry.materials = [trunkMaterial]
        trunk.geometry = trunkGeometry
        trunk.position = SCNVector3(x: 0, y: 1.0, z: 0)
        treeGroup.addChildNode(trunk)
        
        // Copa (folhagem)
        let foliage = SCNNode()
        let foliageGeometry = SCNSphere(radius: 0.8)
        let foliageMaterial = SCNMaterial()
        foliageMaterial.diffuse.contents = UIColor.green
        foliageGeometry.materials = [foliageMaterial]
        foliage.geometry = foliageGeometry
        foliage.position = SCNVector3(x: 0, y: 2.3, z: 0)
        foliage.scale = SCNVector3(1, 1.2, 1)
        treeGroup.addChildNode(foliage)
        
        return treeGroup
    }
    
    func createStreetLamp() -> SCNNode {
        let lampGroup = SCNNode()
        
        // Poste
        let pole = SCNNode()
        let poleGeometry = SCNCylinder(radius: 0.08, height: 4.0)
        let poleMaterial = SCNMaterial()
        poleMaterial.diffuse.contents = UIColor.darkGray
        poleMaterial.metalness.contents = 0.8
        poleGeometry.materials = [poleMaterial]
        pole.geometry = poleGeometry
        pole.position = SCNVector3(x: 0, y: 2.0, z: 0)
        lampGroup.addChildNode(pole)
        
        // Luminária
        let light = SCNNode()
        let lightGeometry = SCNSphere(radius: 0.2)
        let lightMaterial = SCNMaterial()
        lightMaterial.diffuse.contents = UIColor.yellow
        lightMaterial.emission.contents = UIColor.yellow
        lightGeometry.materials = [lightMaterial]
        light.geometry = lightGeometry
        light.position = SCNVector3(x: 0, y: 4.1, z: 0)
        lampGroup.addChildNode(light)
        
        // Luz real
        let lampLight = SCNNode()
        lampLight.light = SCNLight()
        lampLight.light!.type = .omni
        lampLight.light!.color = UIColor.yellow
        lampLight.light!.intensity = 100
        lampLight.position = SCNVector3(x: 0, y: 4.1, z: 0)
        lampGroup.addChildNode(lampLight)
        
        return lampGroup
    }
}

// Função auxiliar para criar obstáculos 3D
func create3DObstacle(type: ObstacleType) -> SCNNode {
    let obstacleNode = SCNNode()
    
    switch type {
    case .cone:
        // Cone de trânsito
        let cone = SCNCone(topRadius: 0.1, bottomRadius: 0.3, height: 0.8)
        let coneMaterial = SCNMaterial()
        coneMaterial.diffuse.contents = UIColor.orange
        cone.materials = [coneMaterial]
        obstacleNode.geometry = cone
        obstacleNode.position.y = 0.4
        
        // Base preta
        let base = SCNNode()
        let baseGeometry = SCNCylinder(radius: 0.35, height: 0.05)
        let baseMaterial = SCNMaterial()
        baseMaterial.diffuse.contents = UIColor.black
        baseGeometry.materials = [baseMaterial]
        base.geometry = baseGeometry
        base.position.y = 0.025
        obstacleNode.addChildNode(base)
        
    case .rail:
        // Rail de skate
        let rail = SCNNode()
        let railGeometry = SCNCylinder(radius: 0.06, height: 2.0)
        let railMaterial = SCNMaterial()
        railMaterial.diffuse.contents = UIColor.gray
        railMaterial.metalness.contents = 0.8
        railGeometry.materials = [railMaterial]
        rail.geometry = railGeometry
        rail.eulerAngles = SCNVector3(x: 0, y: 0, z: .pi / 2)
        rail.position.y = 0.6
        obstacleNode.addChildNode(rail)
        
        // Suportes
        for x: Float in [-0.8, 0.8] {
            let support = SCNNode()
            let supportGeometry = SCNBox(width: 0.1, height: 0.6, length: 0.1, chamferRadius: 0)
            let supportMaterial = SCNMaterial()
            supportMaterial.diffuse.contents = UIColor.gray
            supportGeometry.materials = [supportMaterial]
            support.geometry = supportGeometry
            support.position = SCNVector3(x: x, y: 0.3, z: 0)
            obstacleNode.addChildNode(support)
        }
        
    case .ramp:
        // Rampa
        let ramp = SCNNode()
        let rampGeometry = SCNBox(width: 1.5, height: 0.1, length: 1.2, chamferRadius: 0)
        let rampMaterial = SCNMaterial()
        rampMaterial.diffuse.contents = UIColor.brown
        rampGeometry.materials = [rampMaterial]
        ramp.geometry = rampGeometry
        ramp.eulerAngles = SCNVector3(x: -0.5, y: 0, z: 0)
        ramp.position = SCNVector3(x: 0, y: 0.3, z: 0)
        obstacleNode.addChildNode(ramp)
        
        // Base
        let base = SCNNode()
        let baseGeometry = SCNBox(width: 1.5, height: 0.1, length: 0.3, chamferRadius: 0)
        base.geometry = baseGeometry
        baseGeometry.materials = [rampMaterial]
        base.position = SCNVector3(x: 0, y: 0.05, z: 0.45)
        obstacleNode.addChildNode(base)
    }
    
    return obstacleNode
}

// MARK: - Game Instructions 3D
struct GameInstructions3D: View {
    let onStart: () -> Void
    
    var body: some View {
        HStack(spacing: 50) {
            VStack(spacing: 25) {
                Text("🛹 SKATE RUNNER 3D 🛹")
                    .font(.system(size: 48, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
                
                VStack(spacing: 15) {
                    InstructionRow(
                        icon: "cube.fill",
                        text: "Jogo em 3D com gráficos realistas!"
                    )
                    InstructionRow(
                        icon: "figure.skateboarding",
                        text: "Luna está andando de skate automaticamente"
                    )
                    InstructionRow(
                        icon: "exclamationmark.triangle.fill",
                        text: "Desvie dos obstáculos fazendo manobras"
                    )
                    InstructionRow(
                        icon: "hand.tap.fill",
                        text: "Toque nos botões para pular e executar tricks"
                    )
                    InstructionRow(
                        icon: "flame.fill",
                        text: "Faça combos para multiplicar seus pontos!"
                    )
                    InstructionRow(
                        icon: "heart.fill",
                        text: "Você tem 3 vidas - não bata nos obstáculos!"
                    )
                }
                .padding(30)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white.opacity(0.15))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                        )
                )
                
                Button(action: onStart) {
                    HStack(spacing: 12) {
                        Image(systemName: "play.fill")
                            .font(.system(size: 24))
                        Text("COMEÇAR JOGO 3D")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 60)
                    .padding(.vertical, 22)
                    .background(
                        LinearGradient(
                            colors: [.green, .blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(30)
                    .shadow(color: .green.opacity(0.5), radius: 15, x: 0, y: 8)
                }
            }
            .frame(maxWidth: 700)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Preview
#if DEBUG
struct GameView3D_Previews: PreviewProvider {
    static var previews: some View {
        GameView3D(onExit: {})
            .previewInterfaceOrientation(.landscapeLeft)
            .previewDevice("iPad Pro (12.9-inch) (6th generation)")
    }
}
#endif
