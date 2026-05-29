import SwiftUI
import Combine

// MARK: - Enums

enum ClockFont: String, CaseIterable, Codable {
    case digital  = "digital"
    case lcd      = "lcd"
    case segment  = "segment"
    case rounded  = "rounded"
    case sharp    = "sharp"
    case serif    = "serif"
    case mono     = "mono"
    case futura   = "futura"
    case minimal  = "minimal"
    case system   = "system"

    var displayName: String {
        switch self {
        case .digital: return "Digital"
        case .lcd:     return "LCD"
        case .segment: return "Segment"
        case .rounded: return "Rounded"
        case .sharp:   return "Sharp"
        case .serif:   return "Serif"
        case .mono:    return "Mono"
        case .futura:  return "Futura"
        case .minimal: return "Minimal"
        case .system:  return "System"
        }
    }

    func swiftUIFont(size: CGFloat) -> Font {
        switch self {
        case .digital:  return Font.custom("Courier New", size: size).bold()
        case .lcd:      return Font.custom("Courier", size: size)
        case .segment:  return Font.system(size: size, weight: .black, design: .monospaced)
        case .rounded:  return Font.system(size: size, weight: .bold, design: .rounded)
        case .sharp:    return Font.system(size: size, weight: .heavy, design: .default)
        case .serif:    return Font.system(size: size, weight: .bold, design: .serif)
        case .mono:     return Font.system(size: size, weight: .regular, design: .monospaced)
        case .futura:   return Font.system(size: size, weight: .semibold, design: .default)
        case .minimal:  return Font.system(size: size, weight: .thin, design: .default)
        case .system:   return Font.system(size: size, weight: .medium, design: .default)
        }
    }
}

enum FlipDirection: String, CaseIterable, Codable {
    case topDown   = "top_down"
    case bottomUp  = "bottom_up"
}

enum DateFormat: String, CaseIterable, Codable {
    case short   = "short"
    case medium  = "medium"
    case long    = "long"
    case custom  = "custom"
}

enum WidgetSizeOption: String, CaseIterable, Codable {
    case small       = "small"
    case medium      = "medium"
    case large       = "large"
    case extraLarge  = "extra_large"
    case lockScreen  = "lock_screen"
}

// MARK: - Neon Preset Colors
struct NeonPresetColor: Identifiable {
    let id = UUID()
    let name: String
    let color: Color
}

let neonPresetColors: [NeonPresetColor] = [
    NeonPresetColor(name: "Cyan",         color: Color(hue: 0.50, saturation: 1.0, brightness: 1.0)),
    NeonPresetColor(name: "Electric Blue",color: Color(hue: 0.58, saturation: 1.0, brightness: 1.0)),
    NeonPresetColor(name: "Hot Pink",     color: Color(hue: 0.92, saturation: 1.0, brightness: 1.0)),
    NeonPresetColor(name: "Matrix Green", color: Color(hue: 0.35, saturation: 1.0, brightness: 0.9)),
    NeonPresetColor(name: "Inferno",      color: Color(hue: 0.07, saturation: 1.0, brightness: 1.0)),
    NeonPresetColor(name: "Purple",       color: Color(hue: 0.78, saturation: 1.0, brightness: 1.0)),
    NeonPresetColor(name: "Gold",         color: Color(hue: 0.13, saturation: 1.0, brightness: 1.0)),
    NeonPresetColor(name: "Rose",         color: Color(hue: 0.97, saturation: 0.8, brightness: 1.0)),
    NeonPresetColor(name: "Lime",         color: Color(hue: 0.25, saturation: 1.0, brightness: 0.9)),
    NeonPresetColor(name: "Violet",       color: Color(hue: 0.73, saturation: 0.9, brightness: 1.0)),
    NeonPresetColor(name: "Coral",        color: Color(hue: 0.04, saturation: 0.7, brightness: 1.0)),
    NeonPresetColor(name: "Mint",         color: Color(hue: 0.45, saturation: 0.7, brightness: 0.95)),
    NeonPresetColor(name: "Ice",          color: Color(hue: 0.55, saturation: 0.4, brightness: 1.0)),
    NeonPresetColor(name: "Magenta",      color: Color(hue: 0.83, saturation: 1.0, brightness: 1.0)),
    NeonPresetColor(name: "Amber",        color: Color(hue: 0.10, saturation: 1.0, brightness: 1.0)),
    NeonPresetColor(name: "Sky",          color: Color(hue: 0.57, saturation: 0.75, brightness: 1.0)),
    NeonPresetColor(name: "White Hot",    color: Color(white: 0.95)),
    NeonPresetColor(name: "Sunset",       color: Color(hue: 0.06, saturation: 0.85, brightness: 1.0)),
    NeonPresetColor(name: "Aqua",         color: Color(hue: 0.48, saturation: 0.9, brightness: 1.0)),
    NeonPresetColor(name: "Blood Red",    color: Color(hue: 0.00, saturation: 1.0, brightness: 0.85)),
]

