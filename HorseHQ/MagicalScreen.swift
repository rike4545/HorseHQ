import SwiftUI

// MARK: - Theme

enum MagicVisualStyle: Equatable {
    case trunk
    case cosmic
}

struct MagicTheme: Equatable {
    var accent: Color
    var glow: Color
    var bgTop: Color
    var bgBottom: Color
    var auroraA: Color
    var auroraB: Color
    var visualStyle: MagicVisualStyle = .trunk

    static let magicalDark = MagicTheme(
        accent: Color(red: 0.86, green: 0.69, blue: 0.35),
        glow:   Color(red: 0.72, green: 0.56, blue: 0.28),
        bgTop:  Color(red: 0.17, green: 0.11, blue: 0.06),
        bgBottom: Color(red: 0.36, green: 0.23, blue: 0.14),
        auroraA: Color(red: 0.38, green: 0.41, blue: 0.25),
        auroraB: Color(red: 0.56, green: 0.37, blue: 0.22),
        visualStyle: .trunk
    )
}

private struct MagicThemeKey: EnvironmentKey {
    static let defaultValue: MagicTheme = .magicalDark
}

extension EnvironmentValues {
    var magicTheme: MagicTheme {
        get { self[MagicThemeKey.self] }
        set { self[MagicThemeKey.self] = newValue }
    }
}

// MARK: - Background

private struct MagicalBackground: View {
    @Environment(\.magicTheme) private var T
    @AppStorage("ui.readability.reduceBackgroundEffects") private var reduceBackgroundEffects = false
    @AppStorage("ui.readability.highContrastCards") private var highContrastCards = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [T.bgTop, T.bgBottom], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            if !reduceBackgroundEffects {
                ZStack {
                    RadialGradient(colors: [T.auroraA.opacity(0.65), .clear],
                                   center: .topLeading, startRadius: 24, endRadius: 520)
                    RadialGradient(colors: [T.auroraB.opacity(0.55), .clear],
                                   center: .bottomTrailing, startRadius: 24, endRadius: 560)
                }
                .opacity(0.42)
                .blendMode(.plusLighter)
                .ignoresSafeArea()
            }

            if T.visualStyle == .cosmic {
                ZStack {
                    StarfieldBackground()
                        .opacity(reduceBackgroundEffects ? 0.34 : 0.65)

                    _CosmicSparkleLayer(
                        reduceEffects: reduceBackgroundEffects,
                        highContrast: highContrastCards
                    )
                    .opacity(reduceBackgroundEffects ? 0.55 : 0.92)
                }
                .ignoresSafeArea()
            } else {
                _TrunkTextureLayer(
                    reduceEffects: reduceBackgroundEffects,
                    highContrast: highContrastCards
                )
                    .opacity(reduceBackgroundEffects ? 0.55 : (highContrastCards ? 0.75 : 0.95))
                    .ignoresSafeArea()
            }

            LinearGradient(
                colors: [
                    Color.black.opacity(T.visualStyle == .cosmic ? 0.12 : 0.22),
                    .clear,
                    Color.black.opacity(T.visualStyle == .cosmic ? 0.18 : 0.28)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        }
        .accessibilityHidden(true)
    }
}

private struct _TrunkTextureLayer: View {
    let reduceEffects: Bool
    let highContrast: Bool

