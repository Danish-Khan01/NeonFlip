import SwiftUI
import Combine

// MARK: - FlipClockView
struct FlipClockView: View {
    @ObservedObject var settings: CustomizationModel
    @State private var currentTime = Date()
    @State private var previousTime = Date()
    @State private var colonVisible = true
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        let digits = timeDigits(from: currentTime, previous: previousTime, settings: settings)
        
        HStack(spacing: settings.digitSpacing) {
            // Hours tens
            FlipDigitView(
                current: digits.hourTens.current,
                previous: digits.hourTens.previous,
                settings: settings,
                didFlip: digits.hourTens.changed
            )
            // Hours units
            FlipDigitView(
                current: digits.hourUnits.current,
                previous: digits.hourUnits.previous,
                settings: settings,
                didFlip: digits.hourUnits.changed
            )
            
            // Colon
            ColonView(visible: colonVisible, settings: settings)
            
            // Minutes tens
            FlipDigitView(
                current: digits.minuteTens.current,
                previous: digits.minuteTens.previous,
                settings: settings,
                didFlip: digits.minuteTens.changed
            )
            // Minutes units
            FlipDigitView(
                current: digits.minuteUnits.current,
                previous: digits.minuteUnits.previous,
                settings: settings,
                didFlip: digits.minuteUnits.changed
            )
            
            if settings.showSeconds {
                // Colon 2
                ColonView(visible: colonVisible, settings: settings)
                
                // Seconds tens
                FlipDigitView(
                    current: digits.secondTens.current,
                    previous: digits.secondTens.previous,
                    settings: settings,
                    didFlip: digits.secondTens.changed
                )
                // Seconds units
                FlipDigitView(
                    current: digits.secondUnits.current,
                    previous: digits.secondUnits.previous,
                    settings: settings,
                    didFlip: digits.secondUnits.changed
                )
            }
        }
        .onReceive(timer) { newTime in
            previousTime = currentTime
            currentTime = newTime
            withAnimation(.easeInOut(duration: 0.3)) {
                colonVisible.toggle()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    colonVisible = true
                }
            }
        }
    }
    
    private func timeDigits(from current: Date, previous: Date, settings: CustomizationModel) -> TimeDigits {
        let cal = Calendar.current
        let curH = cal.component(.hour, from: current)
        let curM = cal.component(.minute, from: current)
        let curS = cal.component(.second, from: current)
        let prevH = cal.component(.hour, from: previous)
        let prevM = cal.component(.minute, from: previous)
        let prevS = cal.component(.second, from: previous)
        
        let displayHour = settings.use24Hour ? curH : (curH % 12 == 0 ? 12 : curH % 12)
        let prevDisplayHour = settings.use24Hour ? prevH : (prevH % 12 == 0 ? 12 : prevH % 12)
        
        return TimeDigits(
            hourTens: DigitPair(current: displayHour / 10, previous: prevDisplayHour / 10),
            hourUnits: DigitPair(current: displayHour % 10, previous: prevDisplayHour % 10),
            minuteTens: DigitPair(current: curM / 10, previous: prevM / 10),
            minuteUnits: DigitPair(current: curM % 10, previous: prevM % 10),
            secondTens: DigitPair(current: curS / 10, previous: prevS / 10),
            secondUnits: DigitPair(current: curS % 10, previous: prevS % 10)
        )
    }
}

// MARK: - TimeDigits
struct TimeDigits {
    let hourTens: DigitPair
    let hourUnits: DigitPair
    let minuteTens: DigitPair
    let minuteUnits: DigitPair
    let secondTens: DigitPair
    let secondUnits: DigitPair
}

struct DigitPair {
    let current: Int
    let previous: Int
    var changed: Bool { current != previous }
}

// MARK: - FlipDigitView
struct FlipDigitView: View {
    let current: Int
    let previous: Int
    let settings: CustomizationModel
    let didFlip: Bool
    
    @State private var isFlipping = false
    @State private var showNew = false
    
    var cardWidth: CGFloat { settings.digitCardWidth }
    var cardHeight: CGFloat { settings.digitCardHeight }
    
    var body: some View {
        ZStack {
            // Static bottom half - shows current digit
            DigitCardHalf(
                digit: current,
                half: .bottom,
                settings: settings,
                isFlipping: false,
                glowIntensity: isFlipping ? settings.glowIntensity : (settings.glowPulse ? settings.glowIntensity * 0.6 : settings.glowIntensity)
            )
            
            // Static top half - shows current digit
            DigitCardHalf(
                digit: current,
                half: .top,
                settings: settings,
                isFlipping: false,
                glowIntensity: settings.glowIntensity
            )
            
            // Flipping bottom half - reveals current from previous
            if isFlipping {
                DigitCardHalf(
                    digit: current,
                    half: .bottom,
                    settings: settings,
                    isFlipping: true,
                    glowIntensity: settings.glowIntensity * 1.5
                )
                .rotation3DEffect(
                    .degrees(showNew ? 0 : -90),
                    axis: (x: 1, y: 0, z: 0),
                    anchor: .top,
                    perspective: 0.5
                )
                .zIndex(2)
            }
            
            // Flipping top half - folds down from previous digit
            if isFlipping {
                DigitCardHalf(
                    digit: previous,
                    half: .top,
                    settings: settings,
                    isFlipping: true,
                    glowIntensity: settings.glowIntensity * 1.5
                )
                .rotation3DEffect(
                    .degrees(showNew ? 90 : 0),
                    axis: (x: 1, y: 0, z: 0),
                    anchor: .bottom,
                    perspective: 0.5
                )
                .zIndex(3)
            }
        }
        .frame(width: cardWidth, height: cardHeight)
        .onChange(of: current) { _ in
            guard settings.flipAnimation else {
                return
            }
            triggerFlip()
        }
    }
    
