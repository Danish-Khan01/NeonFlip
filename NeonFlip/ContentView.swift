import SwiftUI

// MARK: - ContentView
struct ContentView: View {
    @StateObject private var settings = CustomizationModel()
    @StateObject private var purchaseManager = PurchaseManager.shared
    @State private var selectedTab: Int = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            // Tab content
            TabView(selection: $selectedTab) {
                LivePreviewTab(settings: settings)
                    .tag(0)

                TemplatesTab(settings: settings)
                    .tag(1)

                CustomizeTab(settings: settings)
                    .tag(2)

                WidgetSetupTab(settings: settings)
                    .tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()

            // Custom neon tab bar
            NeonTabBar(
                selectedTab: $selectedTab,
                glowColor: settings.glowColor
            )
        }
        .ignoresSafeArea(edges: .bottom)
        .preferredColorScheme(.dark)
        .onAppear {
            HapticManager.shared.prepare()
        }
    }
}

// MARK: - NeonTabBar
struct NeonTabBar: View {
    @Binding var selectedTab: Int
    let glowColor: Color

    private let items: [(icon: String, activeIcon: String, label: String)] = [
        ("clock",            "clock.fill",             "Preview"),
        ("rectangle.grid.2x2", "rectangle.grid.2x2.fill", "Templates"),
        ("slider.horizontal.3", "slider.horizontal.3", "Customize"),
        ("square.and.arrow.up", "square.and.arrow.up.fill", "Widget")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = index
                    }
                    HapticManager.shared.settingChanged()
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: selectedTab == index ? item.activeIcon : item.icon)
                            .font(.system(size: 20))
                            .foregroundColor(selectedTab == index ? glowColor : .white.opacity(0.35))
                            .if(selectedTab == index) { v in
                                v.neonGlow(color: glowColor, intensity: 0.8, spread: 0.4)
                            }
                            .scaleEffect(selectedTab == index ? 1.1 : 1.0)
                            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: selectedTab)

                        Text(item.label)
                            .font(.system(size: 10, weight: selectedTab == index ? .semibold : .regular))
                            .foregroundColor(selectedTab == index ? glowColor : .white.opacity(0.3))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 20)
        .background(
            ZStack {
                Color(white: 0.05)
                    .blur(radius: 0)

                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.clear, Color(white: 0.05)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
        )
        .overlay(
            Rectangle()
                .fill(Color.white.opacity(0.06))
                .frame(height: 0.5),
            alignment: .top
        )
    }
}

// MARK: - App Entry Point
@main
struct NeonFlipApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