// MARK: - Serializable Color
struct CodableColor: Codable {
    var red: Double
    var green: Double
    var blue: Double
    var opacity: Double

    init(color: Color) {
        let resolved = UIColor(color)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        resolved.getRed(&r, green: &g, blue: &b, alpha: &a)
        red = Double(r); green = Double(g); blue = Double(b); opacity = Double(a)
    }

    var color: Color {
        Color(red: red, green: green, blue: blue, opacity: opacity)
    }
}

// MARK: - CustomizationModel
class CustomizationModel: ObservableObject {
    // MARK: Active template
    @Published var activeTemplate: TemplateID = .classicNeon {
        didSet { applyTemplate(activeTemplate); save() }
    }

    // MARK: Colors
    @Published var glowColor: Color = Color(hue: 0.5, saturation: 1.0, brightness: 1.0)
    @Published var glowColor2: Color? = nil
    @Published var digitFaceColor: Color = .white
    @Published var backgroundColor: Color = .black
    @Published var colonColor: Color = Color(hue: 0.5, saturation: 1.0, brightness: 1.0)
    @Published var useGradientGlow: Bool = false
    @Published var usePerDigitColor: Bool = false
    @Published var perDigitColors: [Color] = Array(repeating: Color(hue: 0.5, saturation: 1.0, brightness: 1.0), count: 7)

    // MARK: Font
    @Published var selectedFont: ClockFont = .digital
    @Published var fontSize: CGFloat = 72
    @Published var letterSpacing: CGFloat = 1.0
    @Published var boldFont: Bool = true

    // MARK: Background
    @Published var backgroundStyle: TemplateDefinition.BackgroundStyle = .pureBlack
    @Published var backgroundOpacity: Double = 1.0
    @Published var showGrid: Bool = false
    @Published var showScanlines: Bool = false
    @Published var showParticles: Bool = false

    // MARK: Card
    @Published var cardCornerRadius: CGFloat = 8
    @Published var cardBackgroundColor: Color = Color(white: 0.08)
    @Published var cardOpacity: Double = 1.0
    @Published var cardBorderEnabled: Bool = false
    @Published var cardBorderWidth: CGFloat = 1
    @Published var showCardReflection: Bool = false
    @Published var showSplitLine: Bool = true
    @Published var digitSpacing: CGFloat = 8
    @Published var digitCardWidth: CGFloat = 60
    @Published var digitCardHeight: CGFloat = 90

    // MARK: Glow
    @Published var glowIntensity: Double = 0.75
    @Published var glowSpread: Double = 0.6
    @Published var glowPulse: Bool = false
    @Published var glowOnFlipOnly: Bool = false
    @Published var glowFollowsSeconds: Bool = false

    // MARK: Time display
    @Published var use24Hour: Bool = false
    @Published var showSeconds: Bool = true
    @Published var showDate: Bool = false
    @Published var dateFormat: DateFormat = .medium
    @Published var customDateFormat: String = "MMM dd, yyyy"
    @Published var showDayOfWeek: Bool = false
    @Published var showAMPM: Bool = true

