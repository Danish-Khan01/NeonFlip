import SwiftUI

// MARK: - WidgetSetupTab
struct WidgetSetupTab: View {
    @ObservedObject var settings: CustomizationModel
    @ObservedObject var purchaseManager = PurchaseManager.shared

    @State private var selectedSize: WidgetSizeOption = .medium
    @State private var currentStep: Int = 0
    @State private var showPaywall = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("WIDGET SETUP")
                            .font(.system(size: 22, weight: .black, design: .monospaced))
                            .foregroundColor(.white)
                            .neonGlow(color: settings.glowColor, intensity: 0.6, spread: 0.5)
                        Text("Add Neon Flip to your Home Screen")
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .padding(.top, 16)

                    // Widget size picker
                    WidgetSizePicker(
                        settings: settings,
                        selectedSize: $selectedSize,
                        purchaseManager: purchaseManager,
                        onShowPaywall: { showPaywall = true }
                    )

                    // Preview of selected size
                    WidgetPreviewCard(settings: settings, size: selectedSize)

                    // Step-by-step guide
                    StepByStepGuide(
                        settings: settings,
                        selectedSize: selectedSize,
                        currentStep: $currentStep
                    )

                    // Deep link button
                    Button {
                        // Open widget gallery via URL scheme
                        if let url = URL(string: "widgetkit://") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "plus.rectangle.on.rectangle")
                                .font(.system(size: 18))
                            Text("Open Widget Gallery")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(settings.glowColor)
                                .neonGlow(color: settings.glowColor, intensity: 0.7, spread: 0.5)
                        )
                    }
                    .padding(.horizontal, 24)

                    // App Group info
                    AppGroupInfoCard(settings: settings)
                        .padding(.bottom, 40)
                }
            }
        }
        .sheet(isPresented: $showPaywall) { NeonPaywallView() }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Widget Size Picker
struct WidgetSizePicker: View {
    @ObservedObject var settings: CustomizationModel
    @Binding var selectedSize: WidgetSizeOption
    @ObservedObject var purchaseManager: PurchaseManager
    let onShowPaywall: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("SELECT WIDGET SIZE")
                .font(.system(size: 11, weight: .heavy, design: .monospaced))
                .foregroundColor(.white.opacity(0.4))
                .padding(.horizontal, 24)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(WidgetSizeOption.allCases, id: \.self) { size in
                        let locked = !purchaseManager.canUseWidgetSize(size)
                        WidgetSizeButton(
                            size: size,
                            isSelected: selectedSize == size,
                            isLocked: locked,
                            glowColor: settings.glowColor
                        )
                        .onTapGesture {
                            if locked {
                                onShowPaywall()
                            } else {
                                selectedSize = size
                                settings.selectedWidgetSize = size
                                HapticManager.shared.settingChanged()
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
            }
        }
    }
}

struct WidgetSizeButton: View {
    let size: WidgetSizeOption
    let isSelected: Bool
    let isLocked: Bool
    let glowColor: Color

    var label: String {
        switch size {
        case .small:      return "Small"
        case .medium:     return "Medium"
        case .large:      return "Large"
        case .extraLarge: return "XL (iPad)"
        case .lockScreen: return "Lock Screen"
        }
    }

    var icon: String {
        switch size {
        case .small:      return "square"
        case .medium:     return "rectangle"
        case .large:      return "rectangle.portrait"
        case .extraLarge: return "rectangle.portrait.and.arrow.right"
        case .lockScreen: return "lock.rectangle"
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(isSelected ? glowColor : .white.opacity(0.4))
                    .if(isSelected) { v in
                        v.neonGlow(color: glowColor, intensity: 0.7, spread: 0.4)
                    }
                if isLocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 12))
                        .foregroundColor(Color(hue: 0.78, saturation: 1.0, brightness: 1.0))
                        .offset(x: 12, y: -12)
                }
            }
            Text(label)
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundColor(isSelected ? glowColor : .white.opacity(0.4))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isSelected ? glowColor.opacity(0.12) : Color.white.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(isSelected ? glowColor.opacity(0.5) : Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }
}

// MARK: - Widget Preview Card
struct WidgetPreviewCard: View {
    @ObservedObject var settings: CustomizationModel
    let size: WidgetSizeOption

    var previewSize: CGSize {
        switch size {
        case .small:      return CGSize(width: 155, height: 155)
        case .medium:     return CGSize(width: 329, height: 155)
        case .large:      return CGSize(width: 329, height: 345)
        case .extraLarge: return CGSize(width: 329, height: 345)
        case .lockScreen: return CGSize(width: 329, height: 80)
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            Text("PREVIEW")
                .font(.system(size: 11, weight: .heavy, design: .monospaced))
                .foregroundColor(.white.opacity(0.4))

            ZStack {
                // Phone frame
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(white: 0.12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .strokeBorder(settings.glowColor.opacity(0.3), lineWidth: 1)
                    )
                    .neonGlow(color: settings.glowColor, intensity: 0.3, spread: 0.4)

                // Widget preview content
                WidgetContentPreview(settings: settings, size: size)
                    .padding(16)
            }
            .frame(width: min(previewSize.width + 40, UIScreen.main.bounds.width - 48),
                   height: previewSize.height + 40)
            .padding(.horizontal, 24)
        }
    }
}

