import SwiftUI
import Combine

// MARK: - Template ID
enum TemplateID: String, CaseIterable, Codable {
    case classicNeon   = "classic_neon"
    case corridor      = "corridor"
    case terminal      = "terminal"
    case synthwave     = "synthwave"
    case arctic        = "arctic"
    case inferno       = "inferno"
    case ghost         = "ghost"
    case pulse         = "pulse"
    case matrix        = "matrix"
    case neonRouge     = "neon_rouge"
    case void          = "void"
    case storm         = "storm"

    var displayName: String {
        switch self {
        case .classicNeon: return "Classic Neon"
        case .corridor:    return "Corridor"
        case .terminal:    return "Terminal"
        case .synthwave:   return "Synthwave"
        case .arctic:      return "Arctic"
        case .inferno:     return "Inferno"
        case .ghost:       return "Ghost"
        case .pulse:       return "Pulse"
        case .matrix:      return "Matrix"
        case .neonRouge:   return "Neon Rouge"
        case .void:        return "Void"
        case .storm:       return "Storm"
        }
    }

    var emoji: String {
        switch self {
        case .classicNeon: return "🔵"
        case .corridor:    return "⬛"
        case .terminal:    return "💚"
        case .synthwave:   return "🟣"
        case .arctic:      return "🧊"
        case .inferno:     return "🔥"
        case .ghost:       return "👻"
        case .pulse:       return "💓"
        case .matrix:      return "🟩"
        case .neonRouge:   return "🌸"
        case .void:        return "🌌"
        case .storm:       return "⚡"
        }
    }

    var isPro: Bool {
        switch self {
        case .classicNeon, .corridor, .terminal: return false
        default: return true
        }
    }
}

// MARK: - Template Definition
struct TemplateDefinition {
    let id: TemplateID
    let glowColor: Color
    let glowColor2: Color?           // second gradient color if any
    let digitFaceColor: Color
    let backgroundColor: Color
    let backgroundStyle: BackgroundStyle
    let cardBackgroundColor: Color
    let cardOpacity: Double
    let cardCornerRadius: CGFloat
    let cardBorderEnabled: Bool
    let cardBorderWidth: CGFloat
    let font: ClockFont
    let fontSize: CGFloat
    let glowIntensity: Double
    let glowSpread: Double
    let glowPulse: Bool
    let glowOnFlipOnly: Bool
    let glowFollowsSeconds: Bool
    let showScanlines: Bool
    let showGrid: Bool
    let showParticles: Bool
    let showCardReflection: Bool
    let showSplitLine: Bool
    let digitSpacing: CGFloat
    let flipSpeed: Double
    let flipDirection: FlipDirection
    let flipRipple: Bool
    let backgroundOpacity: Double
    let extraEffect: TemplateExtraEffect

    enum BackgroundStyle: String, Codable {
        case pureBlack
        case color
        case transparent
        case gradient
    }

    enum TemplateExtraEffect: String, Codable {
        case none
        case corridorLines
        case heatShimmer
        case matrixRain
        case lightning
        case frostedGlass
        case emberParticles
    }
}

