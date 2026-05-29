import SwiftUI
import Combine

// MARK: - NeonGlowModifier
/// Multi-layer neon glow effect built from three overlapping shadow layers.
/// Layer 1 — outermost, large blur, low opacity
/// Layer 2 — middle, medium blur, medium opacity
/// Layer 3 — inner, tight blur, high opacity
struct NeonGlowModifier: ViewModifier {
    let color: Color
    let intensity: Double  // 0.0 – 1.0+, can exceed 1 for extra blaze
    let spread: Double     // 0.0 – 1.0

    private var clampedIntensity: Double { max(0, min(intensity, 2.0)) }
    private var clampedSpread: Double { max(0.1, min(spread, 1.0)) }

    // Radii scale with spread
    private var outerRadius: CGFloat { CGFloat(20 + clampedSpread * 30) }
    private var middleRadius: CGFloat { CGFloat(10 + clampedSpread * 15) }
    private var innerRadius: CGFloat  { CGFloat(3  + clampedSpread * 5)  }

    // Opacity scales with intensity
    private var outerOpacity: Double  { 0.25 * clampedIntensity }
    private var middleOpacity: Double { 0.50 * clampedIntensity }
    private var innerOpacity: Double  { 0.85 * clampedIntensity }

    func body(content: Content) -> some View {
        content
            // Layer 1 — outermost wide glow
            .shadow(color: color.opacity(outerOpacity),  radius: outerRadius,  x: 0, y: 0)
            .shadow(color: color.opacity(outerOpacity),  radius: outerRadius,  x: 0, y: 0)
            // Layer 2 — mid glow
            .shadow(color: color.opacity(middleOpacity), radius: middleRadius, x: 0, y: 0)
            .shadow(color: color.opacity(middleOpacity), radius: middleRadius, x: 0, y: 0)
            // Layer 3 — tight inner glow
            .shadow(color: color.opacity(innerOpacity),  radius: innerRadius,  x: 0, y: 0)
            .shadow(color: color.opacity(innerOpacity),  radius: innerRadius,  x: 0, y: 0)
    }
}

// MARK: - Pulsing Neon Glow Modifier
struct PulsingNeonGlowModifier: ViewModifier {
    let color: Color
    let baseIntensity: Double
    let spread: Double
    @State private var pulse = false

    func body(content: Content) -> some View {
        content
            .modifier(NeonGlowModifier(
                color: color,
                intensity: pulse ? baseIntensity * 1.4 : baseIntensity * 0.7,
                spread: spread
            ))
            .onAppear {
                withAnimation(
                    Animation.easeInOut(duration: 1.8).repeatForever(autoreverses: true)
                ) {
                    pulse = true
                }
            }
    }
}

// MARK: - Flip Ripple Glow Modifier
struct FlipRippleGlowModifier: ViewModifier {
    let color: Color
    let intensity: Double
    let spread: Double
    let triggered: Bool

    @State private var ripple = false

    func body(content: Content) -> some View {
        content
            .modifier(NeonGlowModifier(
                color: color,
                intensity: ripple ? intensity * 2.0 : intensity,
                spread: ripple ? spread * 1.5 : spread
            ))
            .onChange(of: triggered) { newVal in
                guard newVal else { return }
                withAnimation(.easeOut(duration: 0.15)) { ripple = true }
                withAnimation(.easeIn(duration: 0.25).delay(0.15)) { ripple = false }
            }
    }
}

// MARK: - Spectrum Shift Modifier (glow color follows seconds)
struct SpectrumShiftModifier: ViewModifier {
    let intensity: Double
    let spread: Double
    @State private var hue: Double = 0

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    func body(content: Content) -> some View {
        content
            .modifier(NeonGlowModifier(
                color: Color(hue: hue, saturation: 1.0, brightness: 1.0),
                intensity: intensity,
                spread: spread
            ))
            .onReceive(timer) { _ in
                let seconds = Calendar.current.component(.second, from: Date())
                withAnimation(.linear(duration: 1)) {
                    hue = Double(seconds) / 60.0
                }
            }
    }
}

// MARK: - View Extension
extension View {
    /// Standard neon glow — always visible
    func neonGlow(color: Color, intensity: Double, spread: Double) -> some View {
        self.modifier(NeonGlowModifier(color: color, intensity: intensity, spread: spread))
    }

    /// Pulsing neon glow — breathes even when not flipping
    func pulsingNeonGlow(color: Color, intensity: Double, spread: Double) -> some View {
        self.modifier(PulsingNeonGlowModifier(color: color, baseIntensity: intensity, spread: spread))
    }

    /// Ripple spike on flip
    func flipRippleGlow(color: Color, intensity: Double, spread: Double, triggered: Bool) -> some View {
        self.modifier(FlipRippleGlowModifier(color: color, intensity: intensity, spread: spread, triggered: triggered))
    }

    /// Spectrum shift — color follows seconds
    func spectrumShiftGlow(intensity: Double, spread: Double) -> some View {
        self.modifier(SpectrumShiftModifier(intensity: intensity, spread: spread))
    }