struct WidgetContentPreview: View {
    @ObservedObject var settings: CustomizationModel
    let size: WidgetSizeOption

    var body: some View {
        ZStack {
            ClockBackground(settings: settings)
                .cornerRadius(14)

            switch size {
            case .small:
                // Hours : Minutes only
                HStack(spacing: 4) {
                    Text(currentHour)
                        .font(settings.selectedFont.swiftUIFont(size: 28))
                        .foregroundColor(settings.digitFaceColor)
                        .neonGlow(color: settings.glowColor, intensity: settings.glowIntensity, spread: settings.glowSpread)
                    Text(":")
                        .font(settings.selectedFont.swiftUIFont(size: 28))
                        .foregroundColor(settings.glowColor)
                    Text(currentMinute)
                        .font(settings.selectedFont.swiftUIFont(size: 28))
                        .foregroundColor(settings.digitFaceColor)
                        .neonGlow(color: settings.glowColor, intensity: settings.glowIntensity, spread: settings.glowSpread)
                }

            case .medium:
                VStack(spacing: 4) {
                    HStack(spacing: 3) {
                        Text(currentHour)
                            .font(settings.selectedFont.swiftUIFont(size: 26))
                            .foregroundColor(settings.digitFaceColor)
                            .neonGlow(color: settings.glowColor, intensity: settings.glowIntensity, spread: settings.glowSpread)
                        Text(":")
                            .font(settings.selectedFont.swiftUIFont(size: 26))
                            .foregroundColor(settings.glowColor)
                        Text(currentMinute)
                            .font(settings.selectedFont.swiftUIFont(size: 26))
                            .foregroundColor(settings.digitFaceColor)
                            .neonGlow(color: settings.glowColor, intensity: settings.glowIntensity, spread: settings.glowSpread)
                        Text(":")
                            .font(settings.selectedFont.swiftUIFont(size: 26))
                            .foregroundColor(settings.glowColor)
                        Text(currentSecond)
                            .font(settings.selectedFont.swiftUIFont(size: 26))
                            .foregroundColor(settings.digitFaceColor)
                            .neonGlow(color: settings.glowColor, intensity: settings.glowIntensity, spread: settings.glowSpread)
                    }
                    if settings.showDate {
                        Text(shortDate)
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(settings.glowColor.opacity(0.7))
                    }
                }

            case .large, .extraLarge:
                VStack(spacing: 8) {
                    HStack(spacing: 4) {
                        Text(currentHour)
                            .font(settings.selectedFont.swiftUIFont(size: 32))
                            .foregroundColor(settings.digitFaceColor)
                            .neonGlow(color: settings.glowColor, intensity: settings.glowIntensity, spread: settings.glowSpread)
                        Text(":\(currentMinute):\(currentSecond)")
                            .font(settings.selectedFont.swiftUIFont(size: 32))
                            .foregroundColor(settings.glowColor)
                            .neonGlow(color: settings.glowColor, intensity: settings.glowIntensity * 0.7, spread: settings.glowSpread)
                    }
                    Text(shortDate)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(settings.glowColor.opacity(0.7))
                    Text(dayOfWeek)
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(settings.glowColor.opacity(0.5))
                }

            case .lockScreen:
                HStack(spacing: 4) {
                    Text("\(currentHour):\(currentMinute)")
                        .font(settings.selectedFont.swiftUIFont(size: 20))
                        .foregroundColor(settings.digitFaceColor)
                        .neonGlow(color: settings.glowColor, intensity: settings.glowIntensity * 0.6, spread: settings.glowSpread * 0.5)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var currentHour: String {
        let h = Calendar.current.component(.hour, from: Date())
        let display = settings.use24Hour ? h : (h % 12 == 0 ? 12 : h % 12)
        return String(format: "%02d", display)
    }
    private var currentMinute: String {
        String(format: "%02d", Calendar.current.component(.minute, from: Date()))
    }
    private var currentSecond: String {
        String(format: "%02d", Calendar.current.component(.second, from: Date()))
    }
    private var shortDate: String {
        let f = DateFormatter(); f.dateStyle = .short
        return f.string(from: Date())
    }
    private var dayOfWeek: String {
        let f = DateFormatter(); f.dateFormat = "EEEE"
        return f.string(from: Date())
    }
}

// MARK: - Step By Step Guide
struct StepByStepGuide: View {
    @ObservedObject var settings: CustomizationModel
    let selectedSize: WidgetSizeOption
    @Binding var currentStep: Int

    var steps: [(icon: String, title: String, description: String)] {
        let sizeLabel: String
        switch selectedSize {
        case .small:      sizeLabel = "Small"
        case .medium:     sizeLabel = "Medium"
        case .large:      sizeLabel = "Large"
        case .extraLarge: sizeLabel = "Extra Large"
        case .lockScreen: sizeLabel = "Lock Screen"
        }

        if selectedSize == .lockScreen {
            return [
                ("lock.fill",         "Lock your iPhone",         "Press the side button to go to the lock screen."),
                ("hand.tap",          "Long press the screen",    "Touch and hold any empty area on your lock screen until it wiggles."),
                ("pencil.circle",     "Tap Customize",            "Tap the Customize button that appears below the clock."),
                ("plus.circle",       "Add Widget",               "Tap the area below the time to add a lock screen widget."),
                ("magnifyingglass",   "Find Neon Flip",           "Scroll to find Neon Flip in the widget list."),
                ("checkmark.circle",  "Select & Done",            "Tap Neon Flip, then tap Done. Your neon clock is live!")
            ]
        }

        return [
            ("hand.tap",          "Long press Home Screen",   "Touch and hold any empty area on your Home Screen until the apps jiggle."),
            ("plus.circle",       "Tap the + button",         "Tap the + icon in the top-left corner to open the widget gallery."),
            ("magnifyingglass",   "Search for Neon Flip",     "Type \"Neon Flip\" in the search bar at the top."),
            ("rectangle.grid.2x2","Choose \(sizeLabel) size", "Swipe through the widget sizes and select \(sizeLabel)."),
            ("plus.rectangle",    "Tap Add Widget",           "Tap \"Add Widget\" to place it on your Home Screen."),
            ("arrow.up.and.down.and.arrow.left.and.right", "Position it", "Drag it to your preferred location, then tap Done."),
            ("checkmark.circle",  "All done!",                "Your Neon Flip widget is live. It auto-updates every minute.")
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("HOW TO ADD")
                .font(.system(size: 11, weight: .heavy, design: .monospaced))
                .foregroundColor(.white.opacity(0.4))
                .padding(.horizontal, 24)

            VStack(spacing: 0) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    StepRow(
                        number: index + 1,
                        icon: step.icon,
                        title: step.title,
                        description: step.description,
                        isCompleted: index < currentStep,
                        isActive: index == currentStep,
                        glowColor: settings.glowColor
                    )
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            currentStep = min(index + 1, steps.count - 1)
                        }
                        HapticManager.shared.settingChanged()
                    }

                    if index < steps.count - 1 {
                        HStack {
                            Rectangle()
                                .fill(index < currentStep ? settings.glowColor.opacity(0.5) : Color.white.opacity(0.08))
                                .frame(width: 2, height: 20)
                                .padding(.leading, 35)
                            Spacer()
                        }
                        .padding(.horizontal, 24)
                    }
                }
            }
            .padding(.horizontal, 24)

            // Progress & reset
            HStack {
                Text("\(min(currentStep, steps.count))/\(steps.count) steps")
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(.white.opacity(0.3))
                Spacer()
                if currentStep > 0 {
                    Button("Reset") {
                        withAnimation { currentStep = 0 }
                    }
                    .font(.system(size: 12))
                    .foregroundColor(settings.glowColor.opacity(0.6))
                }
            }
            .padding(.horizontal, 24)
        }
    }
}