    var body: some View {
        Canvas { context, size in
            let grainStep: CGFloat = reduceEffects ? 26 : 18
            let grainOpacity: CGFloat = highContrast ? 0.12 : 0.08
            let grainCount = Int(size.height / grainStep)

            for i in 0..<grainCount {
                let y = CGFloat(i) * grainStep
                var grain = Path()
                grain.move(to: CGPoint(x: 0, y: y))
                grain.addLine(to: CGPoint(x: size.width, y: y))
                context.stroke(
                    grain,
                    with: .color(Color(red: 0.96, green: 0.88, blue: 0.74).opacity(grainOpacity)),
                    lineWidth: 1
                )
            }

            let stitchY = size.height * 0.72
            var stitchPath = Path()
            stitchPath.move(to: CGPoint(x: 18, y: stitchY))
            stitchPath.addLine(to: CGPoint(x: size.width - 18, y: stitchY))
            context.stroke(
                stitchPath,
                with: .color(Color(red: 0.81, green: 0.69, blue: 0.45).opacity(highContrast ? 0.38 : 0.28)),
                style: StrokeStyle(lineWidth: 1.3, lineCap: .round, dash: [8, 6])
            )

            for x in stride(from: CGFloat(26), through: size.width - 26, by: 50) {
                let rivetRect = CGRect(x: x - 2.1, y: stitchY - 2.1, width: 4.2, height: 4.2)
                context.fill(
                    Path(ellipseIn: rivetRect),
                    with: .color(Color(red: 0.90, green: 0.77, blue: 0.46).opacity(highContrast ? 0.58 : 0.42))
                )
            }

            let dustCount = reduceEffects ? 45 : 95
            for i in 0..<dustCount {
                var rng = _SeededGenerator(seed: UInt64(i &* 7919 &+ 12345))
                let x = CGFloat.random(in: 0...size.width, using: &rng)
                let y = CGFloat.random(in: 0...size.height, using: &rng)
                let r = CGFloat.random(in: 0.8...1.9, using: &rng)
                let a = CGFloat.random(in: 0.05...0.14, using: &rng)
                let rect = CGRect(x: x, y: y, width: r, height: r)
                context.fill(
                    Path(ellipseIn: rect),
                    with: .color(Color(red: 0.96, green: 0.87, blue: 0.72).opacity(a))
                )
            }
        }
        .allowsHitTesting(false)
    }
}

private struct _CosmicSparkleLayer: View {
    let reduceEffects: Bool
    let highContrast: Bool

    var body: some View {
        Canvas { context, size in
            let starCount = reduceEffects ? 70 : 130
            for i in 0..<starCount {
                var rng = _SeededGenerator(seed: UInt64(i &* 6151 &+ 17041))
                let x = CGFloat.random(in: 0...size.width, using: &rng)
                let y = CGFloat.random(in: 0...size.height, using: &rng)
                let r = CGFloat.random(in: 0.8...2.1, using: &rng)
                let alpha = CGFloat.random(in: highContrast ? 0.16...0.34 : 0.10...0.26, using: &rng)
                context.fill(
                    Path(ellipseIn: CGRect(x: x, y: y, width: r, height: r)),
                    with: .color(Color.white.opacity(alpha))
                )
            }

            let sparkleCount = reduceEffects ? 7 : 14
            for i in 0..<sparkleCount {
                var rng = _SeededGenerator(seed: UInt64(i &* 9091 &+ 777))
                let cx = CGFloat.random(in: 20...(size.width - 20), using: &rng)
                let cy = CGFloat.random(in: 20...(size.height - 20), using: &rng)
                let len = CGFloat.random(in: 7...16, using: &rng)
                let color = i.isMultiple(of: 2)
                    ? Color(red: 0.89, green: 0.79, blue: 1.0).opacity(highContrast ? 0.62 : 0.44)
                    : Color(red: 1.0, green: 0.67, blue: 0.86).opacity(highContrast ? 0.56 : 0.40)

                var vertical = Path()
                vertical.move(to: CGPoint(x: cx, y: cy - len))
                vertical.addLine(to: CGPoint(x: cx, y: cy + len))
                context.stroke(vertical, with: .color(color), lineWidth: 1.2)

                var horizontal = Path()
                horizontal.move(to: CGPoint(x: cx - len, y: cy))
                horizontal.addLine(to: CGPoint(x: cx + len, y: cy))
                context.stroke(horizontal, with: .color(color), lineWidth: 1.2)
            }
        }
        .allowsHitTesting(false)
    }
}

