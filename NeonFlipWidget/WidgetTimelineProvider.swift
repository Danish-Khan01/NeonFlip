//import WidgetKit
//import SwiftUI
//import AppIntents
//
//// MARK: - Widget Entry
//struct NeonFlipEntry: TimelineEntry {
//    let date: Date
//    let hour: Int
//    let minute: Int
//    let second: Int
//    let templateID: TemplateID
//    let glowColorComponents: (r: Double, g: Double, b: Double)
//    let digitFaceColorComponents: (r: Double, g: Double, b: Double)
//    let backgroundColorComponents: (r: Double, g: Double, b: Double)
//    let fontName: String
//    let glowIntensity: Double
//    let glowSpread: Double
//    let use24Hour: Bool
//    let showSeconds: Bool
//    let showDate: Bool
//    let showDayOfWeek: Bool
//    let backgroundStyle: String
//    let backgroundOpacity: Double
//    let cardOpacity: Double
//    let cardCornerRadius: Double
//}
//
//// MARK: - Settings Reader (reads from shared App Group)
//struct WidgetSettingsReader {
//    private static let suiteName = "group.com.neonflip.app"
//
//    static func readEntry(for date: Date) -> NeonFlipEntry {
//        let defaults = UserDefaults(suiteName: suiteName) ?? UserDefaults.standard
//        let cal = Calendar.current
//        let h = cal.component(.hour, from: date)
//        let m = cal.component(.minute, from: date)
//        let s = cal.component(.second, from: date)
//
//        let templateRaw = defaults.string(forKey: "activeTemplate") ?? TemplateID.classicNeon.rawValue
//        let templateID = TemplateID(rawValue: templateRaw) ?? .classicNeon
//
//        // Read glow color
//        var glowR = 0.0, glowG = 1.0, glowB = 1.0
//        if let data = defaults.data(forKey: "glowColor"),
//           let cc = try? JSONDecoder().decode(CodableColor.self, from: data) {
//            glowR = cc.red; glowG = cc.green; glowB = cc.blue
//        }
//        // Read digit face color
//        var faceR = 1.0, faceG = 1.0, faceB = 1.0
//        if let data = defaults.data(forKey: "digitFaceColor"),
//           let cc = try? JSONDecoder().decode(CodableColor.self, from: data) {
//            faceR = cc.red; faceG = cc.green; faceB = cc.blue
//        }
//        // Read background color
//        var bgR = 0.0, bgG = 0.0, bgB = 0.0
//        if let data = defaults.data(forKey: "backgroundColor"),
//           let cc = try? JSONDecoder().decode(CodableColor.self, from: data) {
//            bgR = cc.red; bgG = cc.green; bgB = cc.blue
//        }
//
//        return NeonFlipEntry(
//            date: date,
//            hour: h,
//            minute: m,
//            second: s,
//            templateID: templateID,
//            glowColorComponents: (glowR, glowG, glowB),
//            digitFaceColorComponents: (faceR, faceG, faceB),
//            backgroundColorComponents: (bgR, bgG, bgB),
//            fontName: defaults.string(forKey: "selectedFont") ?? ClockFont.digital.rawValue,
//            glowIntensity: defaults.double(forKey: "glowIntensity").nonZeroOr(0.75),
//            glowSpread: defaults.double(forKey: "glowSpread").nonZeroOr(0.6),
//            use24Hour: defaults.bool(forKey: "use24Hour"),
//            showSeconds: defaults.object(forKey: "showSeconds") as? Bool ?? true,
//            showDate: defaults.bool(forKey: "showDate"),
//            showDayOfWeek: defaults.bool(forKey: "showDayOfWeek"),
//            backgroundStyle: defaults.string(forKey: "backgroundStyle") ?? "pureBlack",
//            backgroundOpacity: defaults.double(forKey: "backgroundOpacity").nonZeroOr(1.0),
//            cardOpacity: defaults.double(forKey: "cardOpacity").nonZeroOr(1.0),
//            cardCornerRadius: defaults.double(forKey: "cardCornerRadius").nonZeroOr(8.0)
//        )
//    }
//
//    static func generateTimeline() -> Timeline<NeonFlipEntry> {
//        var entries: [NeonFlipEntry] = []
//        let now = Date()
//        // One entry per minute for next 12 hours
//        for minuteOffset in 0..<720 {
//            let entryDate = Calendar.current.date(byAdding: .minute, value: minuteOffset, to: now) ?? now
//            entries.append(readEntry(for: entryDate))
//        }
//        let refreshDate = Calendar.current.nextDate(
//            after: now,
//            matching: DateComponents(second: 0),
//            matchingPolicy: .nextTime
//        ) ?? now.addingTimeInterval(60)
//        return Timeline(entries: entries, policy: .after(refreshDate))
//    }
//}
//
//// MARK: - Timeline Provider
//struct NeonFlipTimelineProvider: TimelineProvider {
//    typealias Entry = NeonFlipEntry
//
//    func placeholder(in context: Context) -> NeonFlipEntry {
//        WidgetSettingsReader.readEntry(for: Date())
//    }
//
//    func getSnapshot(in context: Context, completion: @escaping (NeonFlipEntry) -> Void) {
//        completion(WidgetSettingsReader.readEntry(for: Date()))
//    }
//
//    func getTimeline(in context: Context, completion: @escaping (Timeline<NeonFlipEntry>) -> Void) {
//        completion(WidgetSettingsReader.generateTimeline())
//    }
//}
//
//// MARK: - Entry Convenience Extensions
//extension NeonFlipEntry {
//    var glowColor: Color {
//        Color(red: glowColorComponents.r, green: glowColorComponents.g, blue: glowColorComponents.b)
//    }
//    var digitFaceColor: Color {
//        Color(red: digitFaceColorComponents.r, green: digitFaceColorComponents.g, blue: digitFaceColorComponents.b)
//    }
//    var bgColor: Color {
//        Color(red: backgroundColorComponents.r, green: backgroundColorComponents.g, blue: backgroundColorComponents.b)
//    }
//    var clockFont: ClockFont {
//        ClockFont(rawValue: fontName) ?? .digital
//    }
//    var displayHour: Int {
//        use24Hour ? hour : (hour % 12 == 0 ? 12 : hour % 12)
//    }
//    var hourString: String  { String(format: "%02d", displayHour) }
//    var minuteString: String { String(format: "%02d", minute) }
//    var secondString: String { String(format: "%02d", second) }
//    var dateString: String {
//        let f = DateFormatter(); f.dateStyle = .short
//        return f.string(from: date)
//    }
//    var dayString: String {
//        let f = DateFormatter(); f.dateFormat = "EEEE"
//        return f.string(from: date)
//    }
//}
//
//// MARK: - Double helper
//private extension Double {
//    func nonZeroOr(_ fallback: Double) -> Double { self == 0 ? fallback : self }
//}
//
//// MARK: - AppIntent for interactive widget (iOS 17+)
//@available(iOS 17.0, *)
//struct OpenNeonFlipIntent: AppIntent {
//    static var title: LocalizedStringResource = "Open Neon Flip"
//    static var openAppWhenRun: Bool = true
//
//    func perform() async throws -> some IntentResult {
//        .result()
//    }
//}
