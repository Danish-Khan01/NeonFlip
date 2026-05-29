import StoreKit
import SwiftUI
import Combine

// MARK: - Product IDs
enum NeonFlipProduct: String, CaseIterable {
    case pro = "com.neonflip.app.pro"
}

// MARK: - PurchaseManager
@MainActor
class PurchaseManager: ObservableObject {
    static let shared = PurchaseManager()

    @Published var isPro: Bool = false
    @Published var products: [Product] = []
    @Published var purchaseError: String? = nil
    @Published var isLoading: Bool = false

    private var updates: Task<Void, Never>? = nil

    private init() {
        updates = observeTransactionUpdates()
        Task { await loadProducts() }
        Task { await checkCurrentEntitlement() }
    }

    deinit { updates?.cancel() }

    // MARK: Load Products
    func loadProducts() async {
        isLoading = true
        do {
            products = try await Product.products(for: NeonFlipProduct.allCases.map { $0.rawValue })
        } catch {
            purchaseError = "Could not load products: \(error.localizedDescription)"
        }
        isLoading = false
    }

    // MARK: Purchase Pro
    func purchasePro() async {
        guard let product = products.first(where: { $0.id == NeonFlipProduct.pro.rawValue }) else {
            purchaseError = "Product not found"
            return
        }
        isLoading = true
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await transaction.finish()
                isPro = true
                HapticManager.shared.purchaseSuccess()
            case .pending:
                purchaseError = "Purchase is pending approval."
            case .userCancelled:
                break
            @unknown default:
                break
            }
        } catch {
            purchaseError = "Purchase failed: \(error.localizedDescription)"
            HapticManager.shared.error()
        }
        isLoading = false
    }

    // MARK: Restore
    func restorePurchases() async {
        isLoading = true
        do {
            try await AppStore.sync()
            await checkCurrentEntitlement()
            if isPro { HapticManager.shared.purchaseSuccess() }
        } catch {
            purchaseError = "Restore failed: \(error.localizedDescription)"
        }
        isLoading = false
    }

    // MARK: Check Entitlement
    private func checkCurrentEntitlement() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == NeonFlipProduct.pro.rawValue,
               transaction.revocationDate == nil {
                isPro = true
                return
            }
        }
    }

    // MARK: Observe Updates
    private func observeTransactionUpdates() -> Task<Void, Never> {
        Task(priority: .background) { [weak self] in
            for await result in Transaction.updates {
                guard let self else { return }
                if case .verified(let transaction) = result {
                    if transaction.productID == NeonFlipProduct.pro.rawValue,
                       transaction.revocationDate == nil {
                        await MainActor.run { self.isPro = true }
                    }
                    await transaction.finish()
                }
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified: throw StoreError.failedVerification
        case .verified(let value): return value
        }
    }

    var proProduct: Product? {
        products.first(where: { $0.id == NeonFlipProduct.pro.rawValue })
    }

    // MARK: Access Check
    func canUseTemplate(_ id: TemplateID) -> Bool {
        isPro || !id.isPro
    }

    func canUseWidgetSize(_ size: WidgetSizeOption) -> Bool {
        if case .medium = size { return true }
        return isPro
    }
}

enum StoreError: Error {
    case failedVerification
}

// MARK: - Paywall View
struct NeonPaywallView: View {
    @ObservedObject var purchaseManager = PurchaseManager.shared
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            ParticleSystemView(color: Color(hue: 0.78, saturation: 1.0, brightness: 1.0))
                .opacity(0.5)

            VStack(spacing: 32) {
                // Header
                VStack(spacing: 12) {
                    Text("NEON FLIP")
                        .font(.system(size: 42, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
                        .neonGlow(color: Color(hue: 0.78, saturation: 1.0, brightness: 1.0), intensity: 1.0, spread: 0.7)

                    Text("PRO")
                        .font(.system(size: 28, weight: .heavy, design: .monospaced))
                        .foregroundColor(Color(hue: 0.92, saturation: 1.0, brightness: 1.0))
                        .neonGlow(color: Color(hue: 0.92, saturation: 1.0, brightness: 1.0), intensity: 0.9, spread: 0.6)
                }
                .padding(.top, 40)

                // Features list
                VStack(alignment: .leading, spacing: 16) {
                    proFeatureRow(icon: "🎨", text: "All 12 neon templates")
                    proFeatureRow(icon: "🎛️", text: "Full customization system")
                    proFeatureRow(icon: "📱", text: "All 5 widget sizes")
                    proFeatureRow(icon: "💾", text: "Save unlimited custom templates")
                    proFeatureRow(icon: "🔗", text: "Share settings with friends")
                    proFeatureRow(icon: "👨‍👩‍👧", text: "Family sharing included")
                }
                .padding(.horizontal, 32)

                Spacer()

                // Price button
                if let product = purchaseManager.proProduct {
                    Button {
                        Task { await purchaseManager.purchasePro() }
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hue: 0.78, saturation: 1.0, brightness: 0.8))
                                .neonGlow(color: Color(hue: 0.78, saturation: 1.0, brightness: 1.0), intensity: 0.8, spread: 0.5)

                            if purchaseManager.isLoading {
                                ProgressView().tint(.white)
                            } else {
                                VStack(spacing: 4) {
                                    Text("Unlock Pro")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(.white)
                                    Text(product.displayPrice + " • One Time")
                                        .font(.system(size: 14))
                                        .foregroundColor(.white.opacity(0.8))
                                }
                            }
                        }
                        .frame(height: 60)
                        .padding(.horizontal, 32)
                    }
                    .disabled(purchaseManager.isLoading)
                }

                // Restore
                Button("Restore Purchases") {
                    Task { await purchaseManager.restorePurchases() }
                }
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.5))

                if let err = purchaseManager.purchaseError {
                    Text(err)
                        .font(.caption)
                        .foregroundColor(.red.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                Button("Not Now") { dismiss() }
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.3))
                    .padding(.bottom, 20)
            }
        }
        .preferredColorScheme(.dark)
        .task { await purchaseManager.loadProducts() }
    }

    @ViewBuilder
    private func proFeatureRow(icon: String, text: String) -> some View {
        HStack(spacing: 16) {
            Text(icon)
                .font(.title2)
            Text(text)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white.opacity(0.9))
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(Color(hue: 0.78, saturation: 1.0, brightness: 1.0))
                .neonGlow(color: Color(hue: 0.78, saturation: 1.0, brightness: 1.0), intensity: 0.5, spread: 0.3)
        }
    }
}