private struct _SeededGenerator: RandomNumberGenerator {
    var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 0xDEADBEEF : seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

// MARK: - Core wrappers used throughout the app

struct MagicalScreen<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }

    var body: some View {
        ZStack {
            MagicalBackground()
            content
        }
    }
}

struct GlassCard<Content: View>: View {
    @Environment(\.magicTheme) private var T
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("ui.readability.highContrastCards") private var highContrastCards = false
    var padding: CGFloat = 14
    let content: Content

    init(padding: CGFloat = 14, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(cardFillStyle, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color(red: 0.95, green: 0.87, blue: 0.71).opacity(highContrastCards ? 0.46 : 0.30),
                                T.glow.opacity(highContrastCards ? 0.44 : 0.28),
                                Color.black.opacity(highContrastCards ? 0.20 : 0.10)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: highContrastCards ? 1.8 : 1.2
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .inset(by: 6)
                    .stroke(
                        T.accent.opacity(highContrastCards ? 0.28 : 0.20),
                        style: StrokeStyle(lineWidth: highContrastCards ? 1.2 : 0.8, lineCap: .round, dash: [7, 5])
                    )
            )
            .shadow(
                color: Color.black.opacity(highContrastCards ? 0.32 : (colorScheme == .dark ? 0.24 : 0.14)),
                radius: colorScheme == .dark ? 18 : 14,
                x: 0,
                y: 8
            )
            .shadow(color: T.glow.opacity(highContrastCards ? 0.22 : (colorScheme == .dark ? 0.15 : 0.09)), radius: 10, x: 0, y: 3)
    }

    private var cardFillStyle: AnyShapeStyle {
        if highContrastCards {
            if colorScheme == .light {
                return AnyShapeStyle(
                    LinearGradient(
                        colors: [Color.white.opacity(0.96), Color(red: 0.93, green: 0.92, blue: 0.90).opacity(0.94)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            }
            return AnyShapeStyle(
                LinearGradient(
                    colors: [T.bgBottom.opacity(0.86), T.bgTop.opacity(0.90)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
        if colorScheme == .light {
            return AnyShapeStyle(
                LinearGradient(
                    colors: [Color.white.opacity(0.86), Color(red: 0.95, green: 0.94, blue: 0.92).opacity(0.78)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
        return AnyShapeStyle(
            LinearGradient(
                colors: [Color.black.opacity(0.20), Color.white.opacity(0.04)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
}

struct StatusPill: View {
    @Environment(\.magicTheme) private var T
    let text: String
    let style: Style
    enum Style { case normal, dueSoon, overdue, done }

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(background, in: Capsule())
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.18), lineWidth: 1))
    }

    private var background: some ShapeStyle {
        switch style {
        case .normal: return AnyShapeStyle(.thinMaterial)
        case .dueSoon: return AnyShapeStyle(T.accent.opacity(0.22))
        case .overdue: return AnyShapeStyle(Color(red: 1.0, green: 0.35, blue: 0.65).opacity(0.22))
        case .done: return AnyShapeStyle(Color.white.opacity(0.10))
        }
    }
}

struct PlannerMetricTile: View {
    @Environment(\.magicTheme) private var T
    let title: String
    let value: String
    let systemImage: String
    var accent: Color?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(tileAccent)
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            Text(value)
                .font(.title2.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(tileAccent.opacity(0.13), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }

    private var tileAccent: Color {
        accent ?? T.accent
    }
}

struct ScreenSectionHeader: View {
    let title: String
    var subtitle: String?
    var systemImage: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 0)
        }
        .textCase(nil)
        .padding(.horizontal, 2)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Convenience modifiers referenced by your views

extension View {
    func magicalListStyle() -> some View {
        self.scrollContentBackground(.hidden)
            .listStyle(.insetGrouped)
    }

    func magicalToolbar() -> some View {
        self.toolbarBackground(.hidden, for: .navigationBar)
            .toolbarBackground(.regularMaterial, for: .tabBar)
    }
}
