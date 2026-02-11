import SwiftUI

struct GameView: View {
    let onExit: () -> Void
    
    @State private var score = 0
    @State private var obstacles: [Obstacle] = []
    @State private var timeRemaining = 60
    @State private var gameStarted = false
    @State private var gameOver = false
    @State private var showInstructions = true
    @State private var skaterYPosition: CGFloat = 0
    @State private var currentTrick: TrickAnimation = .none
    @State private var comboMultiplier = 1
    @State private var lastTrickTime: Date?
    @State private var showTrickName = false
    @State private var lastPerformedTrick: SkateTrick?
    @State private var backgroundOffset: CGFloat = 0
    @State private var isInvincible = false
    @State private var lives = 3
    @State private var containerSize: CGSize = .zero
    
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
                // Fundo animado
                GameBackground(offset: $backgroundOffset)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Color.clear.onAppear { containerSize = geometry.size }.onChange(of: geometry.size) { newSize in containerSize = newSize }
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
                    
                    Spacer()
                    
                    // Área do jogo
                    if showInstructions {
                        GameInstructions(onStart: {
                            withAnimation {
                                showInstructions = false
                                gameStarted = true
                                spawnObstacle()
                            }
                        })
                    } else if gameOver {
                        GameOver(score: score, onRestart: restartGame, onExit: onExit)
                    } else {
                        ZStack {
                            // Pista/Chão
                            VStack {
                                Spacer()
                                
                                // Linha da pista
                                Rectangle()
                                    .fill(Color.white.opacity(0.3))
                                    .frame(height: 3)
                                    .padding(.bottom, 150)
                            }
                            
                            // Obstáculos
                            ForEach(obstacles) { obstacle in
                                ObstacleView(type: obstacle.type)
                                    .position(
                                        x: geometry.size.width - obstacle.xPosition,
                                        y: geometry.size.height - 200
                                    )
                            }
                            
                            // Skatista
                            SkaterCharacterGame(
                                trick: $currentTrick,
                                yPosition: $skaterYPosition,
                                isInvincible: isInvincible
                            )
                            .position(
                                x: geometry.size.width * 0.25,
                                y: geometry.size.height - 200 + skaterYPosition
                            )
                            
                            // Controles
                            VStack {
                                Spacer()
                                GameControls(
                                    onOllie: { performTrick(.ollie) },
                                    onShoveIt: { performTrick(.shoveIt) },
                                    onKickflip: { performTrick(.kickflip) }
                                )
                                .padding(.bottom, 40)
                                .frame(width: 300)
                            }
                        }
                    }
                    
