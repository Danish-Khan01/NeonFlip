import SwiftUI

// MARK: - TemplatesTab
struct TemplatesTab: View {
    @ObservedObject var settings: CustomizationModel
    @ObservedObject var purchaseManager = PurchaseManager.shared

    @State private var showPaywall = false
    @State private var animatingID: TemplateID? = nil

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    // Favorites row
                    if !settings.favoriteTemplates.isEmpty {
                        templateSection(
                            title: "⭐ FAVORITES",
                            templates: TemplateID.allCases.filter { settings.favoriteTemplates.contains($0) }
                        )
                    }

                    // Recently used row
                    if !settings.recentTemplates.isEmpty {
                        templateSection(
                            title: "🕐 RECENTLY USED",
                            templates: Array(settings.recentTemplates.prefix(4))
                        )
                    }

                    // All templates grid
                    VStack(alignment: .leading, spacing: 16) {
                        sectionHeader("ALL TEMPLATES")

                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(TemplateID.allCases, id: \.self) { id in
                                TemplateGridCard(
                                    templateID: id,
                                    isActive: settings.activeTemplate == id,
                                    isFavorite: settings.favoriteTemplates.contains(id),
                                    hasProAccess: purchaseManager.isPro,
                                    isAnimating: animatingID == id,
                                    onTap: { handleTap(id) },
                                    onLongPress: { settings.toggleFavorite(id) }
                                )
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.top, 16)
                .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showPaywall) {
            NeonPaywallView()
        }
        .preferredColorScheme(.dark)
    }

    private func handleTap(_ id: TemplateID) {
        if id.isPro && !purchaseManager.isPro {
            showPaywall = true
            return
        }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            animatingID = id
            settings.activeTemplate = id
        }
        HapticManager.shared.templateSelected()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            animatingID = nil
        }
    }

    @ViewBuilder
    private func templateSection(title: String, templates: [TemplateID]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(templates, id: \.self) { id in
                        TemplateGridCard(
                            templateID: id,
                            isActive: settings.activeTemplate == id,
                            isFavorite: settings.favoriteTemplates.contains(id),
                            hasProAccess: purchaseManager.isPro,
                            isAnimating: animatingID == id,
                            onTap: { handleTap(id) },
                            onLongPress: { settings.toggleFavorite(id) }
                        )
                        .frame(width: 160)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    @ViewBuilder
    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 11, weight: .heavy, design: .monospaced))
            .foregroundColor(Color.white.opacity(0.35))
            .padding(.horizontal, 16)
    }
}

// MARK: - TemplateGridCard
struct TemplateGridCard: View {
    let templateID: TemplateID
    let isActive: Bool
    let isFavorite: Bool
    let hasProAccess: Bool
    let isAnimating: Bool
    let onTap: () -> Void
    let onLongPress: () -> Void

    private var def: TemplateDefinition { TemplateLibrary.definition(for: templateID) }
    private var locked: Bool { templateID.isPro && !hasProAccess }

    var body: some View {
        ZStack {
            // Card background
            RoundedRectangle(cornerRadius: 16)
                .fill(def.cardBackgroundColor.opacity(max(def.cardOpacity, 0.15)))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(
                            isActive ? def.glowColor : def.glowColor.opacity(0.2),
                            lineWidth: isActive ? 2 : 1
                        )
                )
                .if(isActive) { v in
                    v.neonGlow(color: def.glowColor, intensity: 0.6, spread: 0.5)
                }

            // Mini background effect
            if templateID == .matrix {
                MatrixRainView(color: def.glowColor)
                    .opacity(0.25)
                    .cornerRadius(16)
            }
            if def.showGrid {
                GridLinesBackground(color: def.glowColor, spacing: 20)
                    .cornerRadius(16)
                    .opacity(0.5)
            }
            if def.showScanlines {
                ScanlineOverlay(opacity: 0.06)
                    .cornerRadius(16)
            }

            // Content
            VStack(spacing: 12) {
                // Emoji
                Text(templateID.emoji)
                    .font(.system(size: 32))

                // Mini clock
                HStack(spacing: 3) {
                    ForEach(["1", "2", ":", "3", "4"], id: \.self) { ch in
                        Text(ch)
                            .font(def.font.swiftUIFont(size: 20))
                            .foregroundColor(def.digitFaceColor)
                            .neonGlow(color: def.glowColor, intensity: def.glowIntensity * 0.8, spread: def.glowSpread * 0.6)
                    }
                }

                // Name
                Text(templateID.displayName)
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundColor(def.glowColor)
                    .lineLimit(1)
            }
            .padding(.vertical, 16)
            .scaleEffect(isAnimating ? 0.92 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: isAnimating)

            // Lock overlay
            if locked {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.black.opacity(0.55))
                    VStack(spacing: 6) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 20))
                            .foregroundColor(Color(hue: 0.78, saturation: 1.0, brightness: 1.0))
                            .neonGlow(color: Color(hue: 0.78, saturation: 1.0, brightness: 1.0), intensity: 0.7, spread: 0.4)
                        Text("PRO")
                            .font(.system(size: 10, weight: .heavy, design: .monospaced))
                            .foregroundColor(Color(hue: 0.78, saturation: 1.0, brightness: 1.0))
                    }
                }
            }

            // Favorite star
            VStack {
                HStack {
                    Spacer()
                    if isFavorite {
                        Image(systemName: "star.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.yellow)
                            .padding(8)
                    }
                }
                Spacer()
            }

            // Active checkmark
            if isActive {
                VStack {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(def.glowColor)
                            .neonGlow(color: def.glowColor, intensity: 0.6, spread: 0.3)
                            .padding(8)
                        Spacer()
                    }
                    Spacer()
                }
            }
        }
        .frame(height: 150)
        .onTapGesture { onTap() }
        .onLongPressGesture { onLongPress() }
    }
}