struct StepRow: View {
    let number: Int
    let icon: String
    let title: String
    let description: String
    let isCompleted: Bool
    let isActive: Bool
    let glowColor: Color

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // Step indicator
            ZStack {
                Circle()
                    .fill(isCompleted ? glowColor : (isActive ? glowColor.opacity(0.2) : Color.white.opacity(0.06)))
                    .frame(width: 32, height: 32)
                    .if(isActive || isCompleted) { v in
                        v.neonGlow(color: glowColor, intensity: 0.5, spread: 0.3)
                    }

                if isCompleted {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.black)
                } else {
                    Text("\(number)")
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundColor(isActive ? glowColor : .white.opacity(0.3))
                }
            }

            // Content
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: icon)
                        .font(.system(size: 12))
                        .foregroundColor(isActive ? glowColor : .white.opacity(0.4))
                    Text(title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(isActive ? .white : .white.opacity(0.5))
                }
                Text(description)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(isActive ? 0.6 : 0.3))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isActive ? glowColor.opacity(0.07) : Color.clear)
        )
    }
}

// MARK: - App Group Info Card
struct AppGroupInfoCard: View {
    @ObservedObject var settings: CustomizationModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "info.circle.fill")
                    .foregroundColor(settings.glowColor)
                Text("DEVELOPER NOTE")
                    .font(.system(size: 11, weight: .heavy, design: .monospaced))
                    .foregroundColor(.white.opacity(0.5))
            }

            Text("The widget and app share settings via an App Group. In Xcode, enable the App Groups capability on both your app target and the Widget Extension target, using the identifier: group.com.neonflip.app")
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.4))
                .fixedSize(horizontal: false, vertical: true)

            Text("group.com.neonflip.app")
                .font(.system(size: 12, design: .monospaced))
                .foregroundColor(settings.glowColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(settings.glowColor.opacity(0.08))
                )
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
        .padding(.horizontal, 24)
    }
}
