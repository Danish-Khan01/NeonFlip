import SwiftUI

// MARK: - Shared Preview Settings Factory
private func makeSettings(_ templateID: TemplateID = .classicNeon) -> CustomizationModel {
    let m = CustomizationModel()
    m.applyTemplate(templateID)
    return m
}

// MARK: - FlipClockView Previews
struct FlipClockView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            ZStack {
                Color.black
                FlipClockView(settings: makeSettings(.classicNeon))
            }
            .previewDisplayName("Classic Neon")

            ZStack {
                Color(red: 0.02, green: 0.05, blue: 0.02)
                FlipClockView(settings: makeSettings(.terminal))
            }
            .previewDisplayName("Terminal")

            ZStack {
                Color(red: 0.05, green: 0.0, blue: 0.12)
                FlipClockView(settings: makeSettings(.synthwave))
            }
            .previewDisplayName("Synthwave")

            ZStack {
                Color(red: 0.08, green: 0.02, blue: 0.0)
                FlipClockView(settings: makeSettings(.inferno))
            }
            .previewDisplayName("Inferno")
        }
        .previewLayout(.fixed(width: 400, height: 160))
        .preferredColorScheme(.dark)
    }
}

// MARK: - NeonGlow Previews
struct NeonGlowModifier_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color.black
            VStack(spacing: 24) {
                Text("SUBTLE")
                    .font(.system(size: 32, weight: .black, design: .monospaced))
                    .foregroundColor(.white)
                    .neonGlow(color: .cyan, intensity: 0.2, spread: 0.3)
                Text("MEDIUM")
                    .font(.system(size: 32, weight: .black, design: .monospaced))
                    .foregroundColor(.white)
                    .neonGlow(color: .cyan, intensity: 0.7, spread: 0.6)
                Text("BLAZING")
                    .font(.system(size: 32, weight: .black, design: .monospaced))
                    .foregroundColor(.white)
                    .neonGlow(color: .cyan, intensity: 1.5, spread: 1.0)
                Text("PULSE")
                    .font(.system(size: 32, weight: .black, design: .monospaced))
                    .foregroundColor(Color(hue: 0.78, saturation: 1, brightness: 1))
                    .pulsingNeonGlow(color: Color(hue: 0.78, saturation: 1, brightness: 1), intensity: 0.8, spread: 0.6)
            }
        }
        .previewDisplayName("Glow Intensity Levels")
        .previewLayout(.fixed(width: 300, height: 280))
    }
}

// MARK: - ContentView / Tab Bar Previews
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .previewDisplayName("Full App")
    }
}

// MARK: - LivePreviewTab Previews
struct LivePreviewTab_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            LivePreviewTab(settings: makeSettings(.classicNeon))
                .previewDisplayName("Live Preview — Classic Neon")
            LivePreviewTab(settings: makeSettings(.storm))
                .previewDisplayName("Live Preview — Storm")
            LivePreviewTab(settings: makeSettings(.neonRouge))
                .previewDisplayName("Live Preview — Neon Rouge")
        }
    }
}

// MARK: - TemplatesTab Previews
struct TemplatesTab_Previews: PreviewProvider {
    static var previews: some View {
        TemplatesTab(settings: makeSettings())
            .previewDisplayName("Templates Grid")
    }
}

// MARK: - CustomizeTab Previews
struct CustomizeTab_Previews: PreviewProvider {
    static var previews: some View {
        CustomizeTab(settings: makeSettings(.synthwave))
            .previewDisplayName("Customize Tab")
    }
}

// MARK: - WidgetSetupTab Previews
struct WidgetSetupTab_Previews: PreviewProvider {
    static var previews: some View {
        WidgetSetupTab(settings: makeSettings())
            .previewDisplayName("Widget Setup")
    }
}

// MARK: - Paywall Preview
struct NeonPaywallView_Previews: PreviewProvider {
    static var previews: some View {
        NeonPaywallView()
            .previewDisplayName("Paywall")
    }
}

// MARK: - Template Cards Preview
struct TemplateGridCard_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color(white: 0.07)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(TemplateID.allCases.prefix(6), id: \.self) { id in
                    TemplateGridCard(
                        templateID: id,
                        isActive: id == .classicNeon,
                        isFavorite: id == .synthwave,
                        hasProAccess: false,
                        isAnimating: false,
                        onTap: {},
                        onLongPress: {}
                    )
                }
            }
            .padding()
        }
        .previewDisplayName("Template Cards")
        .previewLayout(.fixed(width: 380, height: 400))
    }
}

// MARK: - Widget Entry Previews
struct SmallWidget_Previews: PreviewProvider {
    static let entry = NeonFlipEntry(
        date: Date(),
        hour: 10, minute: 30, second: 45,
        templateID: .classicNeon,
        glowColorComponents: (0, 1, 1),
        digitFaceColorComponents: (1, 1, 1),
        backgroundColorComponents: (0, 0, 0),
        fontName: "digital",
        glowIntensity: 0.75,
        glowSpread: 0.6,
        use24Hour: false,
        showSeconds: true,
        showDate: true,
        showDayOfWeek: true,
        backgroundStyle: "pureBlack",
        backgroundOpacity: 1.0,
        cardOpacity: 1.0,
        cardCornerRadius: 8.0
    )

    static var previews: some View {
        Group {
            SmallWidgetView(entry: entry)
                .previewContext(WidgetPreviewContext(family: .systemSmall))
                .previewDisplayName("Small Widget")

            MediumWidgetView(entry: entry)
                .previewContext(WidgetPreviewContext(family: .systemMedium))
                .previewDisplayName("Medium Widget")

            LargeWidgetView(entry: entry)
                .previewContext(WidgetPreviewContext(family: .systemLarge))
                .previewDisplayName("Large Widget")
        }
    }
}

// MARK: - All Templates Preview (scrollable gallery)
struct AllTemplates_Previews: PreviewProvider {
    static var previews: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 0) {
                ForEach(TemplateID.allCases, id: \.self) { id in
                    let settings = makeSettings(id)
                    ZStack {
                        ClockBackground(settings: settings)
                        VStack {
                            FlipClockView(settings: settings)
                                .padding()
                            Text(id.displayName)
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(settings.glowColor.opacity(0.7))
                        }
                    }
                    .frame(width: 360, height: 200)
                }
            }
        }
        .previewDisplayName("All Templates Gallery")
        .previewLayout(.fixed(width: 360, height: 200))
        .preferredColorScheme(.dark)
    }
}

// MARK: - Corridor Lines Preview
struct CorridorLines_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color(white: 0.04)
            FlipClockView(settings: makeSettings(.corridor))
            CorridorLinesEnhanced(
                color: Color(hue: 0.58, saturation: 0.9, brightness: 1.0),
                glowIntensity: 0.8,
                glowSpread: 0.5
            )
        }
        .frame(width: 400, height: 200)
        .previewDisplayName("Corridor Template")
        .previewLayout(.fixed(width: 400, height: 200))
    }
}

// MARK: - Matrix Rain Preview
struct MatrixRain_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color(red: 0.0, green: 0.03, blue: 0.0)
            MatrixRainView(color: Color(hue: 0.35, saturation: 1.0, brightness: 0.8))
        }
        .frame(width: 400, height: 300)
        .previewDisplayName("Matrix Rain")
        .previewLayout(.fixed(width: 400, height: 300))
    }
}