    // MARK: Animation
    @Published var flipSpeed: Double = 0.4
    @Published var flipDirection: FlipDirection = .topDown
    @Published var flipSound: Bool = false
    @Published var flipRipple: Bool = false
    @Published var flipAnimation: Bool = true

    // MARK: Extra effects (template-specific)
    @Published var extraEffect: TemplateDefinition.TemplateExtraEffect = .none

    // MARK: Favorites / recents
    @Published var favoriteTemplates: Set<TemplateID> = []
    @Published var recentTemplates: [TemplateID] = []

    // MARK: Widget size
    @Published var selectedWidgetSize: WidgetSizeOption = .medium

    // MARK: Custom user templates
    @Published var userTemplates: [UserTemplate] = []

    // MARK: - Init
    init() {
        load()
        applyTemplate(activeTemplate)
    }

    // MARK: - Apply Template
    func applyTemplate(_ id: TemplateID) {
        let def = TemplateLibrary.definition(for: id)
        glowColor          = def.glowColor
        glowColor2         = def.glowColor2
        digitFaceColor     = def.digitFaceColor
        backgroundColor    = def.backgroundColor
        backgroundStyle    = def.backgroundStyle
        cardBackgroundColor = def.cardBackgroundColor
        cardOpacity        = def.cardOpacity
        cardCornerRadius   = def.cardCornerRadius
        cardBorderEnabled  = def.cardBorderEnabled
        cardBorderWidth    = def.cardBorderWidth
        selectedFont       = def.font
        fontSize           = def.fontSize
        glowIntensity      = def.glowIntensity
        glowSpread         = def.glowSpread
        glowPulse          = def.glowPulse
        glowOnFlipOnly     = def.glowOnFlipOnly
        glowFollowsSeconds = def.glowFollowsSeconds
        showScanlines      = def.showScanlines
        showGrid           = def.showGrid
        showParticles      = def.showParticles
        showCardReflection = def.showCardReflection
        showSplitLine      = def.showSplitLine
        digitSpacing       = def.digitSpacing
        flipSpeed          = def.flipSpeed
        flipDirection      = def.flipDirection
        flipRipple         = def.flipRipple
        backgroundOpacity  = def.backgroundOpacity
        extraEffect        = def.extraEffect

        addToRecents(id)
        objectWillChange.send()
    }

    private func addToRecents(_ id: TemplateID) {
        recentTemplates.removeAll { $0 == id }
        recentTemplates.insert(id, at: 0)
        if recentTemplates.count > 6 { recentTemplates.removeLast() }
    }

    func toggleFavorite(_ id: TemplateID) {
        if favoriteTemplates.contains(id) {
            favoriteTemplates.remove(id)
        } else {
            favoriteTemplates.insert(id)
        }
        save()
    }

    // MARK: - Shareable Settings Code
    func exportSettingsCode() -> String {
        let settings = ExportedSettings(
            templateID: activeTemplate.rawValue,
            glowColorRed: UIColor(glowColor).rgba.r,
            glowColorGreen: UIColor(glowColor).rgba.g,
            glowColorBlue: UIColor(glowColor).rgba.b,
            fontName: selectedFont.rawValue,
            fontSize: fontSize,
            glowIntensity: glowIntensity,
            glowSpread: glowSpread,
            glowPulse: glowPulse,
            use24Hour: use24Hour,
            showSeconds: showSeconds
        )
        if let data = try? JSONEncoder().encode(settings),
           let json = String(data: data, encoding: .utf8) {
            return Data(json.utf8).base64EncodedString()
        }
        return ""
    }

    func importSettingsCode(_ code: String) -> Bool {
        guard let data = Data(base64Encoded: code),
              let settings = try? JSONDecoder().decode(ExportedSettings.self, from: data)
        else { return false }

        if let tid = TemplateID(rawValue: settings.templateID) { activeTemplate = tid }
        glowColor     = Color(red: settings.glowColorRed, green: settings.glowColorGreen, blue: settings.glowColorBlue)
        if let f = ClockFont(rawValue: settings.fontName) { selectedFont = f }
        fontSize      = settings.fontSize
        glowIntensity = settings.glowIntensity
        glowSpread    = settings.glowSpread
        glowPulse     = settings.glowPulse
        use24Hour     = settings.use24Hour
        showSeconds   = settings.showSeconds
        save()
        return true
    }