// MARK: - All Templates
enum TemplateLibrary {
    static let all: [TemplateID: TemplateDefinition] = [
        .classicNeon: TemplateDefinition(
            id: .classicNeon,
            glowColor: Color(hue: 0.5, saturation: 1.0, brightness: 1.0),       // cyan
            glowColor2: nil,
            digitFaceColor: .white,
            backgroundColor: .black,
            backgroundStyle: .pureBlack,
            cardBackgroundColor: Color(white: 0.08),
            cardOpacity: 1.0,
            cardCornerRadius: 8,
            cardBorderEnabled: false,
            cardBorderWidth: 1,
            font: .digital,
            fontSize: 72,
            glowIntensity: 0.75,
            glowSpread: 0.6,
            glowPulse: false,
            glowOnFlipOnly: false,
            glowFollowsSeconds: false,
            showScanlines: false,
            showGrid: false,
            showParticles: false,
            showCardReflection: false,
            showSplitLine: true,
            digitSpacing: 8,
            flipSpeed: 0.4,
            flipDirection: .topDown,
            flipRipple: false,
            backgroundOpacity: 1.0,
            extraEffect: .none
        ),

        .corridor: TemplateDefinition(
            id: .corridor,
            glowColor: Color(hue: 0.58, saturation: 0.9, brightness: 1.0),      // electric blue
            glowColor2: nil,
            digitFaceColor: .white,
            backgroundColor: Color(white: 0.04),
            backgroundStyle: .pureBlack,
            cardBackgroundColor: Color(white: 0.06),
            cardOpacity: 0.9,
            cardCornerRadius: 4,
            cardBorderEnabled: false,
            cardBorderWidth: 1,
            font: .lcd,
            fontSize: 68,
            glowIntensity: 0.8,
            glowSpread: 0.5,
            glowPulse: false,
            glowOnFlipOnly: false,
            glowFollowsSeconds: false,
            showScanlines: false,
            showGrid: false,
            showParticles: false,
            showCardReflection: false,
            showSplitLine: true,
            digitSpacing: 6,
            flipSpeed: 0.35,
            flipDirection: .topDown,
            flipRipple: false,
            backgroundOpacity: 1.0,
            extraEffect: .corridorLines
        ),

        .terminal: TemplateDefinition(
            id: .terminal,
            glowColor: Color(hue: 0.33, saturation: 1.0, brightness: 0.9),      // green
            glowColor2: nil,
            digitFaceColor: Color(hue: 0.33, saturation: 0.8, brightness: 1.0),
            backgroundColor: Color(red: 0.02, green: 0.05, blue: 0.02),
            backgroundStyle: .color,
            cardBackgroundColor: Color(red: 0.04, green: 0.09, blue: 0.04),
            cardOpacity: 1.0,
            cardCornerRadius: 2,
            cardBorderEnabled: true,
            cardBorderWidth: 1,
            font: .mono,
            fontSize: 70,
            glowIntensity: 0.7,
            glowSpread: 0.4,
            glowPulse: false,
            glowOnFlipOnly: false,
            glowFollowsSeconds: false,
            showScanlines: true,
            showGrid: false,
            showParticles: false,
            showCardReflection: false,
            showSplitLine: true,
            digitSpacing: 6,
            flipSpeed: 0.3,
            flipDirection: .topDown,
            flipRipple: false,
            backgroundOpacity: 1.0,
            extraEffect: .none
        ),

        .synthwave: TemplateDefinition(
            id: .synthwave,
            glowColor: Color(hue: 0.78, saturation: 1.0, brightness: 1.0),      // purple
            glowColor2: Color(hue: 0.92, saturation: 1.0, brightness: 1.0),     // hot pink
            digitFaceColor: .white,
            backgroundColor: Color(red: 0.05, green: 0.0, blue: 0.12),
            backgroundStyle: .gradient,
            cardBackgroundColor: Color(red: 0.08, green: 0.02, blue: 0.15),
            cardOpacity: 0.95,
            cardCornerRadius: 6,
            cardBorderEnabled: true,
            cardBorderWidth: 1,
            font: .futura,
            fontSize: 72,
            glowIntensity: 0.9,
            glowSpread: 0.7,
            glowPulse: true,
            glowOnFlipOnly: false,
            glowFollowsSeconds: false,
            showScanlines: false,
            showGrid: true,
            showParticles: false,
            showCardReflection: true,
            showSplitLine: true,
            digitSpacing: 10,
            flipSpeed: 0.4,
            flipDirection: .topDown,
            flipRipple: true,
            backgroundOpacity: 1.0,
            extraEffect: .none
        ),

        .arctic: TemplateDefinition(
            id: .arctic,
            glowColor: Color(hue: 0.55, saturation: 0.6, brightness: 1.0),      // ice blue
            glowColor2: nil,
            digitFaceColor: Color(white: 0.95),
            backgroundColor: Color(hue: 0.55, saturation: 0.05, brightness: 0.98),
            backgroundStyle: .color,
            cardBackgroundColor: Color(white: 1.0),
            cardOpacity: 0.7,
            cardCornerRadius: 12,
            cardBorderEnabled: true,
            cardBorderWidth: 1,
            font: .rounded,
            fontSize: 70,
            glowIntensity: 0.5,
            glowSpread: 0.5,
            glowPulse: false,
            glowOnFlipOnly: false,
            glowFollowsSeconds: false,
            showScanlines: false,
            showGrid: false,
            showParticles: false,
            showCardReflection: true,
            showSplitLine: false,
            digitSpacing: 8,
            flipSpeed: 0.45,
            flipDirection: .topDown,
            flipRipple: false,
            backgroundOpacity: 1.0,
            extraEffect: .frostedGlass
        ),

        .inferno: TemplateDefinition(
            id: .inferno,
            glowColor: Color(hue: 0.07, saturation: 1.0, brightness: 1.0),      // orange
            glowColor2: Color(hue: 0.0, saturation: 1.0, brightness: 0.9),      // red
            digitFaceColor: Color(hue: 0.1, saturation: 0.3, brightness: 1.0),
            backgroundColor: Color(red: 0.08, green: 0.02, blue: 0.0),
            backgroundStyle: .color,
            cardBackgroundColor: Color(red: 0.12, green: 0.04, blue: 0.0),
            cardOpacity: 1.0,
            cardCornerRadius: 4,
            cardBorderEnabled: false,
            cardBorderWidth: 1,
            font: .sharp,
            fontSize: 72,
            glowIntensity: 1.0,
            glowSpread: 0.8,
            glowPulse: true,
            glowOnFlipOnly: false,
            glowFollowsSeconds: false,
            showScanlines: false,
            showGrid: false,
            showParticles: true,
            showCardReflection: false,
            showSplitLine: true,
            digitSpacing: 8,
            flipSpeed: 0.3,
            flipDirection: .topDown,
            flipRipple: true,
            backgroundOpacity: 1.0,
            extraEffect: .emberParticles
        ),

        .ghost: TemplateDefinition(
            id: .ghost,
            glowColor: Color(white: 0.9),
            glowColor2: nil,
            digitFaceColor: Color(white: 0.85),
            backgroundColor: .black,
            backgroundStyle: .pureBlack,
            cardBackgroundColor: Color(white: 0.05),
            cardOpacity: 0.8,
            cardCornerRadius: 6,
            cardBorderEnabled: false,
            cardBorderWidth: 0,
            font: .minimal,
            fontSize: 70,
            glowIntensity: 0.15,
            glowSpread: 0.3,
            glowPulse: false,
            glowOnFlipOnly: false,
            glowFollowsSeconds: false,
            showScanlines: false,
            showGrid: false,
            showParticles: false,
            showCardReflection: false,
            showSplitLine: false,
            digitSpacing: 8,
            flipSpeed: 0.5,
            flipDirection: .topDown,
            flipRipple: false,
            backgroundOpacity: 1.0,
            extraEffect: .none
        ),

        .pulse: TemplateDefinition(
            id: .pulse,
            glowColor: Color(hue: 0.62, saturation: 0.9, brightness: 1.0),      // violet-blue
            glowColor2: nil,
            digitFaceColor: .white,
            backgroundColor: Color(white: 0.03),
            backgroundStyle: .pureBlack,
            cardBackgroundColor: Color(white: 0.06),
            cardOpacity: 1.0,
            cardCornerRadius: 8,
            cardBorderEnabled: false,
            cardBorderWidth: 0,
            font: .digital,
            fontSize: 72,
            glowIntensity: 0.8,
            glowSpread: 0.6,
            glowPulse: true,
            glowOnFlipOnly: false,
            glowFollowsSeconds: false,
            showScanlines: false,
            showGrid: false,
            showParticles: false,
            showCardReflection: false,
            showSplitLine: true,
            digitSpacing: 8,
            flipSpeed: 0.4,
            flipDirection: .topDown,
            flipRipple: true,
            backgroundOpacity: 1.0,
            extraEffect: .none
        ),

        .matrix: TemplateDefinition(
            id: .matrix,
            glowColor: Color(hue: 0.35, saturation: 1.0, brightness: 0.8),      // matrix green
            glowColor2: nil,
            digitFaceColor: Color(hue: 0.35, saturation: 0.5, brightness: 1.0),
            backgroundColor: Color(red: 0.0, green: 0.03, blue: 0.0),
            backgroundStyle: .color,
            cardBackgroundColor: Color(red: 0.0, green: 0.06, blue: 0.0),
            cardOpacity: 0.85,
            cardCornerRadius: 0,
            cardBorderEnabled: false,
            cardBorderWidth: 0,
            font: .mono,
            fontSize: 70,
            glowIntensity: 0.75,
            glowSpread: 0.5,
            glowPulse: false,
            glowOnFlipOnly: false,
            glowFollowsSeconds: false,
            showScanlines: false,
            showGrid: false,
            showParticles: false,
            showCardReflection: false,
            showSplitLine: true,
            digitSpacing: 6,
            flipSpeed: 0.25,
            flipDirection: .topDown,
            flipRipple: false,
            backgroundOpacity: 1.0,
            extraEffect: .matrixRain
        ),

        .neonRouge: TemplateDefinition(
            id: .neonRouge,
            glowColor: Color(hue: 0.92, saturation: 1.0, brightness: 1.0),      // hot pink
            glowColor2: nil,
            digitFaceColor: Color(hue: 0.94, saturation: 0.3, brightness: 1.0),
            backgroundColor: Color(red: 0.06, green: 0.0, blue: 0.04),
            backgroundStyle: .pureBlack,
            cardBackgroundColor: Color(red: 0.1, green: 0.02, blue: 0.07),
            cardOpacity: 1.0,
            cardCornerRadius: 10,
            cardBorderEnabled: true,
            cardBorderWidth: 1,
            font: .serif,
            fontSize: 72,
            glowIntensity: 0.85,
            glowSpread: 0.65,
            glowPulse: false,
            glowOnFlipOnly: false,
            glowFollowsSeconds: false,
            showScanlines: false,
            showGrid: false,
            showParticles: false,
            showCardReflection: true,
            showSplitLine: true,
            digitSpacing: 10,
            flipSpeed: 0.45,
            flipDirection: .topDown,
            flipRipple: true,
            backgroundOpacity: 1.0,
            extraEffect: .none
        ),

        .void: TemplateDefinition(
            id: .void,
            glowColor: Color(hue: 0.7, saturation: 0.8, brightness: 1.0),       // purple
            glowColor2: nil,
            digitFaceColor: .white,
            backgroundColor: .clear,
            backgroundStyle: .transparent,
            cardBackgroundColor: Color(white: 0.0),
            cardOpacity: 0.0,
            cardCornerRadius: 8,
            cardBorderEnabled: false,
            cardBorderWidth: 0,
            font: .digital,
            fontSize: 72,
            glowIntensity: 0.9,
            glowSpread: 0.7,
            glowPulse: false,
            glowOnFlipOnly: false,
            glowFollowsSeconds: false,
            showScanlines: false,
            showGrid: false,
            showParticles: false,
            showCardReflection: false,
            showSplitLine: false,
            digitSpacing: 8,
            flipSpeed: 0.4,
            flipDirection: .topDown,
            flipRipple: false,
            backgroundOpacity: 0.0,
            extraEffect: .none
        ),

        .storm: TemplateDefinition(
            id: .storm,
            glowColor: Color(hue: 0.58, saturation: 0.5, brightness: 1.0),      // electric blue-white
            glowColor2: Color(white: 1.0),
            digitFaceColor: .white,
            backgroundColor: Color(red: 0.02, green: 0.04, blue: 0.08),
            backgroundStyle: .color,
            cardBackgroundColor: Color(red: 0.04, green: 0.07, blue: 0.14),
            cardOpacity: 1.0,
            cardCornerRadius: 4,
            cardBorderEnabled: true,
            cardBorderWidth: 1,
            font: .sharp,
            fontSize: 72,
            glowIntensity: 1.0,
            glowSpread: 0.75,
            glowPulse: false,
            glowOnFlipOnly: false,
            glowFollowsSeconds: false,
            showScanlines: false,
            showGrid: false,
            showParticles: false,
            showCardReflection: false,
            showSplitLine: true,
            digitSpacing: 8,
            flipSpeed: 0.25,
            flipDirection: .topDown,
            flipRipple: true,
            backgroundOpacity: 1.0,
            extraEffect: .lightning
        )
    ]