    private func triggerFlip() {
        guard !isFlipping else { return }
        isFlipping = true
        showNew = false
        
        let duration = settings.flipSpeed
        withAnimation(.easeIn(duration: duration * 0.5)) {
            showNew = false
        }
        withAnimation(.easeOut(duration: duration * 0.5).delay(duration * 0.5)) {
            showNew = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            isFlipping = false
            showNew = false
        }
        
        if settings.flipRipple {
            // Ripple handled via NeonGlowModifier pulse
        }
        if settings.flipSound {
            HapticManager.shared.flipTick()
        }
    }
}

// MARK: - Card Half
enum CardHalf { case top, bottom }

struct DigitCardHalf: View {
    let digit: Int
    let half: CardHalf
    let settings: CustomizationModel
    let isFlipping: Bool
    let glowIntensity: Double
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Card background
                RoundedRectangle(cornerRadius: half == .top ? settings.cardCornerRadius : 0)
                    .fill(settings.cardBackgroundColor.opacity(settings.cardOpacity))
                    .overlay(
                        RoundedRectangle(cornerRadius: half == .top ? settings.cardCornerRadius : 0)
                            .strokeBorder(settings.cardBorderEnabled ? settings.glowColor.opacity(0.5) : Color.clear, lineWidth: settings.cardBorderWidth)
                    )
                
                // Digit text clipped to half
                Text("\(digit)")
                    .font(settings.selectedFont.swiftUIFont(size: settings.fontSize))
                    .foregroundColor(settings.digitFaceColor)
                    .offset(y: half == .top ? geo.size.height * 0.5 : -geo.size.height * 0.5)
                    .neonGlow(color: settings.glowColor, intensity: glowIntensity, spread: settings.glowSpread)
            }
            .clipped()
        }
        .frame(height: settings.digitCardHeight / 2)
        .offset(y: half == .top ? 0 : settings.digitCardHeight / 2)
    }
}

// MARK: - ColonView
struct ColonView: View {
    let visible: Bool
    let settings: CustomizationModel
    
    var body: some View {
        VStack(spacing: settings.digitCardHeight * 0.2) {
            Circle()
                .fill(settings.glowColor)
                .frame(width: 8, height: 8)
                .neonGlow(color: settings.glowColor, intensity: visible ? settings.glowIntensity : settings.glowIntensity * 0.2, spread: settings.glowSpread)
                .opacity(visible ? 1.0 : 0.2)
                .animation(.easeInOut(duration: 0.3), value: visible)
            
            Circle()
                .fill(settings.glowColor)
                .frame(width: 8, height: 8)
                .neonGlow(color: settings.glowColor, intensity: visible ? settings.glowIntensity : settings.glowIntensity * 0.2, spread: settings.glowSpread)
                .opacity(visible ? 1.0 : 0.2)
                .animation(.easeInOut(duration: 0.3), value: visible)
        }
        .frame(width: 20, height: settings.digitCardHeight)
    }
}

// MARK: - Date/Time Info Bar
struct TimeInfoBar: View {
    @ObservedObject var settings: CustomizationModel
    let date: Date
    
    var body: some View {
        VStack(spacing: 4) {
            if settings.showDate {
                Text(formattedDate)
                    .font(settings.selectedFont.swiftUIFont(size: 14))
                    .foregroundColor(settings.glowColor.opacity(0.8))
                    .neonGlow(color: settings.glowColor, intensity: settings.glowIntensity * 0.5, spread: settings.glowSpread * 0.5)
            }
            if settings.showDayOfWeek {
                Text(dayOfWeek)
                    .font(settings.selectedFont.swiftUIFont(size: 12))
                    .foregroundColor(settings.glowColor.opacity(0.6))
            }
            if !settings.use24Hour && settings.showAMPM {
                Text(ampm)
                    .font(settings.selectedFont.swiftUIFont(size: 12))
                    .foregroundColor(settings.glowColor.opacity(0.7))
            }
        }
    }
    
    private var formattedDate: String {
        let f = DateFormatter()
        switch settings.dateFormat {
        case .short: f.dateStyle = .short
        case .medium: f.dateStyle = .medium
        case .long: f.dateStyle = .long
        case .custom: f.dateFormat = settings.customDateFormat
        }
        return f.string(from: date)
    }
    
    private var dayOfWeek: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE"
        return f.string(from: date)
    }
    
    private var ampm: String {
        Calendar.current.component(.hour, from: date) < 12 ? "AM" : "PM"
    }
}