                    // Notificação de manobra
                    if showTrickName, let trick = lastPerformedTrick {
                        TrickNotification(trick: trick, multiplier: comboMultiplier)
                            .transition(.scale.combined(with: .opacity))
                            .zIndex(100)
                    }
                }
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
                updateGame(containerSize: containerSize)
            }
        }
    }
    
    func updateGame(containerSize: CGSize) {
        // Mover fundo
        backgroundOffset -= 3
        if backgroundOffset <= -100 {
            backgroundOffset = 0
        }
        
        // Mover obstáculos
        for index in obstacles.indices {
            obstacles[index].xPosition += 8
        }
        
        // Remover obstáculos fora da tela
        obstacles.removeAll { $0.xPosition > containerSize.width + 100 }
        
        // Spawn novos obstáculos
        if obstacles.isEmpty || obstacles.last!.xPosition > 300 {
            spawnObstacle()
        }
        
        // Verificar colisões
        checkCollisions(containerSize: containerSize)
    }
    
    func spawnObstacle() {
        let types: [ObstacleType] = [.cone, .rail, .ramp]
        let randomType = types.randomElement()!
        obstacles.append(Obstacle(type: randomType, xPosition: -100))
    }
    
    func checkCollisions(containerSize: CGSize) {
        guard !isInvincible else { return }
        
        let skaterX: CGFloat = containerSize.width * 0.25
        let skaterY: CGFloat = containerSize.height - 200 + skaterYPosition
        
        for obstacle in obstacles {
            let obstacleX = containerSize.width - obstacle.xPosition
            
            // Verificar se está próximo horizontalmente
            if abs(skaterX - obstacleX) < 50 {
                // Verificar se está no chão (não pulou)
                if skaterYPosition > -80 {
                    // Colisão!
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
        
        // Invencibilidade temporária
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            isInvincible = false
        }
    }
    
    func performTrick(_ trick: SkateTrick) {
        guard gameStarted, !gameOver, currentTrick == .none else { return }
        
        // Executar animação da manobra
        switch trick {
        case .ollie:
            currentTrick = .ollie
        case .shoveIt:
            currentTrick = .shoveIt
        case .kickflip:
            currentTrick = .kickflip
        }
        
        // Pular
        withAnimation(.easeOut(duration: 0.3)) {
            skaterYPosition = -120
        }
        
        // Voltar ao chão
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            withAnimation(.easeIn(duration: 0.3)) {
                skaterYPosition = 0
                currentTrick = .none
            }
        }
        
        // Pontuar
        let now = Date()
        if let lastTime = lastTrickTime, now.timeIntervalSince(lastTime) < 2 {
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
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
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
        spawnObstacle()
    }
}

// MARK: - Obstacle Model
struct Obstacle: Identifiable {
    let id = UUID()
    let type: ObstacleType
    var xPosition: CGFloat
}

enum ObstacleType {
    case cone
    case rail
    case ramp
}

struct GameHeader: View {
    let score: Int
    let timeRemaining: Int
    let comboMultiplier: Int
    let lives: Int
    let onExit: () -> Void
    
    var body: some View {
        HStack(spacing: 15) {
            // Botão sair
            Button(action: onExit) {
                HStack(spacing: 5) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                    Text("Sair")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 15)
                .padding(.vertical, 10)
                .background(Color.black.opacity(0.4))
                .cornerRadius(20)
            }
            
            // Vidas
            HStack(spacing: 5) {
                ForEach(0..<3) { index in
                    Image(systemName: index < lives ? "heart.fill" : "heart")
                        .font(.system(size: 20))
                        .foregroundColor(index < lives ? .red : .white.opacity(0.3))
                }
            }
            
            Spacer()
            
            // Pontuação
            VStack(spacing: 3) {
                Text("PONTOS")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
                Text("\(score)")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundColor(.yellow)
            }
            
            Spacer()
            
            // Tempo
            VStack(spacing: 3) {
                Text("TEMPO")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
                HStack(spacing: 3) {
                    Image(systemName: "timer")
                        .font(.system(size: 16))
                    Text("\(timeRemaining)s")
                        .font(.system(size: 20, weight: .black, design: .rounded))
                }
                .foregroundColor(timeRemaining <= 10 ? .red : .white)
            }
            
            Spacer()
            
            // Combo
            if comboMultiplier > 1 {
                VStack(spacing: 3) {
                    Text("COMBO")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(.yellow.opacity(0.9))
                    Text("×\(comboMultiplier)")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundColor(.yellow)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 15)
        .background(
            LinearGradient(
                colors: [Color.black.opacity(0.5), Color.black.opacity(0.3)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
}

struct GameInstructions: View {
    let onStart: () -> Void
    
    var body: some View {
        VStack(spacing: 30) {
            Text("🛹 SKATE RUNNER 🛹")
                .font(.system(size: 38, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
            
            VStack(spacing: 18) {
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
                        .font(.system(size: 22))
                    Text("COMEÇAR")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 50)
                .padding(.vertical, 20)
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
            .scaleEffect(1.05)
        }
        .padding()
    }
}

struct InstructionRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.yellow)
                .frame(width: 40)
            
            Text(text)
                .font(.system(size: 17, weight: .medium, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.leading)
            
            Spacer()
        }
    }
}

struct SkaterCharacterGame: View {
    @Binding var trick: GameView.TrickAnimation
    @Binding var yPosition: CGFloat
    let isInvincible: Bool
    
    @State private var skateRotation: Double = 0
    @State private var characterRotation: Double = 0
    @State private var armRotation: Double = 0
    
    var body: some View {
        ZStack {
            // Skateboard
            RoundedRectangle(cornerRadius: 25)
                .fill(
                    LinearGradient(
                        colors: [.pink, .orange],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 80, height: 18)
                .rotationEffect(.degrees(skateRotation))
                .offset(y: 55)
                .opacity(isInvincible ? 0.5 : 1.0)
            
            // Rodas
            HStack(spacing: 50) {
                Circle()
                    .fill(Color.gray)
                    .frame(width: 14, height: 14)
                Circle()
                    .fill(Color.gray)
                    .frame(width: 14, height: 14)
            }
            .offset(y: 55)
            .opacity(isInvincible ? 0.5 : 1.0)
            
            // Personagem
            VStack(spacing: 4) {
                // Cabeça
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.orange, .pink],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 35, height: 35)
                    .overlay(
                        ZStack {
                            // Cabelo
                            Circle()
                                .fill(Color.black)
                                .frame(width: 38, height: 28)
                                .offset(y: -10)
                            
                            // Rabo de cavalo animado
                            Capsule()
                                .fill(Color.black)
                                .frame(width: 10, height: 28)
                                .offset(x: -20, y: -6)
                                .rotationEffect(.degrees(-15 + armRotation))
                            
                            // Rosto
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Color.black)
                                    .frame(width: 4, height: 4)
                                Circle()
                                    .fill(Color.black)
                                    .frame(width: 4, height: 4)
                            }
                            .offset(y: 1)
                            
                            // Sorriso
                            Arc(startAngle: .degrees(0), endAngle: .degrees(180))
                                .stroke(Color.black, lineWidth: 2)
                                .frame(width: 12, height: 6)
                                .offset(y: 8)
                        }
                    )
                
                // Corpo
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.purple)
                    .frame(width: 28, height: 38)
                
                // Braço
                Capsule()
                    .fill(Color.purple)
                    .frame(width: 10, height: 25)
                    .offset(x: 15, y: -25)
                    .rotationEffect(.degrees(armRotation))
                
                // Pernas
                HStack(spacing: 6) {
                    Capsule()
                        .fill(Color.blue)
                        .frame(width: 10, height: 28)
                    Capsule()
                        .fill(Color.blue)
                        .frame(width: 10, height: 28)
                }
            }
            .rotationEffect(.degrees(characterRotation))
            .opacity(isInvincible ? 0.5 : 1.0)
        }
        .onChange(of: trick) { newTrick in
            performTrickAnimation(newTrick)
        }
        .onAppear {
            // Animação idle do braço
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                armRotation = 15
            }
        }
    }
    
    func performTrickAnimation(_ trickType: GameView.TrickAnimation) {
        switch trickType {
        case .ollie:
            // Rotação leve do skate
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                skateRotation = 10
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                    skateRotation = 0
                }
            }
            
        case .shoveIt:
            // Giro completo do skate
            withAnimation(.easeInOut(duration: 0.6)) {
                skateRotation = 360
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                skateRotation = 0
            }
            
        case .kickflip:
            // Giro do skate e personagem
            withAnimation(.easeInOut(duration: 0.6)) {
                skateRotation = 360
                characterRotation = 45
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    skateRotation = 0
                    characterRotation = 0
                }
            }
            
        case .none:
            break
        }
    }
}

