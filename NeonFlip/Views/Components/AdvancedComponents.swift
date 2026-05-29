import SwiftUI
import Combine

// MARK: - Card Reflection View
struct CardReflectionView: View {
    let digit: Int
    let settings: CustomizationModel

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: settings.cardCornerRadius)
                .fill(settings.cardBackgroundColor.opacity(settings.cardOpacity * 0.3))

            Text("\(digit)")
                .font(settings.selectedFont.swiftUIFont(size: settings.fontSize))
                .foregroundColor(settings.digitFaceColor.opacity(0.25))
                .neonGlow(color: settings.glowColor, intensity: settings.glowIntensity * 0.15, spread: settings.glowSpread)
        }
        .frame(width: settings.digitCardWidth, height: settings.digitCardHeight * 0.5)
        .scaleEffect(x: 1, y: -1)
        .mask(
            LinearGradient(
                colors: [Color.white, Color.clear],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .opacity(0.5)
    }
}

// MARK: - Split Line View
struct SplitLineView: View {
    let settings: CustomizationModel

    var body: some View {
        if settings.showSplitLine {
            Rectangle()
                .fill(Color.black)
                .frame(height: 1.5)
                .frame(width: settings.digitCardWidth)
        }
    }
}

// MARK: - Full Digit Stack
struct FullDigitStack: View {
    let current: Int
    let previous: Int
    let settings: CustomizationModel

    var body: some View {
        VStack(spacing: 2) {
            ZStack {
                FlipDigitView(
                    current: current,
                    previous: previous,
                    settings: settings,
                    didFlip: current != previous
                )
                SplitLineView(settings: settings)
            }
            if settings.showCardReflection {
                CardReflectionView(digit: current, settings: settings)
            }
        }
    }
}

// MARK: - Frosted Glass Digit Card
struct FrostedGlassDigitCard: View {
    let digit: Int
    let settings: CustomizationModel

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: settings.cardCornerRadius)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: settings.cardCornerRadius)
                        .fill(Color.white.opacity(0.15))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: settings.cardCornerRadius)
                        .strokeBorder(Color.white.opacity(0.4), lineWidth: 1)
                )
            Text("\(digit)")
                .font(settings.selectedFont.swiftUIFont(size: settings.fontSize))
                .foregroundColor(settings.digitFaceColor)
                .neonGlow(color: settings.glowColor, intensity: settings.glowIntensity, spread: settings.glowSpread)
        }
        .frame(width: settings.digitCardWidth, height: settings.digitCardHeight)
    }
}

// MARK: - Neon Digit Text
struct NeonDigitText: View {
    let digit: Int
    let settings: CustomizationModel

    var body: some View {
        Text("\(digit)")
            .font(settings.selectedFont.swiftUIFont(size: settings.fontSize))
            .foregroundColor(settings.digitFaceColor)
            .adaptiveGlow(settings: settings)
            .frame(width: settings.digitCardWidth, height: settings.digitCardHeight)
    }
}

// MARK: - Ember Particle View
struct EmberParticleView: View {
    let color: Color
    @State private var embers: [Ember] = []
    let timer = Timer.publish(every: 0.06, on: .main, in: .common).autoconnect()

    struct Ember: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        var size: CGFloat
        var opacity: Double
        var drift: CGFloat
    }

    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                for ember in embers {
                    let rect = CGRect(x: ember.x, y: ember.y, width: ember.size, height: ember.size * 1.5)
                    context.fill(
                        Path(ellipseIn: rect),
                        with: .color(color.opacity(ember.opacity))
                    )
                }
            }
            .onAppear { spawn(size: geo.size) }
            .onReceive(timer) { _ in update(size: geo.size) }
        }
        .allowsHitTesting(false)
    }

    private func spawn(size: CGSize) {
        embers = (0..<40).map { _ in
            Ember(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height),
                size: CGFloat.random(in: 1...4),
                opacity: Double.random(in: 0.2...0.8),
                drift: CGFloat.random(in: -0.5...0.5)
            )
        }
    }

    private func update(size: CGSize) {
        for i in embers.indices {
            embers[i].y -= CGFloat.random(in: 0.5...2)
            embers[i].x += embers[i].drift
            embers[i].opacity -= 0.008
            if embers[i].opacity <= 0 || embers[i].y < 0 {
                embers[i] = Ember(
                    x: CGFloat.random(in: 0...size.width),
                    y: size.height + CGFloat.random(in: 0...30),
                    size: CGFloat.random(in: 1...4),
                    opacity: Double.random(in: 0.4...0.9),
                    drift: CGFloat.random(in: -0.5...0.5)
                )
            }
        }
    }
}

// MARK: - Corridor Lines (Enhanced)
struct CorridorLinesEnhanced: View {
    let color: Color
    let glowIntensity: Double
    let glowSpread: Double
    @State private var scanPosition: CGFloat = 0
    let timer = Timer.publish(every: 0.03, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Top corridor line
                VStack {
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [color.opacity(0.3), color, color.opacity(0.3)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(height: 2)
                        .neonGlow(color: color, intensity: glowIntensity, spread: glowSpread)
                    Spacer()
                }

                // Bottom corridor line
                VStack {
                    Spacer()
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [color.opacity(0.3), color, color.opacity(0.3)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(height: 2)
                        .neonGlow(color: color, intensity: glowIntensity, spread: glowSpread)
                }

                // Scan line
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.clear, color.opacity(0.12), Color.clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: 60, height: geo.size.height * 0.5)
                    .offset(x: scanPosition - geo.size.width * 0.5)
                    .blendMode(.screen)

                // Arrow hints on sides
                HStack {
                    chevronGroup(pointingLeft: true)
                    Spacer()
                    chevronGroup(pointingLeft: false)
                }
                .padding(.horizontal, 12)
            }
            .onReceive(timer) { _ in
                scanPosition += 3
                if scanPosition > geo.size.width + 60 {
                    scanPosition = -60
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func chevronGroup(pointingLeft: Bool) -> some View {
        HStack(spacing: -6) {
            ForEach(0..<3, id: \.self) { i in
                Image(systemName: pointingLeft ? "chevron.left" : "chevron.right")
                    .font(.system(size: 10, weight: .thin))
                    .foregroundColor(color.opacity(0.15 + Double(i) * 0.1))
            }
        }
    }
}
