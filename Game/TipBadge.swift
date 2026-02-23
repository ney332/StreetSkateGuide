//
//  TipBadge.swift
//  spriteGame
//
//  Created by Lorran on 19/02/26.
//
import SwiftUI
import SpriteKit

struct TipBadge: View {
    let icon: String
    let label: String
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(Color(red: 0, green: 1, blue: 0.8))
            Text(label)
                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                .kerning(2)
                .foregroundStyle(.white.opacity(0.6))
        }
    }
}
