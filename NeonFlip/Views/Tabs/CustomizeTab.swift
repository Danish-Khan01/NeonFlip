import SwiftUI

// MARK: - CustomizeTab
struct CustomizeTab: View {
    @ObservedObject var settings: CustomizationModel
    @ObservedObject var purchaseManager = PurchaseManager.shared

    @State private var showPaywall = false
    @State private var showSaveTemplateDialog = false
    @State private var showShareSheet = false
    @State private var newTemplateName = ""
    @State private var exportCode = ""
    @State private var importCode = ""
    @State private var importError = false

    var body: some View {
        ZStack {
            Color(white: 0.05).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    // Live mini preview
                    ZStack {
                        ClockBackground(settings: settings)
                        TemplateEffectOverlay(settings: settings)
                        VStack {
                            FlipClockView(settings: settings)
                            TimeInfoBar(settings: settings, date: Date())
                        }
                        .scaleEffect(0.5)
                    }
                    .frame(height: 130)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .strokeBorder(settings.glowColor.opacity(0.3), lineWidth: 1)
                    )
                    .padding()

                    Group {
                        CustomizationColorsSection(settings: settings)
                        CustomizationFontSection(settings: settings)
                        CustomizationBackgroundSection(settings: settings)
                        CustomizationCardSection(settings: settings)
                        CustomizationGlowSection(settings: settings)
                        CustomizationTimeSection(settings: settings)
                        CustomizationAnimationSection(settings: settings)
                    }

                    // Actions
                    VStack(spacing: 12) {
                        neonButton(label: "Reset to Template Defaults", icon: "arrow.counterclockwise") {
                            settings.applyTemplate(settings.activeTemplate)
                        }

                        neonButton(label: "Save as New Template", icon: "plus.circle") {
                            if purchaseManager.isPro {
                                showSaveTemplateDialog = true
                            } else {
                                showPaywall = true
                            }
                        }

                        neonButton(label: "Export Settings Code", icon: "square.and.arrow.up") {
                            exportCode = settings.exportSettingsCode()
                            showShareSheet = true
                        }

                        neonButton(label: "Import Settings Code", icon: "square.and.arrow.down") {
                            importCode = ""
                            importError = false
                        }
                    }
                    .padding()
                    .padding(.bottom, 40)
                }
            }
        }
        .sheet(isPresented: $showPaywall) { NeonPaywallView() }
        .alert("Save as Template", isPresented: $showSaveTemplateDialog) {
            TextField("Template name", text: $newTemplateName)
            Button("Save") {
                let ut = UserTemplate(
                    name: newTemplateName,
                    baseTemplateID: settings.activeTemplate.rawValue,
                    settingsCode: settings.exportSettingsCode()
                )
                settings.userTemplates.append(ut)
                settings.save()
                newTemplateName = ""
            }
            Button("Cancel", role: .cancel) { }
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(activityItems: [exportCode])
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func neonButton(label: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                Text(label)
                    .font(.system(size: 15, weight: .medium))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .opacity(0.4)
            }
            .foregroundColor(settings.glowColor)
            .padding(.horizontal, 16)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(settings.glowColor.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(settings.glowColor.opacity(0.2), lineWidth: 1)
                    )
            )
        }
    }
}

// MARK: - ShareSheet
struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    func updateUIViewController(_ uvc: UIActivityViewController, context: Context) {}
}

// MARK: - Section Container
struct CustomizationSection<Content: View>: View {
    let title: String
    let icon: String
    @State private var expanded = true
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    expanded.toggle()
                }
            } label: {
                HStack {
                    Image(systemName: icon)
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.6))
                        .frame(width: 24)
                    Text(title)
                        .font(.system(size: 13, weight: .heavy, design: .monospaced))
                        .foregroundColor(.white.opacity(0.6))
                    Spacer()
                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.3))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }

            Divider().background(Color.white.opacity(0.08))

            if expanded {
                VStack(spacing: 12) {
                    content()
                }
                .padding(16)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(Color(white: 0.08))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
    }
}

// MARK: - Slider Row
struct SettingSliderRow: View {
    let label: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    var format: (Double) -> String = { String(format: "%.2f", $0) }
    var onChanged: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
                Spacer()
                Text(format(value))
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(.white.opacity(0.4))
            }
            Slider(value: $value, in: range, step: step)
                .accentColor(.white)
                .onChange(of: value) { _ in
                    HapticManager.shared.settingChanged()
                    onChanged?()
                }
        }
    }
}

// MARK: - Toggle Row
struct SettingToggleRow: View {
    let label: String
    @Binding var value: Bool

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
            Spacer()
            Toggle("", isOn: $value)
                .labelsHidden()
                .onChange(of: value) { _ in HapticManager.shared.settingChanged() }
        }
    }
}

// MARK: - Colors Section
struct CustomizationColorsSection: View {
    @ObservedObject var settings: CustomizationModel
    @State private var showColorWheel = false
    @State private var colorTarget: ColorTarget = .glow

    enum ColorTarget { case glow, face, background, colon }

