import SwiftUI
import Combine

// MARK: - LivePreviewTab
struct LivePreviewTab: View {
    @ObservedObject var settings: CustomizationModel
    @ObservedObject var purchaseManager = PurchaseManager.shared

    @State private var showCustomizationDrawer = false
    @State private var showPaywall = false
    @State private var selectedCarouselTemplate: TemplateID = .classicNeon

    var body: some View {
        ZStack {
            // Background
            ClockBackground(settings: settings)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar
                HStack {
                    Text("NEON FLIP")
                        .font(.system(size: 14, weight: .black, design: .monospaced))
                        .foregroundColor(settings.glowColor.opacity(0.7))
                        .neonGlow(color: settings.glowColor, intensity: 0.4, spread: 0.3)

                    Spacer()

                    if !purchaseManager.isPro {
                        Button {
                            showPaywall = true
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "crown.fill")
                                Text("PRO")
                                    .font(.system(size: 11, weight: .heavy, design: .monospaced))
                            }
                            .foregroundColor(.black)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(
                                Capsule().fill(Color(hue: 0.78, saturation: 1.0, brightness: 1.0))
                            )
                            .neonGlow(color: Color(hue: 0.78, saturation: 1.0, brightness: 1.0), intensity: 0.6, spread: 0.4)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)

                Spacer()

                // Main clock
                VStack(spacing: 16) {
                    FlipClockView(settings: settings)
                    TimeInfoBar(settings: settings, date: Date())
                }

                Spacer()

                // Template carousel
                TemplateCarousel(
                    settings: settings,
                    selectedTemplate: $selectedCarouselTemplate,
                    onSelect: { id in
                        if id.isPro && !purchaseManager.isPro {
                            showPaywall = true
                        } else {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                settings.activeTemplate = id
                                selectedCarouselTemplate = id
                            }
                            HapticManager.shared.templateSelected()
                        }
                    }
                )
                .padding(.bottom, 8)

                // Customize button
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        showCustomizationDrawer = true
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "slider.horizontal.3")
                        Text("Customize")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundColor(settings.glowColor)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(settings.glowColor.opacity(0.12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .strokeBorder(settings.glowColor.opacity(0.3), lineWidth: 1)
                            )
                    )
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 20)

                // Save to widget button
                Button {
                    settings.save()
                    HapticManager.shared.confirm()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "square.and.arrow.down")
                        Text("Save to Widget")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(settings.glowColor)
                            .neonGlow(color: settings.glowColor, intensity: 0.6, spread: 0.4)
                    )
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 30)
            }

            // Extra template effects overlay
            TemplateEffectOverlay(settings: settings)
                .ignoresSafeArea()
                .allowsHitTesting(false)
        }
        .sheet(isPresented: $showCustomizationDrawer) {
            CustomizationDrawer(settings: settings)
        }
        .sheet(isPresented: $showPaywall) {
            NeonPaywallView()
        }
        .preferredColorScheme(.dark)
        .onAppear {
            selectedCarouselTemplate = settings.activeTemplate
        }
    }
}

// MARK: - Clock Background
struct ClockBackground: View {
    @ObservedObject var settings: CustomizationModel

    var body: some View {
        ZStack {
            switch settings.backgroundStyle {
            case .pureBlack:
                Color.black

            case .color:
                settings.backgroundColor.opacity(settings.backgroundOpacity)

            case .transparent:
                Color.clear

            case .gradient:
                LinearGradient(
                    colors: [
                        settings.backgroundColor,
                        settings.glowColor2 ?? settings.backgroundColor.opacity(0.3)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .opacity(settings.backgroundOpacity)
            }

            // Optional overlays
            if settings.showGrid {
                GridLinesBackground(color: settings.glowColor, spacing: 40)
            }
            if settings.showParticles {
                ParticleSystemView(color: settings.glowColor)
            }
            if settings.showScanlines {
                ScanlineOverlay(opacity: 0.06)
            }
        }
    }
}

// MARK: - Template Effect Overlay
struct TemplateEffectOverlay: View {
    @ObservedObject var settings: CustomizationModel

    var body: some View {
        switch settings.extraEffect {
        case .corridorLines:
            CorridorLinesOverlay(
                color: settings.glowColor,
                glowIntensity: settings.glowIntensity,
                glowSpread: settings.glowSpread
            )
            .padding(.vertical, 80)

        case .matrixRain:
            MatrixRainView(color: settings.glowColor)
                .opacity(0.35)

        case .emberParticles:
            ParticleSystemView(color: settings.glowColor)

        case .lightning:
            EmptyView() // Handled per-digit in FlipDigitView

        case .heatShimmer:
            HeatShimmerView()
                .opacity(0.08)

        case .frostedGlass, .none:
            EmptyView()
        }
    }
}

// MARK: - Heat Shimmer
struct HeatShimmerView: View {
    @State private var phase: CGFloat = 0
    let timer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                let amplitude: CGFloat = 3
                let frequency: CGFloat = 0.03
                for y in stride(from: 0, to: Int(size.height), by: 4) {
                    let offsetX = amplitude * sin(CGFloat(y) * frequency + phase)
                    let rect = CGRect(x: offsetX, y: CGFloat(y), width: size.width, height: 4)
                    context.fill(Path(rect), with: .color(Color.orange.opacity(0.04)))
                }
            }
        }
        .onReceive(timer) { _ in
            phase += 0.08
        }
    }
}

