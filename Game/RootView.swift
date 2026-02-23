//
//  RootView.swift
//  spriteGame
//
//  Created by Lorran on 19/02/26.
//
import SwiftUI
import SpriteKit

struct RootView: View {
    let onStart: () -> Void
//    let onBack: () -> Void
    @State private var screen: AppScreen = .intro

    enum AppScreen { case intro, game }

    var body: some View {
        ZStack {
            switch screen {
            case .intro:
                IntroScreenView(onStart: {
                    withAnimation(.easeInOut(duration: 0.5)) { screen = .game }
                })
                .transition(.opacity)
            case .game:
                GameScreenView(onExit: {
                    withAnimation(.easeInOut(duration: 0.5)) { screen = .intro }
                })
                .transition(.opacity)
            }
        }
        .ignoresSafeArea()
    }
}
