//import SwiftUI
//import WidgetKit
//
//// MARK: - Widget Digit Card (static, no animation — widgets render statically)
//struct WidgetDigitCard: View {
//    let digit: String
//    let entry: NeonFlipEntry
//    var fontSize: CGFloat = 44
//
//    var body: some View {
//        ZStack {
//            // Card background
//            RoundedRectangle(cornerRadius: CGFloat(entry.cardCornerRadius))
//                .fill(Color.black.opacity(entry.cardOpacity * 0.8))
//
//            Text(digit)
//                .font(entry.clockFont.swiftUIFont(size: fontSize))
//                .foregroundColor(entry.digitFaceColor)
//                .neonGlow(color: entry.glowColor, intensity: entry.glowIntensity, spread: entry.glowSpread)
//        }
//    }
//}
//
//// MARK: - Widget Colon
//struct WidgetColon: View {
//    let entry: NeonFlipEntry
//    var size: CGFloat = 8
//
//    var body: some View {
//        VStack(spacing: size * 0.6) {
//            Circle().fill(entry.glowColor)
//                .frame(width: size, height: size)
//                .neonGlow(color: entry.glowColor, intensity: entry.glowIntensity, spread: entry.glowSpread)
//            Circle().fill(entry.glowColor)
//                .frame(width: size, height: size)
//                .neonGlow(color: entry.glowColor, intensity: entry.glowIntensity, spread: entry.glowSpread)
//        }
//    }
//}
//
//// MARK: - Widget Background
//struct WidgetBackground: View {
//    let entry: NeonFlipEntry
//
//    var body: some View {
//        let def = TemplateLibrary.definition(for: entry.templateID)
//        ZStack {
//            switch def.backgroundStyle {
//            case .pureBlack:
//                Color.black
//            case .color:
//                entry.bgColor.opacity(entry.backgroundOpacity)
//            case .transparent:
//                Color.clear
//            case .gradient:
//                LinearGradient(
//                    colors: [entry.bgColor, def.glowColor2 ?? entry.bgColor.opacity(0.4)],
//                    startPoint: .topLeading,
//                    endPoint: .bottomTrailing
//                )
//                .opacity(entry.backgroundOpacity)
//            }
//            if def.showGrid {
//                GridLinesBackground(color: entry.glowColor, spacing: 24)
//            }
//            if def.showScanlines {
//                ScanlineOverlay(opacity: 0.05)
//            }
//        }
//    }
//}
//
//// MARK: - Small Widget View (hours + minutes only)
//struct SmallWidgetView: View {
//    let entry: NeonFlipEntry
//
//    var body: some View {
//        ZStack {
//            WidgetBackground(entry: entry)
//
//            VStack(spacing: 4) {
//                HStack(spacing: 4) {
//                    // Hours
//                    HStack(spacing: 2) {
//                        WidgetDigitCard(digit: String(entry.hourString.prefix(1)), entry: entry, fontSize: 32)
//                            .frame(width: 38, height: 52)
//                        WidgetDigitCard(digit: String(entry.hourString.suffix(1)), entry: entry, fontSize: 32)
//                            .frame(width: 38, height: 52)
//                    }
//                    WidgetColon(entry: entry, size: 6)
//                    // Minutes
//                    HStack(spacing: 2) {
//                        WidgetDigitCard(digit: String(entry.minuteString.prefix(1)), entry: entry, fontSize: 32)
//                            .frame(width: 38, height: 52)
//                        WidgetDigitCard(digit: String(entry.minuteString.suffix(1)), entry: entry, fontSize: 32)
//                            .frame(width: 38, height: 52)
//                    }
//                }
//                if !entry.use24Hour {
//                    Text(entry.hour < 12 ? "AM" : "PM")
//                        .font(entry.clockFont.swiftUIFont(size: 10))
//                        .foregroundColor(entry.glowColor.opacity(0.7))
//                }
//            }
//        }
//        .widgetBackground()
//    }
//}
//
//// MARK: - Medium Widget View (full time + date)
//struct MediumWidgetView: View {
//    let entry: NeonFlipEntry
//
//    var body: some View {
//        ZStack {
//            WidgetBackground(entry: entry)
//
//            VStack(spacing: 6) {
//                HStack(spacing: 5) {
//                    // Hours
//                    HStack(spacing: 2) {
//                        WidgetDigitCard(digit: String(entry.hourString.prefix(1)), entry: entry, fontSize: 38)
//                            .frame(width: 42, height: 58)
//                        WidgetDigitCard(digit: String(entry.hourString.suffix(1)), entry: entry, fontSize: 38)
//                            .frame(width: 42, height: 58)
//                    }
//                    WidgetColon(entry: entry, size: 7)
//                    // Minutes
//                    HStack(spacing: 2) {
//                        WidgetDigitCard(digit: String(entry.minuteString.prefix(1)), entry: entry, fontSize: 38)
//                            .frame(width: 42, height: 58)
//                        WidgetDigitCard(digit: String(entry.minuteString.suffix(1)), entry: entry, fontSize: 38)
//                            .frame(width: 42, height: 58)
//                    }
//                    if entry.showSeconds {
//                        WidgetColon(entry: entry, size: 6)
//                        // Seconds
//                        HStack(spacing: 2) {
//                            WidgetDigitCard(digit: String(entry.secondString.prefix(1)), entry: entry, fontSize: 28)
//                                .frame(width: 32, height: 44)
//                            WidgetDigitCard(digit: String(entry.secondString.suffix(1)), entry: entry, fontSize: 28)
//                                .frame(width: 32, height: 44)
//                        }
//                    }
//                }
//
//                if entry.showDate {
//                    Text(entry.dateString)
//                        .font(entry.clockFont.swiftUIFont(size: 12))
//                        .foregroundColor(entry.glowColor.opacity(0.75))
//                        .neonGlow(color: entry.glowColor, intensity: entry.glowIntensity * 0.4, spread: entry.glowSpread * 0.4)
//                }
//            }
//        }
//        .widgetBackground()
//    }
//}
//
//// MARK: - Large Widget View
//struct LargeWidgetView: View {
//    let entry: NeonFlipEntry
//
//    var body: some View {
//        ZStack {
//            WidgetBackground(entry: entry)
//
//            VStack(spacing: 12) {
//                // Hours + Minutes large
//                HStack(spacing: 6) {
//                    HStack(spacing: 3) {
//                        WidgetDigitCard(digit: String(entry.hourString.prefix(1)), entry: entry, fontSize: 54)
//                            .frame(width: 58, height: 80)
//                        WidgetDigitCard(digit: String(entry.hourString.suffix(1)), entry: entry, fontSize: 54)
//                            .frame(width: 58, height: 80)
//                    }
//                    WidgetColon(entry: entry, size: 9)
//                    HStack(spacing: 3) {
//                        WidgetDigitCard(digit: String(entry.minuteString.prefix(1)), entry: entry, fontSize: 54)
//                            .frame(width: 58, height: 80)
//                        WidgetDigitCard(digit: String(entry.minuteString.suffix(1)), entry: entry, fontSize: 54)
//                            .frame(width: 58, height: 80)
//                    }
//                }
//
//                // Seconds
//                if entry.showSeconds {
//                    HStack(spacing: 4) {
//                        Text("SEC")
//                            .font(entry.clockFont.swiftUIFont(size: 11))
//                            .foregroundColor(entry.glowColor.opacity(0.4))
//                        HStack(spacing: 2) {
//                            WidgetDigitCard(digit: String(entry.secondString.prefix(1)), entry: entry, fontSize: 28)
//                                .frame(width: 34, height: 46)
//                            WidgetDigitCard(digit: String(entry.secondString.suffix(1)), entry: entry, fontSize: 28)
//                                .frame(width: 34, height: 46)
//                        }
//                    }
//                }
//
//                // Date + Day
//                VStack(spacing: 4) {
//                    if entry.showDate {
//                        Text(entry.dateString)
//                            .font(entry.clockFont.swiftUIFont(size: 14))
//                            .foregroundColor(entry.glowColor.opacity(0.8))
//                            .neonGlow(color: entry.glowColor, intensity: entry.glowIntensity * 0.5, spread: entry.glowSpread * 0.4)
//                    }
//                    if entry.showDayOfWeek {
//                        Text(entry.dayString)
//                            .font(entry.clockFont.swiftUIFont(size: 12))
//                            .foregroundColor(entry.glowColor.opacity(0.5))
//                    }
//                }
//            }
//        }
//        .widgetBackground()
//    }
//}
//
//// MARK: - Extra Large Widget View (iPad)
//struct ExtraLargeWidgetView: View {
//    let entry: NeonFlipEntry
//
//    var body: some View {
//        ZStack {
//            WidgetBackground(entry: entry)
//
//            VStack(spacing: 16) {
//                HStack(spacing: 8) {
//                    HStack(spacing: 4) {
//                        WidgetDigitCard(digit: String(entry.hourString.prefix(1)), entry: entry, fontSize: 80)
//                            .frame(width: 88, height: 116)
//                        WidgetDigitCard(digit: String(entry.hourString.suffix(1)), entry: entry, fontSize: 80)
//                            .frame(width: 88, height: 116)
//                    }
//                    WidgetColon(entry: entry, size: 12)
//                    HStack(spacing: 4) {
//                        WidgetDigitCard(digit: String(entry.minuteString.prefix(1)), entry: entry, fontSize: 80)
//                            .frame(width: 88, height: 116)
//                        WidgetDigitCard(digit: String(entry.minuteString.suffix(1)), entry: entry, fontSize: 80)
//                            .frame(width: 88, height: 116)
//                    }
//                    if entry.showSeconds {
//                        WidgetColon(entry: entry, size: 10)
//                        HStack(spacing: 4) {
//                            WidgetDigitCard(digit: String(entry.secondString.prefix(1)), entry: entry, fontSize: 60)
//                                .frame(width: 68, height: 90)
//                            WidgetDigitCard(digit: String(entry.secondString.suffix(1)), entry: entry, fontSize: 60)
//                                .frame(width: 68, height: 90)
//                        }
//                    }
//                }
//
//                HStack(spacing: 24) {
//                    if entry.showDate {
//                        Text(entry.dateString)
//                            .font(entry.clockFont.swiftUIFont(size: 18))
//                            .foregroundColor(entry.glowColor.opacity(0.8))
//                            .neonGlow(color: entry.glowColor, intensity: entry.glowIntensity * 0.5, spread: entry.glowSpread * 0.5)
//                    }
//                    if entry.showDayOfWeek {
//                        Text(entry.dayString)
//                            .font(entry.clockFont.swiftUIFont(size: 16))
//                            .foregroundColor(entry.glowColor.opacity(0.55))
//                    }
//                }
//            }
//        }
//        .widgetBackground()
//    }
//}
//
//// MARK: - Lock Screen Widget View
//struct LockScreenWidgetView: View {
//    let entry: NeonFlipEntry
//
//    var body: some View {
//        HStack(spacing: 5) {
//            Text(entry.hourString)
//                .font(entry.clockFont.swiftUIFont(size: 22))
//                .foregroundColor(entry.digitFaceColor)
//                .neonGlow(color: entry.glowColor, intensity: entry.glowIntensity * 0.6, spread: entry.glowSpread * 0.5)
//            Text(":")
//                .font(entry.clockFont.swiftUIFont(size: 22))
//                .foregroundColor(entry.glowColor)
//            Text(entry.minuteString)
//                .font(entry.clockFont.swiftUIFont(size: 22))
//                .foregroundColor(entry.digitFaceColor)
//                .neonGlow(color: entry.glowColor, intensity: entry.glowIntensity * 0.6, spread: entry.glowSpread * 0.5)
//            if entry.showSeconds {
//                Text(":\(entry.secondString)")
//                    .font(entry.clockFont.swiftUIFont(size: 16))
//                    .foregroundColor(entry.glowColor.opacity(0.7))
//            }
//        }
//        .widgetBackground()
//    }
//}
//
//// MARK: - Widget Background helper
//extension View {
//    func widgetBackground() -> some View {
//        if #available(iOSApplicationExtension 17.0, *) {
//            return AnyView(self.containerBackground(for: .widget) { Color.clear })
//        } else {
//            return AnyView(self)
//        }
//    }
//}
