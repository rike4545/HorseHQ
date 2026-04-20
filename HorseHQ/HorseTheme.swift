//
//  HorseTheme.swift
//  HorseHQ
//
//  Created by Bryan on 1/5/26.
//


import SwiftUI

protocol HorseTheme {
    var background: LinearGradient { get }
    var accent: Color { get }
    var cardFill: AnyShapeStyle { get }
    var glow: Color { get }
}

struct MagicalDarkTheme: HorseTheme {
    var background: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.04, green: 0.04, blue: 0.08),
                Color(red: 0.12, green: 0.06, blue: 0.20)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    var accent: Color { Color(red: 0.55, green: 0.75, blue: 1.0) } // moonstone
    var cardFill: AnyShapeStyle { AnyShapeStyle(.ultraThinMaterial) }
    var glow: Color { Color(red: 0.78, green: 0.62, blue: 1.0) }
}

private struct ThemeKey: EnvironmentKey {
    static let defaultValue: any HorseTheme = MagicalDarkTheme()
}

extension EnvironmentValues {
    var horseTheme: any HorseTheme {
        get { self[ThemeKey.self] }
        set { self[ThemeKey.self] = newValue }
    }
}