// MARK: - Template Carousel
struct TemplateCarousel: View {
    @ObservedObject var settings: CustomizationModel
    @Binding var selectedTemplate: TemplateID
    let onSelect: (TemplateID) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("TEMPLATES")
                .font(.system(size: 11, weight: .heavy, design: .monospaced))
                .foregroundColor(settings.glowColor.opacity(0.5))
                .padding(.horizontal, 24)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(TemplateID.allCases, id: \.self) { id in
                        TemplateCarouselCard(
                            templateID: id,
                            isSelected: selectedTemplate == id,
                            isPro: id.isPro,
                            hasProAccess: PurchaseManager.shared.isPro
                        )
                        .onTapGesture { onSelect(id) }
                    }
                }
                .padding(.horizontal, 24)
            }
        }
    }
}

// MARK: - Template Carousel Card
struct TemplateCarouselCard: View {
    let templateID: TemplateID
    let isSelected: Bool
    let isPro: Bool
    let hasProAccess: Bool

    private var def: TemplateDefinition { TemplateLibrary.definition(for: templateID) }
    private var locked: Bool { isPro && !hasProAccess }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(def.cardBackgroundColor.opacity(def.cardOpacity))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(
                            isSelected ? def.glowColor : def.glowColor.opacity(0.2),
                            lineWidth: isSelected ? 2 : 1
                        )
                )
                .if(isSelected) { view in
                    view.neonGlow(color: def.glowColor, intensity: 0.7, spread: 0.5)
                }

            VStack(spacing: 6) {
                // Mini clock preview
                MiniClockPreview(templateID: templateID)
                    .frame(height: 30)

                Text(templateID.displayName)
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundColor(def.glowColor.opacity(0.8))
                    .lineLimit(1)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)

            if locked {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.black.opacity(0.6))
                    Image(systemName: "lock.fill")
                        .foregroundColor(Color(hue: 0.78, saturation: 1.0, brightness: 1.0))
                        .font(.system(size: 16))
                }
            }
        }
        .frame(width: 90, height: 70)
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - Mini Clock Preview (static, no animation)
struct MiniClockPreview: View {
    let templateID: TemplateID
    private var def: TemplateDefinition { TemplateLibrary.definition(for: templateID) }

    var body: some View {
        HStack(spacing: 2) {
            ForEach(["1", "2", ":", "3", "4"], id: \.self) { char in
                Text(char)
                    .font(def.font.swiftUIFont(size: 16))
                    .foregroundColor(def.digitFaceColor)
                    .neonGlow(color: def.glowColor, intensity: def.glowIntensity * 0.6, spread: def.glowSpread * 0.5)
            }
        }
    }
}

// MARK: - Customization Drawer (slides up from bottom)
struct CustomizationDrawer: View {
    @ObservedObject var settings: CustomizationModel
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            ZStack {
                Color(white: 0.05).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        // Live mini preview
                        ZStack {
                            ClockBackground(settings: settings)
                            FlipClockView(settings: settings)
                                .scaleEffect(0.5)
                        }
                        .frame(height: 120)
                        .cornerRadius(16)
                        .padding()

                        // Sections
                        CustomizationColorsSection(settings: settings)
                        CustomizationFontSection(settings: settings)
                        CustomizationBackgroundSection(settings: settings)
                        CustomizationCardSection(settings: settings)
                        CustomizationGlowSection(settings: settings)
                        CustomizationTimeSection(settings: settings)
                        CustomizationAnimationSection(settings: settings)

                        // Reset
                        Button {
                            settings.applyTemplate(settings.activeTemplate)
                            HapticManager.shared.settingChanged()
                        } label: {
                            Label("Reset to Template Defaults", systemImage: "arrow.counterclockwise")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(settings.glowColor)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(settings.glowColor.opacity(0.1))
                                )
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Customize")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        settings.save()
                        dismiss()
                    }
                    .foregroundColor(settings.glowColor)
                    .fontWeight(.semibold)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - View if extension
extension View {
    @ViewBuilder
    func `if`<T: View>(_ condition: Bool, transform: (Self) -> T) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}
