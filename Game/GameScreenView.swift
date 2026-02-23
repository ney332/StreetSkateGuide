//
//  GameScreenView.swift
//  spriteGame
//
//  Created by Lorran on 19/02/26.
//
import SwiftUI
import SpriteKit

struct GameScreenView: View {
    let onExit: () -> Void
    @StateObject private var gameState = GameStateModel()

    var scene: SkateScene {
        let s = SkateScene(size: UIScreen.main.bounds.size)
        s.scaleMode     = .resizeFill
        s.gameState     = gameState
        return s
    }

    var body: some View {
        ZStack {
            SpriteView(scene: scene, options: [.allowsTransparency])
                .ignoresSafeArea()
                .onTapGesture { gameState.jumpRequested = true }

            // HUD
            VStack {
                GameHUDView(gameState: gameState, onExit: onExit)
                Spacer()
            }

            // Game Over overlay
            if gameState.isGameOver {
                GameOverView(score: gameState.score,
                             onRestart: { gameState.restartRequested = true },
                             onExit:    onExit)
                .transition(.scale(scale: 0.85).combined(with: .opacity))
            }
        }
    }
}