struct GameControls: View {
    let onOllie: () -> Void
    let onShoveIt: () -> Void
    let onKickflip: () -> Void
    
    var body: some View {
        VStack(spacing: 15) {
            ForEach([SkateTrick.ollie, .shoveIt, .kickflip], id: \.self) { trick in
                Button(action: {
                    switch trick {
                    case .ollie: onOllie()
                    case .shoveIt: onShoveIt()
                    case .kickflip: onKickflip()
                    }
                }) {
                    HStack {
                        Text(trick.emoji)
                            .font(.system(size: 28))
                        Text(trick.rawValue)
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                        Spacer()
                    }
                    .foregroundColor(.white)
                    .padding(20)
                    .background(trick.color)
                    .cornerRadius(15)
                    .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 3)
                }
            }
        }
        .padding(.horizontal, 30)
    }
}

struct GameOver: View {
    let score: Int
    let onRestart: () -> Void
    let onExit: () -> Void
    
    var body: some View {
        VStack(spacing: 30) {
            Text("FIM DE JOGO!")
                .font(.system(size: 42, weight: .black, design: .rounded))
                .foregroundColor(.white)
            
            VStack(spacing: 10) {
                Text("PONTUAÇÃO FINAL")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
                Text("\(score)")
                    .font(.system(size: 60, weight: .black, design: .rounded))
                    .foregroundColor(.yellow)
            }
            .padding(30)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.2))
            )
            
            VStack(spacing: 15) {
                Button(action: onRestart) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text("JOGAR NOVAMENTE")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 18)
                    .background(Color.green)
                    .cornerRadius(25)
                }
                
                Button(action: onExit) {
                    Text("VOLTAR AO INÍCIO")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 15)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(20)
                }
            }
        }
        .padding()
    }
}

struct TrickNotification: View {
    let trick: SkateTrick
    let multiplier: Int
    
    var body: some View {
        VStack(spacing: 8) {
            Text(trick.emoji)
                .font(.system(size: 40))
            Text("\(trick.rawValue)!")
                .font(.system(size: 24, weight: .black, design: .rounded))
                .foregroundColor(.white)
            
            HStack(spacing: 5) {
                if multiplier > 1 {
                    Text("×\(multiplier) COMBO!")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.yellow)
                }
                Text("+\(pointsForTrick(trick) * multiplier)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.yellow)
            }
        }
        .padding(25)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(trick.color.opacity(0.95))
                .shadow(color: .black.opacity(0.4), radius: 15, x: 0, y: 10)
        )
    }
    
    func pointsForTrick(_ trick: SkateTrick) -> Int {
        switch trick {
        case .ollie: return 100
        case .shoveIt: return 150
        case .kickflip: return 200
        }
    }
}

// MARK: - Game Background
struct GameBackground: View {
    @Binding var offset: CGFloat
    