    static func definition(for id: TemplateID) -> TemplateDefinition {
        all[id] ?? all[.classicNeon]!
    }
}

// MARK: - Corridor Lines Overlay
struct CorridorLinesOverlay: View {
    let color: Color
    let glowIntensity: Double
    let glowSpread: Double

    var body: some View {
        GeometryReader { geo in
            VStack {
                Rectangle()
                    .fill(color)
                    .frame(height: 2)
                    .neonGlow(color: color, intensity: glowIntensity, spread: glowSpread)
                Spacer()
                Rectangle()
                    .fill(color)
                    .frame(height: 2)
                    .neonGlow(color: color, intensity: glowIntensity, spread: glowSpread)
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Matrix Rain View
struct MatrixRainView: View {
    let color: Color
    @State private var columns: [MatrixColumn] = []
    let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    struct MatrixColumn: Identifiable {
        let id = UUID()
        var x: CGFloat
        var chars: [String]
        var headY: CGFloat
        var speed: CGFloat
        var opacity: Double
    }

    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                for col in columns {
                    for (i, ch) in col.chars.enumerated() {
                        let y = col.headY - CGFloat(i) * 18
                        if y < 0 || y > size.height { continue }
                        let fade = 1.0 - Double(i) / Double(col.chars.count)
                        context.draw(
                            Text(ch)
                                .font(.system(size: 14, weight: .bold, design: .monospaced))
                                .foregroundColor(color.opacity(fade * col.opacity * 0.7)),
                            at: CGPoint(x: col.x, y: y)
                        )
                    }
                }
            }
            .onAppear { spawnColumns(width: geo.size.width, height: geo.size.height) }
            .onReceive(timer) { _ in updateColumns(width: geo.size.width, height: geo.size.height) }
        }
        .allowsHitTesting(false)
    }

    private let matrixChars = "ｦｧｨｩｪｫｬｭｮｯｰｱｲｳｴｵｶｷｸｹｺｻｼｽｾｿﾀﾁﾂﾃﾄﾅﾆﾇﾈﾉﾊﾋﾌﾍﾎﾏﾐﾑﾒﾓﾔﾕﾖﾗﾘﾙﾚﾛﾜﾝ0123456789"

    private func randomChar() -> String {
        String(matrixChars.randomElement()!)
    }

    private func spawnColumns(width: CGFloat, height: CGFloat) {
        let count = Int(width / 18)
        columns = (0..<count).map { i in
            MatrixColumn(
                x: CGFloat(i) * 18 + 9,
                chars: (0..<Int.random(in: 8...20)).map { _ in randomChar() },
                headY: CGFloat.random(in: -height...0),
                speed: CGFloat.random(in: 2...6),
                opacity: Double.random(in: 0.4...1.0)
            )
        }
    }

    private func updateColumns(width: CGFloat, height: CGFloat) {
        for i in columns.indices {
            columns[i].headY += columns[i].speed
            // Randomly mutate a character
            if !columns[i].chars.isEmpty {
                let idx = Int.random(in: 0..<columns[i].chars.count)
                columns[i].chars[idx] = randomChar()
            }
            if columns[i].headY > height + CGFloat(columns[i].chars.count) * 18 {
                columns[i].headY = CGFloat.random(in: -200...(-50))
                columns[i].chars = (0..<Int.random(in: 8...20)).map { _ in randomChar() }
                columns[i].opacity = Double.random(in: 0.4...1.0)
            }
        }
    }
}