    var body: some View {
        CustomizationSection(title: "COLORS", icon: "paintpalette") {
            // Presets
            Text("Neon Presets")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.white.opacity(0.4))

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 10), spacing: 8) {
                ForEach(neonPresetColors) { preset in
                    Circle()
                        .fill(preset.color)
                        .frame(height: 28)
                        .overlay(
                            Circle().strokeBorder(
                                UIColor(settings.glowColor).isApproximately(UIColor(preset.color)) ? Color.white : Color.clear,
                                lineWidth: 2
                            )
                        )
                        .neonGlow(color: preset.color, intensity: 0.5, spread: 0.3)
                        .onTapGesture {
                            settings.glowColor = preset.color
                            settings.colonColor = preset.color
                            settings.save()
                            HapticManager.shared.settingChanged()
                        }
                }
            }

            Divider().background(Color.white.opacity(0.08))

            // Color pickers
            colorRow(label: "Glow Color", color: $settings.glowColor)
            colorRow(label: "Digit Face", color: $settings.digitFaceColor)
            colorRow(label: "Background", color: $settings.backgroundColor)
            colorRow(label: "Colon", color: $settings.colonColor)

            Divider().background(Color.white.opacity(0.08))

            SettingToggleRow(label: "Gradient Glow", value: $settings.useGradientGlow)
            if settings.useGradientGlow {
                colorRow(label: "Gradient Color 2", color: Binding(
                    get: { settings.glowColor2 ?? settings.glowColor },
                    set: { settings.glowColor2 = $0 }
                ))
            }

            SettingToggleRow(label: "Per-Digit Colors", value: $settings.usePerDigitColor)
        }
    }

    @ViewBuilder
    private func colorRow(label: String, color: Binding<Color>) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
            Spacer()
            ColorPicker("", selection: color)
                .labelsHidden()
                .frame(width: 32, height: 32)
                .onChange(of: color.wrappedValue) { _ in settings.save() }
        }
    }
}

// MARK: - Font Section
struct CustomizationFontSection: View {
    @ObservedObject var settings: CustomizationModel

    var body: some View {
        CustomizationSection(title: "FONT", icon: "textformat") {
            // Font picker
            Text("Style")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.white.opacity(0.4))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(ClockFont.allCases, id: \.self) { font in
                        Button {
                            settings.selectedFont = font
                            HapticManager.shared.settingChanged()
                        } label: {
                            VStack(spacing: 4) {
                                Text("12")
                                    .font(font.swiftUIFont(size: 22))
                                    .foregroundColor(settings.selectedFont == font ? settings.glowColor : .white.opacity(0.5))
                                    .if(settings.selectedFont == font) { v in
                                        v.neonGlow(color: settings.glowColor, intensity: 0.6, spread: 0.3)
                                    }
                                Text(font.displayName)
                                    .font(.system(size: 9, weight: .medium))
                                    .foregroundColor(settings.selectedFont == font ? settings.glowColor : .white.opacity(0.3))
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(settings.selectedFont == font ? settings.glowColor.opacity(0.15) : Color.clear)
                            )
                        }
                    }
                }
            }

            Divider().background(Color.white.opacity(0.08))

            SettingSliderRow(
                label: "Size",
                value: Binding(
                    get: { Double(settings.fontSize) },
                    set: { settings.fontSize = CGFloat($0) }
                ),
                range: 36...120, step: 2,
                format: { "\(Int($0))pt" }
            )

            SettingSliderRow(
                label: "Letter Spacing",
                value: Binding(
                    get: { Double(settings.letterSpacing) },
                    set: { settings.letterSpacing = CGFloat($0) }
                ),
                range: 0...10, step: 0.5
            )

            SettingToggleRow(label: "Bold", value: $settings.boldFont)
        }
    }
}

// MARK: - Background Section
struct CustomizationBackgroundSection: View {
    @ObservedObject var settings: CustomizationModel

    var body: some View {
        CustomizationSection(title: "BACKGROUND", icon: "rectangle.fill") {
            // Style picker
            Picker("Style", selection: $settings.backgroundStyle) {
                Text("Black").tag(TemplateDefinition.BackgroundStyle.pureBlack)
                Text("Color").tag(TemplateDefinition.BackgroundStyle.color)
                Text("Clear").tag(TemplateDefinition.BackgroundStyle.transparent)
                Text("Gradient").tag(TemplateDefinition.BackgroundStyle.gradient)
            }
            .pickerStyle(.segmented)

            if settings.backgroundStyle == .color || settings.backgroundStyle == .gradient {
                SettingSliderRow(
                    label: "Opacity",
                    value: $settings.backgroundOpacity,
                    range: 0...1, step: 0.05,
                    format: { "\(Int($0 * 100))%" }
                )
            }

            Divider().background(Color.white.opacity(0.08))

            SettingToggleRow(label: "Grid Lines", value: $settings.showGrid)
            SettingToggleRow(label: "Scanline Overlay", value: $settings.showScanlines)
            SettingToggleRow(label: "Particle System", value: $settings.showParticles)
        }
    }
}

// MARK: - Card Section
struct CustomizationCardSection: View {
    @ObservedObject var settings: CustomizationModel