    // MARK: - Persistence (UserDefaults via AppGroup)
    private let suiteKey = "group.com.neonflip.app"

    func save() {
        let defaults = UserDefaults(suiteName: suiteKey) ?? UserDefaults.standard
        defaults.set(activeTemplate.rawValue, forKey: "activeTemplate")
        defaults.set(selectedFont.rawValue, forKey: "selectedFont")
        defaults.set(Double(fontSize), forKey: "fontSize")
        defaults.set(glowIntensity, forKey: "glowIntensity")
        defaults.set(glowSpread, forKey: "glowSpread")
        defaults.set(glowPulse, forKey: "glowPulse")
        defaults.set(glowOnFlipOnly, forKey: "glowOnFlipOnly")
        defaults.set(glowFollowsSeconds, forKey: "glowFollowsSeconds")
        defaults.set(use24Hour, forKey: "use24Hour")
        defaults.set(showSeconds, forKey: "showSeconds")
        defaults.set(showDate, forKey: "showDate")
        defaults.set(showDayOfWeek, forKey: "showDayOfWeek")
        defaults.set(showAMPM, forKey: "showAMPM")
        defaults.set(Double(flipSpeed), forKey: "flipSpeed")
        defaults.set(flipAnimation, forKey: "flipAnimation")
        defaults.set(flipRipple, forKey: "flipRipple")
        defaults.set(flipSound, forKey: "flipSound")
        defaults.set(flipDirection.rawValue, forKey: "flipDirection")
        defaults.set(showGrid, forKey: "showGrid")
        defaults.set(showScanlines, forKey: "showScanlines")
        defaults.set(showParticles, forKey: "showParticles")
        defaults.set(showCardReflection, forKey: "showCardReflection")
        defaults.set(showSplitLine, forKey: "showSplitLine")
        defaults.set(Double(cardCornerRadius), forKey: "cardCornerRadius")
        defaults.set(cardOpacity, forKey: "cardOpacity")
        defaults.set(cardBorderEnabled, forKey: "cardBorderEnabled")
        defaults.set(Double(cardBorderWidth), forKey: "cardBorderWidth")
        defaults.set(Double(digitSpacing), forKey: "digitSpacing")
        defaults.set(dateFormat.rawValue, forKey: "dateFormat")
        defaults.set(boldFont, forKey: "boldFont")
        defaults.set(backgroundOpacity, forKey: "backgroundOpacity")
        // Colors encoded
        if let colorData = try? JSONEncoder().encode(CodableColor(color: glowColor)) {
            defaults.set(colorData, forKey: "glowColor")
        }
        if let colorData = try? JSONEncoder().encode(CodableColor(color: digitFaceColor)) {
            defaults.set(colorData, forKey: "digitFaceColor")
        }
        if let colorData = try? JSONEncoder().encode(CodableColor(color: backgroundColor)) {
            defaults.set(colorData, forKey: "backgroundColor")
        }
        // Favorites
        let favRaw = favoriteTemplates.map { $0.rawValue }
        defaults.set(favRaw, forKey: "favoriteTemplates")
        let recRaw = recentTemplates.map { $0.rawValue }
        defaults.set(recRaw, forKey: "recentTemplates")
    }

