//
//  PixelGrid.swift
//  spriteGame
//
//  Created by Lorran on 19/02/26.
//

import SwiftUI
import SpriteKit
struct PixelGrid: View {
    let pixels:    [String]
    let onColor:   Color
    let offColor:  Color
    let pixelSize: CGFloat

    var body: some View {
        VStack(spacing: 1) {
            ForEach(Array(pixels.enumerated()), id: \.offset) { _, row in
                HStack(spacing: 1) {
                    ForEach(Array(row.enumerated()), id: \.offset) { _, ch in
                        Rectangle()
                            .fill(ch == "X" ? onColor : offColor)
                            .frame(width: pixelSize, height: pixelSize)
                    }
                }
            }
        }
    }
}