    var body: some View {
        ZStack {
            // Céu com gradiente
            LinearGradient(
                colors: [
                    Color(red: 0.4, green: 0.7, blue: 1.0),
                    Color(red: 0.6, green: 0.8, blue: 1.0),
                    Color(red: 0.8, green: 0.9, blue: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Nuvens
            VStack {
                HStack(spacing: 150) {
                    ForEach(0..<5) { i in
                        Cloud()
                            .offset(x: offset + CGFloat(i * 200))
                    }
                }
                .offset(y: 50)
                
                Spacer()
            }
            
            // Prédios no fundo
            VStack {
                Spacer()
                
                HStack(spacing: 80) {
                    ForEach(0..<10) { i in
                        Building(height: CGFloat.random(in: 100...250))
                            .offset(x: offset * 0.3 + CGFloat(i * 150))
                    }
                }
                .padding(.bottom, 200)
            }
            
            // Chão/Pista
            VStack {
                Spacer()
                
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.gray.opacity(0.4), Color.gray.opacity(0.6)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: 200)
                    .overlay(
                        // Linhas da pista
                        VStack(spacing: 0) {
                            Rectangle()
                                .fill(Color.white.opacity(0.3))
                                .frame(height: 3)
                            Spacer()
                        }
                        .padding(.top, 50)
                    )
            }
            .ignoresSafeArea()
        }
    }
}

struct Cloud: View {
    var body: some View {
        HStack(spacing: -20) {
            Circle()
                .fill(Color.white.opacity(0.8))
                .frame(width: 50, height: 50)
            Circle()
                .fill(Color.white.opacity(0.8))
                .frame(width: 70, height: 70)
            Circle()
                .fill(Color.white.opacity(0.8))
                .frame(width: 60, height: 60)
        }
    }
}

struct Building: View {
    let height: CGFloat
    
    var body: some View {
        RoundedRectangle(cornerRadius: 5)
            .fill(
                LinearGradient(
                    colors: [Color.purple.opacity(0.3), Color.purple.opacity(0.5)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: 80, height: height)
            .overlay(
                // Janelas
                VStack(spacing: 8) {
                    ForEach(0..<Int(height / 30), id: \.self) { row in
                        HStack(spacing: 8) {
                            ForEach(0..<3) { _ in
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color.yellow.opacity(0.6))
                                    .frame(width: 15, height: 12)
                            }
                        }
                    }
                }
                .padding(8)
            )
    }
}

// MARK: - Obstacle View
struct ObstacleView: View {
    let type: ObstacleType
    
    var body: some View {
        Group {
            switch type {
            case .cone:
                TrafficCone()
            case .rail:
                SkateRail()
            case .ramp:
                SkateRamp()
            }
        }
    }
}

struct TrafficCone: View {
    var body: some View {
        ZStack {
            // Base
            RoundedRectangle(cornerRadius: 5)
                .fill(Color.black)
                .frame(width: 40, height: 8)
                .offset(y: 22)
            
            // Cone
            Triangle()
                .fill(
                    LinearGradient(
                        colors: [Color.orange, Color.orange.opacity(0.8)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 35, height: 45)
                .overlay(
                    // Listras brancas
                    VStack(spacing: 5) {
                        Rectangle()
                            .fill(Color.white)
                            .frame(height: 4)
                        Rectangle()
                            .fill(Color.white)
                            .frame(height: 4)
                    }
                    .frame(width: 30)
                    .offset(y: 5)
                )
        }
    }
}

struct SkateRail: View {
    var body: some View {
        VStack(spacing: 0) {
            // Rail
            Rectangle()
                .fill(Color.gray)
                .frame(width: 80, height: 8)
                .cornerRadius(4)
            
            // Supports
            HStack(spacing: 50) {
                Rectangle()
                    .fill(Color.gray.opacity(0.7))
                    .frame(width: 6, height: 35)
                Rectangle()
                    .fill(Color.gray.opacity(0.7))
                    .frame(width: 6, height: 35)
            }
        }
        .offset(y: -10)
    }
}

struct SkateRamp: View {
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Rampa
            Triangle()
                .fill(
                    LinearGradient(
                        colors: [Color.brown.opacity(0.6), Color.brown.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 60, height: 40)
                .rotationEffect(.degrees(-90))
                .offset(x: 30, y: 20)
            
            // Base
            Rectangle()
                .fill(Color.brown.opacity(0.4))
                .frame(width: 70, height: 5)
                .offset(y: 22)
        }
    }
}

#if swift(>=5.9)
import SwiftUI
#endif

#if canImport(SwiftUI)
@available(iOS 17.0, *)
#Preview(traits: .landscapeLeft) {
    ContentView()
        .previewDevice("iPad Pro (13-inch) (M5)")
        .previewInterfaceOrientation(.landscapeLeft)
}

struct GameView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            GameView(onExit: {})
                .previewLayout(.fixed(width: 1024, height: 768))
        }
    }
}
#endif
