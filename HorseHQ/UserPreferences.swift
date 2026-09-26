import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

enum PreferredAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return NSLocalizedString("System", comment: "Appearance option")
        case .light: return NSLocalizedString("Light", comment: "Appearance option")
        case .dark: return NSLocalizedString("Dark", comment: "Appearance option")
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

enum MagicThemePreset: String, CaseIterable, Identifiable {
    case celestial
    case midnight
    case meadow
    case sunrise

    var id: String { rawValue }

    var title: String {
        switch self {
        case .celestial: return NSLocalizedString("Celestial Horse", comment: "Theme preset")
        case .midnight: return NSLocalizedString("Tack Trunk", comment: "Theme preset")
        case .meadow: return NSLocalizedString("Stable Canvas", comment: "Theme preset")
        case .sunrise: return NSLocalizedString("Arena Dawn", comment: "Theme preset")
        }
    }

    var theme: MagicTheme {
        switch self {
        case .celestial:
            return MagicTheme(
                accent: Color(red: 0.92, green: 0.69, blue: 0.96),
                glow: Color(red: 0.78, green: 0.58, blue: 0.97),
                bgTop: Color(red: 0.11, green: 0.08, blue: 0.33),
                bgBottom: Color(red: 0.64, green: 0.21, blue: 0.62),
                auroraA: Color(red: 0.35, green: 0.59, blue: 1.0),
                auroraB: Color(red: 1.0, green: 0.55, blue: 0.74),
                visualStyle: .cosmic
            )
        case .midnight:
            return .magicalDark
        case .meadow:
            return MagicTheme(
                accent: Color(red: 0.77, green: 0.66, blue: 0.39),
                glow: Color(red: 0.66, green: 0.58, blue: 0.36),
                bgTop: Color(red: 0.11, green: 0.17, blue: 0.12),
                bgBottom: Color(red: 0.22, green: 0.30, blue: 0.22),
                auroraA: Color(red: 0.47, green: 0.42, blue: 0.27),
                auroraB: Color(red: 0.62, green: 0.52, blue: 0.34),
                visualStyle: .trunk
            )
        case .sunrise:
            return MagicTheme(
                accent: Color(red: 0.89, green: 0.61, blue: 0.30),
                glow: Color(red: 0.78, green: 0.46, blue: 0.24),
                bgTop: Color(red: 0.24, green: 0.14, blue: 0.08),
                bgBottom: Color(red: 0.46, green: 0.30, blue: 0.18),
                auroraA: Color(red: 0.72, green: 0.44, blue: 0.25),
                auroraB: Color(red: 0.58, green: 0.38, blue: 0.20),
                visualStyle: .trunk
            )
        }
    }
}

enum AppLocaleRegion: String, CaseIterable, Identifiable {
    case system
    case unitedStates
    case chinaMainland
    case japan
    case taiwan
    case belgium
    case spain

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system:
            return NSLocalizedString("System Default", comment: "Locale region option")
        case .unitedStates:
            return NSLocalizedString("United States", comment: "Locale region option")
        case .chinaMainland:
            return NSLocalizedString("China Mainland", comment: "Locale region option")
        case .japan:
            return NSLocalizedString("Japan", comment: "Locale region option")
        case .taiwan:
            return NSLocalizedString("Taiwan", comment: "Locale region option")
        case .belgium:
            return NSLocalizedString("Belgium", comment: "Locale region option")
        case .spain:
            return NSLocalizedString("Spain", comment: "Locale region option")
        }
    }

    var locale: Locale {
        switch self {
        case .system:
            return .autoupdatingCurrent
        case .unitedStates:
            return Locale(identifier: "en_US")
        case .chinaMainland:
            return Locale(identifier: "zh_Hans_CN")
        case .japan:
            return Locale(identifier: "ja_JP")
        case .taiwan:
            return Locale(identifier: "zh_Hant_TW")
        case .belgium:
            return Locale(identifier: "fr_BE")
        case .spain:
            return Locale(identifier: "es_ES")
        }
    }
}

enum ReadabilityTextSize: String, CaseIterable, Identifiable {
    case system
    case large
    case extraLarge

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system:
            return NSLocalizedString("System", comment: "Text size option")
        case .large:
            return NSLocalizedString("Large", comment: "Text size option")
        case .extraLarge:
            return NSLocalizedString("Extra Large", comment: "Text size option")
        }
    }

    var dynamicTypeSize: DynamicTypeSize? {
        switch self {
        case .system:
            return nil
        case .large:
            return .xLarge
        case .extraLarge:
            return .xxLarge
        }
    }
}

enum AppProfileMode: String, CaseIterable, Identifiable {
    case owner
    case rider
    case trainer

    var id: String { rawValue }

