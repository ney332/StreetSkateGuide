//
//  CitySilhouette.swift
//  spriteGame
//
//  Created by Lorran on 19/02/26.
//
import SwiftUI
import SpriteKit

struct CitySilhouette: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let floorY = h * 0.72
            Canvas { ctx, size in
                // Building silhouettes
                let buildings: [(CGFloat, CGFloat, CGFloat)] = [
                    (0, 200, 60), (80, 180, 50), (160, 220, 70), (250, 160, 45),
                    (310, 240, 55), (400, 170, 40), (460, 210, 65), (550, 190, 50),
                    (620, 250, 75), (710, 180, 45), (780, 220, 60), (860, 200, 50),
                    (920, 170, 55), (990, 230, 65), (1060, 190, 50)
                ]
                for (x, h2, width) in buildings {
                    var rect = Path()
                    rect.addRect(CGRect(x: x, y: floorY - h2, width: width, height: h2))
                    ctx.fill(rect, with: .color(Color(red: 0.08, green: 0.05, blue: 0.15)))
                    // Window glow dots
                    for row in 0..<Int(h2 / 20) {
                        for col in 0..<Int(width / 15) {
                            if Bool.random() {
                                let wx = x + CGFloat(col) * 15 + 5
                                let wy = floorY - h2 + CGFloat(row) * 20 + 5
                                var dot = Path()
                                dot.addRect(CGRect(x: wx, y: wy, width: 4, height: 4))
                                let yellow = Color(red: 1, green: 0.9, blue: 0.4).opacity(0.5)
                                ctx.fill(dot, with: .color(yellow))
                            }
                        }
                    }
                }
                // Neon ground line
                var line = Path()
                line.move(to: CGPoint(x: 0, y: floorY))
                line.addLine(to: CGPoint(x: w, y: floorY))
                ctx.stroke(line, with: .color(Color(red: 0, green: 1, blue: 0.8).opacity(0.3)),
                           style: StrokeStyle(lineWidth: 2))
            }
        }
        .ignoresSafeArea()
    }
}
