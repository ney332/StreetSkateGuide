//
//  File.swift
//  spriteGame
//
//  Created by Lorran on 19/02/26.
//
import SwiftUI
import SpriteKit

struct IntroScreenView: View {
    let onStart: () -> Void
    @State private var pulse       = false
    @State private var skateSlide  = false
    @State private var showContent = false
    @State private var glitch      = false

    var body: some View {
        ZStack {
            // Sky gradient
            LinearGradient(colors: [
                Color(red: 0.06, green: 0.06, blue: 0.14),
                Color(red: 0.10, green: 0.06, blue: 0.22),
                Color(red: 0.05, green: 0.05, blue: 0.10)
            ], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()

            // Animated grid floor
            IntroGrid()

            // Stars
            ForEach(0..<40, id: \.self) { i in
                Circle()
                    .fill(.white.opacity(Double.random(in: 0.2...0.8)))
                    .frame(width: CGFloat.random(in: 1...3))
                    .position(
                        x: CGFloat.random(in: 0...UIScreen.main.bounds.width),
                        y: CGFloat.random(in: 0...UIScreen.main.bounds.height * 0.6)
                    )
            }

            // Neon city silhouette
            CitySilhouette()

            VStack(spacing: 0) {
                Spacer()

                // TITLE
                VStack(spacing: 6) {
                    Text("PIXEL")
                        .font(.system(size: 72, weight: .black, design: .monospaced))
                        .foregroundStyle(Color(red: 0, green: 1, blue: 0.8))
                        .shadow(color: Color(red: 0, green: 1, blue: 0.8), radius: pulse ? 30 : 10)
                        .scaleEffect(glitch ? 1.01 : 1)
                        .offset(x: glitch ? 3 : 0)

                    Text("SKATER")
                        .font(.system(size: 72, weight: .black, design: .monospaced))
                        .foregroundStyle(Color(red: 1, green: 0.24, blue: 0.55))
                        .shadow(color: Color(red: 1, green: 0.24, blue: 0.55), radius: pulse ? 30 : 10)
                        .offset(x: glitch ? -3 : 0)
                }
                .opacity(showContent ? 1 : 0)
                .offset(y: showContent ? 0 : -40)

                Text("— SIDE RUNNER —")
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .kerning(8)
                    .foregroundStyle(.white.opacity(0.4))
                    .padding(.top, 8)
                    .opacity(showContent ? 1 : 0)

                Spacer().frame(height: 40)

                // Animated skater preview
                PixelSkaterPreview(slide: skateSlide)
                    .frame(height: 80)
                    .opacity(showContent ? 1 : 0)

                Spacer().frame(height: 50)

                // START BUTTON
                Button(action: onStart) {
                    HStack(spacing: 14) {
                        Image(systemName: "play.fill")
                            .font(.system(size: 20))
                        Text("TAP TO SKATE")
                            .font(.system(size: 20, weight: .bold, design: .monospaced))
                            .kerning(3)
                    }
                    .foregroundStyle(Color(red: 0.06, green: 0.06, blue: 0.14))
                    .padding(.horizontal, 50)
                    .padding(.vertical, 18)
                    .background(
                        Capsule()
                            .fill(Color(red: 0, green: 1, blue: 0.8))
                            .shadow(color: Color(red: 0, green: 1, blue: 0.8).opacity(pulse ? 1 : 0.4),
                                    radius: pulse ? 28 : 8)
                    )
                    .scaleEffect(pulse ? 1.04 : 1.0)
                }
                .opacity(showContent ? 1 : 0)
                .offset(y: showContent ? 0 : 30)

                Spacer()

                // Tips
                HStack(spacing: 30) {
                    TipBadge(icon: "hand.tap.fill",      label: "TAP TO JUMP")
                    TipBadge(icon: "flame.fill",          label: "CHAIN COMBOS")
                    TipBadge(icon: "heart.fill",          label: "3 LIVES")
                    TipBadge(icon: "clock.fill",           label: "60 SECONDS")
                }
                .opacity(showContent ? 0.7 : 0)
                .padding(.bottom, 30)
            }
            .padding(.horizontal, 40)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.2)) { showContent = true }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) { pulse = true }
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) { skateSlide = true }
            // Glitch effect
            Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { _ in
                withAnimation(.linear(duration: 0.08)) { glitch = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                    withAnimation(.linear(duration: 0.08)) { glitch = false }
                }
            }
        }
    }
}