    func load() {
        let defaults = UserDefaults(suiteName: suiteKey) ?? UserDefaults.standard
        if let raw = defaults.string(forKey: "activeTemplate"), let t = TemplateID(rawValue: raw) {
            activeTemplate = t
        }
        if let raw = defaults.string(forKey: "selectedFont"), let f = ClockFont(rawValue: raw) {
            selectedFont = f
        }
        let fs = defaults.double(forKey: "fontSize"); if fs > 0 { fontSize = CGFloat(fs) }
        let gi = defaults.double(forKey: "glowIntensity"); if gi > 0 { glowIntensity = gi }
        let gs = defaults.double(forKey: "glowSpread"); if gs > 0 { glowSpread = gs }
        glowPulse = defaults.bool(forKey: "glowPulse")
        glowOnFlipOnly = defaults.bool(forKey: "glowOnFlipOnly")
        glowFollowsSeconds = defaults.bool(forKey: "glowFollowsSeconds")
        use24Hour = defaults.bool(forKey: "use24Hour")
        showSeconds = defaults.object(forKey: "showSeconds") as? Bool ?? true
        showDate = defaults.bool(forKey: "showDate")
        showDayOfWeek = defaults.bool(forKey: "showDayOfWeek")
        showAMPM = defaults.object(forKey: "showAMPM") as? Bool ?? true
        let fsp = defaults.double(forKey: "flipSpeed"); if fsp > 0 { flipSpeed = fsp }
        flipAnimation = defaults.object(forKey: "flipAnimation") as? Bool ?? true
        flipRipple = defaults.bool(forKey: "flipRipple")
        flipSound = defaults.bool(forKey: "flipSound")
        if let raw = defaults.string(forKey: "flipDirection"), let fd = FlipDirection(rawValue: raw) {
            flipDirection = fd
        }
        showGrid = defaults.bool(forKey: "showGrid")
        showScanlines = defaults.bool(forKey: "showScanlines")
        showParticles = defaults.bool(forKey: "showParticles")
        showCardReflection = defaults.bool(forKey: "showCardReflection")
        showSplitLine = defaults.object(forKey: "showSplitLine") as? Bool ?? true
        let ccr = defaults.double(forKey: "cardCornerRadius"); if ccr > 0 { cardCornerRadius = CGFloat(ccr) }
        cardOpacity = defaults.object(forKey: "cardOpacity") as? Double ?? 1.0
        cardBorderEnabled = defaults.bool(forKey: "cardBorderEnabled")
        let cbw = defaults.double(forKey: "cardBorderWidth"); if cbw > 0 { cardBorderWidth = CGFloat(cbw) }
        let ds = defaults.double(forKey: "digitSpacing"); if ds > 0 { digitSpacing = CGFloat(ds) }
        if let raw = defaults.string(forKey: "dateFormat"), let df = DateFormat(rawValue: raw) { dateFormat = df }
        boldFont = defaults.object(forKey: "boldFont") as? Bool ?? true
        backgroundOpacity = defaults.object(forKey: "backgroundOpacity") as? Double ?? 1.0
        // Colors
        if let data = defaults.data(forKey: "glowColor"), let cc = try? JSONDecoder().decode(CodableColor.self, from: data) {
            glowColor = cc.color
        }
        if let data = defaults.data(forKey: "digitFaceColor"), let cc = try? JSONDecoder().decode(CodableColor.self, from: data) {
            digitFaceColor = cc.color
        }
        if let data = defaults.data(forKey: "backgroundColor"), let cc = try? JSONDecoder().decode(CodableColor.self, from: data) {
            backgroundColor = cc.color
        }
        if let favRaw = defaults.stringArray(forKey: "favoriteTemplates") {
            favoriteTemplates = Set(favRaw.compactMap { TemplateID(rawValue: $0) })
        }
        if let recRaw = defaults.stringArray(forKey: "recentTemplates") {
            recentTemplates = recRaw.compactMap { TemplateID(rawValue: $0) }
        }
    }
}

// MARK: - ExportedSettings
struct ExportedSettings: Codable {
    var templateID: String
    var glowColorRed: Double
    var glowColorGreen: Double
    var glowColorBlue: Double
    var fontName: String
    var fontSize: CGFloat
    var glowIntensity: Double
    var glowSpread: Double
    var glowPulse: Bool
    var use24Hour: Bool
    var showSeconds: Bool
}

// MARK: - UserTemplate
struct UserTemplate: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var baseTemplateID: String
    var settingsCode: String
}

// MARK: - UIColor RGBA helper
private extension UIColor {
    var rgba: (r: Double, g: Double, b: Double, a: Double) {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: &a)
        return (Double(r), Double(g), Double(b), Double(a))
    }
}
