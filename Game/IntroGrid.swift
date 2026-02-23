//
//  IntroGrid.swift
//  spriteGame
//
//  Created by Lorran on 19/02/26.
//
import SwiftUI
import SpriteKit

struct IntroGrid: View {
    @State private var offset: CGFloat = 0
    var body: some View {
        Canvas { ctx, size in
            let spacing: CGFloat = 50
            let color = Color(red: 0, green: 1, blue: 0.8).opacity(0.04)
            var path = Path()
            let cols = Int(size.width / spacing) + 2
            let rows = Int(size.height / spacing) + 2
            for c in 0...cols {
                let x = CGFloat(c) * spacing
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
            }
            for r in 0...rows {
                let y = CGFloat(r) * spacing - offset.truncatingRemainder(dividingBy: spacing)
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
            }
            ctx.stroke(path, with: .color(color), lineWidth: 1)

            // Perspective vanishing point lines from bottom
            let vp = CGPoint(x: size.width / 2, y: size.height * 0.7)
            var pPath = Path()
            for i in 0..<8 {
                let x = CGFloat(i) * size.width / 7
                pPath.move(to: CGPoint(x: x, y: size.height))
                pPath.addLine(to: vp)
            }
            ctx.stroke(pPath, with: .color(Color(red: 0, green: 1, blue: 0.8).opacity(0.06)), lineWidth: 1)
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
                offset = 50
            }
        }
    }
}
