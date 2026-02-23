//
//  PixelSkaterPreview.swift
//  spriteGame
//
//  Created by Lorran on 19/02/26.
//

import SwiftUI
import SpriteKit
struct PixelSkaterPreview: View {
    var slide: Bool
    @State private var frame = 0
    @State private var wheelAngle: Double = 0

    // Pixel skater frames (8×8 logical pixels, scaled up)
    let frames = [
        "skater3",
        "skater2",
        "skate1",
        "skater3",
        "skater"    ]

    var body: some View {
        HStack(spacing: 20) {
            // Pixel character
            Image(frames[frame])
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 96, height: 96)

            VStack(alignment: .leading, spacing: 6) {
                Text("AUTO-RUN")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .kerning(3)
                    .foregroundStyle(Color(red: 0, green: 1, blue: 0.8))
                Text("TAP → JUMP")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .kerning(3)
                    .foregroundStyle(Color(red: 1, green: 0.24, blue: 0.55))
                Text("DODGE → SCORE")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .kerning(3)
                    .foregroundStyle(.white.opacity(0.5))
            }
        }
//        .onAppear {
//            Timer.scheduledTimer(withTimeInterval: 0.12, repeats: true) { _ in
//                frame = (frame + 1) % frames.count
//                wheelAngle += 30
//            }
//        }
    }
}