    var body: some View {
        CustomizationSection(title: "DIGIT CARDS", icon: "square.grid.2x2") {
            SettingSliderRow(
                label: "Corner Radius",
                value: Binding(
                    get: { Double(settings.cardCornerRadius) },
                    set: { settings.cardCornerRadius = CGFloat($0) }
                ),
                range: 0...30, step: 1,
                format: { "\(Int($0))px" }
            )

            SettingSliderRow(
                label: "Card Opacity",
                value: $settings.cardOpacity,
                range: 0...1, step: 0.05,
                format: { "\(Int($0 * 100))%" }
            )

            SettingSliderRow(
                label: "Digit Spacing",
                value: Binding(
                    get: { Double(settings.digitSpacing) },
                    set: { settings.digitSpacing = CGFloat($0) }
                ),
                range: 2...32, step: 1,
                format: { "\(Int($0))px" }
            )

            Divider().background(Color.white.opacity(0.08))

            SettingToggleRow(label: "Card Border", value: $settings.cardBorderEnabled)
            if settings.cardBorderEnabled {
                SettingSliderRow(
                    label: "Border Thickness",
                    value: Binding(
                        get: { Double(settings.cardBorderWidth) },
                        set: { settings.cardBorderWidth = CGFloat($0) }
                    ),
                    range: 0.5...4, step: 0.5
                )
            }

            SettingToggleRow(label: "Reflection Below Cards", value: $settings.showCardReflection)
            SettingToggleRow(label: "Show Split Line", value: $settings.showSplitLine)
        }
    }
}

// MARK: - Glow Section
struct CustomizationGlowSection: View {
    @ObservedObject var settings: CustomizationModel

    var body: some View {
        CustomizationSection(title: "GLOW", icon: "sparkles") {
            SettingSliderRow(
                label: "Intensity",
                value: $settings.glowIntensity,
                range: 0...1.5, step: 0.05,
                format: { "\(Int($0 * 100))%" }
            )

            SettingSliderRow(
                label: "Spread",
                value: $settings.glowSpread,
                range: 0.1...1, step: 0.05,
                format: { String(format: "%.0f%%", $0 * 100) }
            )

            Divider().background(Color.white.opacity(0.08))

            SettingToggleRow(label: "Pulse (breathing animation)", value: $settings.glowPulse)
            SettingToggleRow(label: "Glow on Flip Only", value: $settings.glowOnFlipOnly)
            SettingToggleRow(label: "Color Follows Seconds", value: $settings.glowFollowsSeconds)
        }
    }
}

// MARK: - Time Section
struct CustomizationTimeSection: View {
    @ObservedObject var settings: CustomizationModel

    var body: some View {
        CustomizationSection(title: "TIME DISPLAY", icon: "clock") {
            SettingToggleRow(label: "24-Hour Format", value: $settings.use24Hour)
            SettingToggleRow(label: "Show Seconds", value: $settings.showSeconds)
            SettingToggleRow(label: "Show Date", value: $settings.showDate)

            if settings.showDate {
                Picker("Date Format", selection: $settings.dateFormat) {
                    Text("Short").tag(DateFormat.short)
                    Text("Medium").tag(DateFormat.medium)
                    Text("Long").tag(DateFormat.long)
                    Text("Custom").tag(DateFormat.custom)
                }
                .pickerStyle(.segmented)

                if settings.dateFormat == .custom {
                    TextField("e.g. MMM dd, yyyy", text: $settings.customDateFormat)
                        .textFieldStyle(.roundedBorder)
                        .colorScheme(.dark)
                }
            }

            SettingToggleRow(label: "Show Day of Week", value: $settings.showDayOfWeek)

            if !settings.use24Hour {
                SettingToggleRow(label: "Show AM/PM", value: $settings.showAMPM)
            }
        }
    }
}

// MARK: - Animation Section
struct CustomizationAnimationSection: View {
    @ObservedObject var settings: CustomizationModel

    var body: some View {
        CustomizationSection(title: "ANIMATION", icon: "play.circle") {
            SettingToggleRow(label: "Enable Flip Animation", value: $settings.flipAnimation)

            if settings.flipAnimation {
                SettingSliderRow(
                    label: "Flip Speed",
                    value: $settings.flipSpeed,
                    range: 0.1...1.0, step: 0.05,
                    format: { String(format: "%.2fs", $0) }
                )

                Picker("Direction", selection: $settings.flipDirection) {
                    Text("Top → Down").tag(FlipDirection.topDown)
                    Text("Bottom → Up").tag(FlipDirection.bottomUp)
                }
                .pickerStyle(.segmented)

                Divider().background(Color.white.opacity(0.08))

                SettingToggleRow(label: "Flip Sound (haptic click)", value: $settings.flipSound)
                SettingToggleRow(label: "Glow Ripple on Flip", value: $settings.flipRipple)
            }
        }
    }
}

// MARK: - UIColor approximate comparison helper
extension UIColor {
    func isApproximately(_ other: UIColor, tolerance: CGFloat = 0.05) -> Bool {
        var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
        var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
        getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        other.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        return abs(r1-r2) < tolerance && abs(g1-g2) < tolerance && abs(b1-b2) < tolerance
    }
}
