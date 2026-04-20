//
//  StarfieldBackground.swift
//  HorseHQ
//
//  Created by Bryan on 1/5/26.
//


import SwiftUI

struct StarfieldBackground: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0/30.0)) { _ in
            Canvas { context, size in
                let starCount = 110
                for i in 0..<starCount {
                    var rng = SeededGenerator(seed: UInt64(i * 7919))
                    let x = CGFloat.random(in: 0...size.width, using: &rng)
                    let y = CGFloat.random(in: 0...size.height, using: &rng)
                    let r = CGFloat.random(in: 0.6...1.8, using: &rng)
                    let a = CGFloat.random(in: 0.08...0.22, using: &rng)

                    let rect = CGRect(x: x, y: y, width: r, height: r)
                    context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(a)))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// Deterministic randomness so stars don’t “jump”
private struct SeededGenerator: RandomNumberGenerator {
    var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 0xdeadbeef : seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}