    var title: String {
        switch self {
        case .owner:
            return NSLocalizedString("Owner", comment: "Profile mode option")
        case .rider:
            return NSLocalizedString("Rider", comment: "Profile mode option")
        case .trainer:
            return NSLocalizedString("Trainer/Barn", comment: "Profile mode option")
        }
    }
}

enum ThemeColorSlot: String, CaseIterable, Identifiable {
    case accent
    case glow
    case bgTop
    case bgBottom
    case auroraA
    case auroraB

    var id: String { rawValue }

    var title: String {
        switch self {
        case .accent: return NSLocalizedString("Accent", comment: "Theme color slot")
        case .glow: return NSLocalizedString("Glow", comment: "Theme color slot")
        case .bgTop: return NSLocalizedString("Background top", comment: "Theme color slot")
        case .bgBottom: return NSLocalizedString("Background bottom", comment: "Theme color slot")
        case .auroraA: return NSLocalizedString("Aurora A", comment: "Theme color slot")
        case .auroraB: return NSLocalizedString("Aurora B", comment: "Theme color slot")
        }
    }

    var storageKey: String {
        "appearance.theme.custom.\(rawValue)"
    }

    func fallbackColor(from theme: MagicTheme) -> Color {
        switch self {
        case .accent: return theme.accent
        case .glow: return theme.glow
        case .bgTop: return theme.bgTop
        case .bgBottom: return theme.bgBottom
        case .auroraA: return theme.auroraA
        case .auroraB: return theme.auroraB
        }
    }
}

enum ThemeCustomization {
    static let enabledStorageKey = "appearance.theme.custom.enabled"

    static func resolvedTheme(
        baseTheme: MagicTheme,
        customEnabled: Bool,
        customAccentHex: String,
        customGlowHex: String,
        customBgTopHex: String,
        customBgBottomHex: String,
        customAuroraAHex: String,
        customAuroraBHex: String
    ) -> MagicTheme {
        guard customEnabled else { return baseTheme }
        return MagicTheme(
            accent: color(fromHex: customAccentHex) ?? baseTheme.accent,
            glow: color(fromHex: customGlowHex) ?? baseTheme.glow,
            bgTop: color(fromHex: customBgTopHex) ?? baseTheme.bgTop,
            bgBottom: color(fromHex: customBgBottomHex) ?? baseTheme.bgBottom,
            auroraA: color(fromHex: customAuroraAHex) ?? baseTheme.auroraA,
            auroraB: color(fromHex: customAuroraBHex) ?? baseTheme.auroraB,
            visualStyle: baseTheme.visualStyle
        )
    }

    static func color(fromHex hex: String) -> Color? {
        let cleaned = hex
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
            .uppercased()
        guard cleaned.count == 6 || cleaned.count == 8 else { return nil }
        guard let value = UInt64(cleaned, radix: 16) else { return nil }

        if cleaned.count == 6 {
            let r = Double((value >> 16) & 0xFF) / 255.0
            let g = Double((value >> 8) & 0xFF) / 255.0
            let b = Double(value & 0xFF) / 255.0
            return Color(red: r, green: g, blue: b)
        }

        let r = Double((value >> 24) & 0xFF) / 255.0
        let g = Double((value >> 16) & 0xFF) / 255.0
        let b = Double((value >> 8) & 0xFF) / 255.0
        let a = Double(value & 0xFF) / 255.0
        return Color(red: r, green: g, blue: b, opacity: a)
    }

    static func hexString(from color: Color) -> String? {
        #if canImport(UIKit)
        let uiColor = UIColor(color)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        guard uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return nil }
        return String(
            format: "%02X%02X%02X%02X",
            Int((red * 255).rounded()),
            Int((green * 255).rounded()),
            Int((blue * 255).rounded()),
            Int((alpha * 255).rounded())
        )
        #else
        return nil
        #endif
    }
}

extension PreferredAppearance {
    static func from(storageValue: String) -> PreferredAppearance {
        PreferredAppearance(rawValue: storageValue) ?? .system
    }
}

extension MagicThemePreset {
    static func from(storageValue: String) -> MagicThemePreset {
        MagicThemePreset(rawValue: storageValue) ?? .celestial
    }
}

extension AppLocaleRegion {
    static func from(storageValue: String) -> AppLocaleRegion {
        AppLocaleRegion(rawValue: storageValue) ?? .system
    }
}

extension ReadabilityTextSize {
    static func from(storageValue: String) -> ReadabilityTextSize {
        ReadabilityTextSize(rawValue: storageValue) ?? .system
    }
}

extension AppProfileMode {
    static func from(storageValue: String) -> AppProfileMode {
        AppProfileMode(rawValue: storageValue) ?? .owner
    }
}
