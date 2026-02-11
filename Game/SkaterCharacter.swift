//
//  SkaterCharacter.swift
//  PlaygroundTemplate
//
//  Created by Lorran on 09/02/26.
//
import SwiftUI

struct SkaterCharacter: View {
    @State private var isWaving = false
    @State private var skateRotation: Double = 0
    @State private var jumpOffset: CGFloat = 0
    var body: some View {
        
        ZStack {
                        
                            // Sombra
                            RoundedRectangle(cornerRadius: 40)
                                .fill(Color.black.opacity(0.25))
                                .frame(width: 170, height: 22)
                                .offset(y: jumpOffset + 88)
                                .blur(radius: 6)
            
                            // Deck (shape principal)
                            RoundedRectangle(cornerRadius: 40)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(.darkGray), .black],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 170, height: 22)
                                .rotationEffect(.degrees(skateRotation))
                                .offset(y: jumpOffset + 80)
            
                            // Grip tape (lixa)
                            RoundedRectangle(cornerRadius: 40)
                                .stroke(Color.white.opacity(0.08), lineWidth: 1)
                                .frame(width: 170, height: 22)
                                .rotationEffect(.degrees(skateRotation))
                                .offset(y: jumpOffset + 80)
            
                            // Trucks
                            HStack(spacing: 100) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.gray.opacity(0.8))
                                    .frame(width: 28, height: 5)
            
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.gray.opacity(0.8))
                                    .frame(width: 28, height: 5)
                            }
                            .rotationEffect(.degrees(skateRotation))
                            .offset(y: jumpOffset + 90)
            
                            // Rodas
                            HStack(spacing: 120) {
                                Circle()
                                    .fill(Color.gray)
                                    .frame(width: 18, height: 18)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.black.opacity(0.4), lineWidth: 2)
                                    )
            
                                Circle()
                                    .fill(Color.gray)
                                    .frame(width: 18, height: 18)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.black.opacity(0.4), lineWidth: 2)
                                    )
                            }
                            .rotationEffect(.degrees(skateRotation))
                            .offset(y: jumpOffset + 98)
            
            
                        // Personagem
                        VStack(spacing: 5) {
            
                            // Cabeça
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [.orange, .pink],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 42, height: 42)
                                .overlay(
                                    // Cabelo
                                    ZStack {
                                        Circle()
                                            .fill(Color.black)
                                            .frame(width: 46, height: 30)
                                            .offset(y: -12)
            
                                        // Rabo de cavalo
                                        Capsule()
                                            .fill(Color.black)
                                            .frame(width: 12, height: 36)
                                            .offset(x: -26, y: -8)
                                            .rotationEffect(.degrees(-25))
                                    }
                                )
                                .offset(y: -70)
            
                            // Tronco
                            RoundedRectangle(cornerRadius: 10)
                                .fill(
                                    LinearGradient(
                                        colors: [.purple, .indigo],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 34, height: 52)
                                .offset(y: -25)
            
                            // Braços
                            HStack(spacing: 38) {
                                Capsule()
                                    .fill(Color.purple)
                                    .frame(width: 10, height: 38)
                                    .rotationEffect(.degrees(-30))
            
                                Capsule()
                                    .fill(Color.purple)
                                    .frame(width: 10, height: 38)
                                    .rotationEffect(.degrees(30))
                            }
                            .offset(y: -25)
            
                            // Pernas
                            HStack(spacing: 14) {
                                Capsule()
                                    .fill(Color.blue)
                                    .frame(width: 12, height: 46)
                                    .rotationEffect(.degrees(8))
            
                                Capsule()
                                    .fill(Color.blue)
                                    .frame(width: 12, height: 46)
                                    .rotationEffect(.degrees(-12))
                            }
                            .offset(y: 25)
            
                            // Tênis
                            HStack(spacing: 22) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.white)
                                    .frame(width: 18, height: 8)
            
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.white)
                                    .frame(width: 18, height: 8)
                            }
                            .offset(y: 48)
                        }
                    }
                    .onAppear {
                        withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                            isWaving = true
                        }
                    }
            
            
            Image("skater")
            
        }
    }
