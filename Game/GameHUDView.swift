//
//  GameHUDView.swift
//  spriteGame
//
//  Created by Lorran on 19/02/26.
//
import SwiftUI
import SpriteKit


struct GameHUDView: View {
    @ObservedObject var gameState: GameStateModel
    let onExit: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            // Exit
            Button(action: onExit) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white.opacity(0.7))
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(.white.opacity(0.1)))
            }
            .padding(.leading, 16)

            Spacer()

            // Lives
            HStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { i in
                    Image(systemName: i < gameState.lives ? "heart.fill" : "heart")
                        .font(.system(size: 16))
                        .foregroundStyle(i < gameState.lives
                            ? Color(red: 1, green: 0.24, blue: 0.55)
                            : .white.opacity(0.2))
                }
            }

            Spacer()

            // Score
            VStack(spacing: 1) {
                Text("SCORE")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .kerning(3)
                    .foregroundStyle(.white.opacity(0.4))
                Text("\(gameState.score)")
                    .font(.system(size: 26, weight: .black, design: .monospaced))
                    .foregroundStyle(Color(red: 0, green: 1, blue: 0.8))
                    .shadow(color: Color(red: 0, green: 1, blue: 0.8).opacity(0.6), radius: 8)
                    .contentTransition(.numericText())
                    .animation(.spring(duration: 0.3), value: gameState.score)
            }

            Spacer()

            // Timer ring
            ZStack {
                Circle()
                    .stroke(.white.opacity(0.1), lineWidth: 3)
                    .frame(width: 46, height: 46)
                Circle()
                    .trim(from: 0, to: CGFloat(gameState.timeLeft) / 60)
                    .stroke(
                        gameState.timeLeft > 15
                            ? Color(red: 0, green: 1, blue: 0.8)
                            : Color(red: 1, green: 0.24, blue: 0.55),
                        style: StrokeStyle(lineWidth: 3, lineCap: .round)
                    )
                    .frame(width: 46, height: 46)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: gameState.timeLeft)
                Text("\(gameState.timeLeft)")
                    .font(.system(size: 13, weight: .black, design: .monospaced))
                    .foregroundStyle(.white)
            }

            Spacer()

            // Combo
            VStack(spacing: 1) {
                Text("COMBO")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .kerning(3)
                    .foregroundStyle(.white.opacity(0.4))
                Text("x\(gameState.combo)")
                    .font(.system(size: 26, weight: .black, design: .monospaced))
                    .foregroundStyle(gameState.combo > 1
                        ? Color(red: 1, green: 0.85, blue: 0)
                        : .white.opacity(0.25))
                    .shadow(color: gameState.combo > 1
                        ? Color(red: 1, green: 0.85, blue: 0).opacity(0.6)
                        : .clear, radius: 8)
                    .contentTransition(.numericText())
                    .animation(.spring(duration: 0.25), value: gameState.combo)
            }

            Spacer()

            // Trick pop
            if gameState.showTrick {
                Text(gameState.currentTrick)
                    .font(.system(size: 14, weight: .black, design: .monospaced))
                    .foregroundStyle(Color(red: 1, green: 0.85, blue: 0))
                    .shadow(color: Color(red: 1, green: 0.85, blue: 0).opacity(0.8), radius: 8)
                    .transition(.scale(scale: 0.5).combined(with: .opacity))
                    .padding(.trailing, 16)
            }
        }
        .padding(.vertical, 10)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .opacity(0.85)
        )
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(Color(red: 0, green: 1, blue: 0.8).opacity(0.3)),
            alignment: .bottom
        )
    }
}
