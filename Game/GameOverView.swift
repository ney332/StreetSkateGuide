//
//  GameOverView.swift
//  spriteGame
//
//  Created by Lorran on 19/02/26.
//
import SwiftUI
import SpriteKit

struct GameOverView: View {
    let score:     Int
    let onRestart: () -> Void
    let onExit:    () -> Void
    @State private var appear  = false
    @State private var pulse   = false

    var grade: String {
        switch score {
        case 0..<200:   return "F"
        case 200..<400: return "C"
        case 400..<700: return "B"
        case 700..<1000:return "A"
        default:        return "S"
        }
    }

    var gradeColor: Color {
        switch grade {
        case "S": return Color(red: 1, green: 0.85, blue: 0)
        case "A": return Color(red: 0, green: 1, blue: 0.8)
        case "B": return Color(red: 0.4, green: 0.6, blue: 1)
        case "C": return Color(red: 1, green: 0.5, blue: 0)
        default:  return Color(red: 1, green: 0.24, blue: 0.55)
        }
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.75).ignoresSafeArea()

            VStack(spacing: 24) {
                Text("GAME OVER")
                    .font(.system(size: 52, weight: .black, design: .monospaced))
                    .foregroundStyle(Color(red: 1, green: 0.24, blue: 0.55))
                    .shadow(color: Color(red: 1, green: 0.24, blue: 0.55).opacity(0.8), radius: 20)
                    .scaleEffect(appear ? 1 : 0.7)

                // Grade
                Text(grade)
                    .font(.system(size: 90, weight: .black, design: .monospaced))
                    .foregroundStyle(gradeColor)
                    .shadow(color: gradeColor.opacity(pulse ? 1 : 0.5), radius: pulse ? 30 : 10)
                    .scaleEffect(appear ? 1 : 0.5)

                Text("SCORE: \(score)")
                    .font(.system(size: 28, weight: .bold, design: .monospaced))
                    .foregroundStyle(.white)
                    .opacity(appear ? 1 : 0)

                HStack(spacing: 20) {
                    Button(action: onRestart) {
                        HStack(spacing: 10) {
                            Image(systemName: "arrow.clockwise")
                            Text("RETRY")
                        }
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundStyle(Color(red: 0.06, green: 0.06, blue: 0.14))
                        .padding(.horizontal, 36)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(Color(red: 0, green: 1, blue: 0.8))
                                .shadow(color: Color(red: 0, green: 1, blue: 0.8).opacity(0.5), radius: 12)
                        )
                    }

                    Button(action: onExit) {
                        HStack(spacing: 10) {
                            Image(systemName: "house.fill")
                            Text("MENU")
                        }
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 36)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(.white.opacity(0.12))
                                .overlay(Capsule().strokeBorder(.white.opacity(0.3), lineWidth: 1))
                        )
                    }
                }
                .opacity(appear ? 1 : 0)
            }
            .padding(48)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 28)
                            .strokeBorder(Color(red: 1, green: 0.24, blue: 0.55).opacity(0.4), lineWidth: 1.5)
                    )
            )
        }
        .onAppear {
            withAnimation(.spring(duration: 0.6).delay(0.1)) { appear = true }
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true).delay(0.4)) {
                pulse = true
            }
        }
    }
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