    /// Applies the correct glow based on CustomizationModel flags
    func adaptiveGlow(settings: CustomizationModel, flipping: Bool = false) -> some View {
        Group {
            if settings.glowFollowsSeconds {
                self.spectrumShiftGlow(intensity: settings.glowIntensity, spread: settings.glowSpread)
            } else if settings.glowPulse {
                self.pulsingNeonGlow(color: settings.glowColor, intensity: settings.glowIntensity, spread: settings.glowSpread)
            } else if settings.glowOnFlipOnly {
                self.neonGlow(
                    color: settings.glowColor,
                    intensity: flipping ? settings.glowIntensity : 0.05,
                    spread: settings.glowSpread
                )
            } else {
                self.neonGlow(color: settings.glowColor, intensity: settings.glowIntensity, spread: settings.glowSpread)
            }
        }
    }
}

// MARK: - ScanlineOverlay
struct ScanlineOverlay: View {
    var opacity: Double = 0.08

    var body: some View {
        GeometryReader { geo in
            Path { path in
                var y: CGFloat = 0
                while y < geo.size.height {
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: geo.size.width, y: y))
                    y += 4
                }
            }
            .stroke(Color.black.opacity(opacity), lineWidth: 2)
        }
        .allowsHitTesting(false)
    }
}

// MARK: - GridLinesBackground
struct GridLinesBackground: View {
    let color: Color
    let spacing: CGFloat

    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                var x: CGFloat = 0
                while x < size.width {
                    let path = Path { p in
                        p.move(to: CGPoint(x: x, y: 0))
                        p.addLine(to: CGPoint(x: x, y: size.height))
                    }
                    context.stroke(path, with: .color(color.opacity(0.15)), lineWidth: 0.5)
                    x += spacing
                }
                var y: CGFloat = 0
                while y < size.height {
                    let path = Path { p in
                        p.move(to: CGPoint(x: 0, y: y))
                        p.addLine(to: CGPoint(x: size.width, y: y))
                    }
                    context.stroke(path, with: .color(color.opacity(0.15)), lineWidth: 0.5)
                    y += spacing
                }
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Neon Particle System
struct NeonParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var opacity: Double
    var speed: Double
    var color: Color
}

struct ParticleSystemView: View {
    let color: Color
    @State private var particles: [NeonParticle] = []
    let timer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { p in
                    Circle()
                        .fill(p.color)
                        .frame(width: p.size, height: p.size)
                        .position(x: p.x, y: p.y)
                        .opacity(p.opacity)
                        .blur(radius: p.size * 0.8)
                }
            }
            .onAppear {
                spawnParticles(in: geo.size)
            }
            .onReceive(timer) { _ in
                updateParticles(in: geo.size)
            }
        }
        .allowsHitTesting(false)
    }

    private func spawnParticles(in size: CGSize) {
        particles = (0..<30).map { _ in
            NeonParticle(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height),
                size: CGFloat.random(in: 2...6),
                opacity: Double.random(in: 0.1...0.6),
                speed: Double.random(in: 0.2...1.0),
                color: color
            )
        }
    }

    private func updateParticles(in size: CGSize) {
        for i in particles.indices {
            particles[i].y -= CGFloat(particles[i].speed)
            particles[i].opacity -= 0.005
            if particles[i].y < 0 || particles[i].opacity <= 0 {
                particles[i] = NeonParticle(
                    x: CGFloat.random(in: 0...size.width),
                    y: size.height + 10,
                    size: CGFloat.random(in: 2...6),
                    opacity: Double.random(in: 0.3...0.7),
                    speed: Double.random(in: 0.2...1.0),
                    color: color
                )
            }
        }
    }
}

// MARK: - Lightning Crack Effect
struct LightningCrackView: View {
    let color: Color
    let triggered: Bool
    @State private var showing = false
    @State private var points: [CGPoint] = []

    var body: some View {
        GeometryReader { geo in
            if showing {
                Path { path in
                    guard points.count > 1 else { return }
                    path.move(to: points[0])
                    for pt in points.dropFirst() {
                        path.addLine(to: pt)
                    }
                }
                .stroke(color, lineWidth: 1.5)
                .neonGlow(color: color, intensity: 1.5, spread: 0.3)
                .opacity(showing ? 1 : 0)
                .animation(.easeOut(duration: 0.3), value: showing)
            }
        }
        .onChange(of: triggered) { newVal in
            guard newVal else { return }
            generateCrack()
            showing = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                showing = false
            }
        }
        .allowsHitTesting(false)
    }

    private func generateCrack() {
        var pts: [CGPoint] = []
        var x: CGFloat = CGFloat.random(in: 50...250)
        var y: CGFloat = 0
        pts.append(CGPoint(x: x, y: y))
        while y < 120 {
            x += CGFloat.random(in: -20...20)
            y += CGFloat.random(in: 8...20)
            pts.append(CGPoint(x: x, y: y))
        }
        points = pts
    }
}
