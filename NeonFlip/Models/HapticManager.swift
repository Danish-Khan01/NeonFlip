import UIKit

// MARK: - HapticManager
final class HapticManager {
    static let shared = HapticManager()
    private init() {}

    private let impactLight  = UIImpactFeedbackGenerator(style: .light)
    private let impactMedium = UIImpactFeedbackGenerator(style: .medium)
    private let impactHeavy  = UIImpactFeedbackGenerator(style: .heavy)
    private let selection    = UISelectionFeedbackGenerator()
    private let notification = UINotificationFeedbackGenerator()

    func prepare() {
        impactLight.prepare()
        impactMedium.prepare()
        selection.prepare()
    }

    /// Subtle mechanical click on digit flip
    func flipTick() {
        impactLight.impactOccurred(intensity: 0.5)
    }

    /// Template selection feedback
    func templateSelected() {
        impactMedium.impactOccurred()
    }

    /// Setting changed
    func settingChanged() {
        selection.selectionChanged()
    }

    /// Purchase success
    func purchaseSuccess() {
        notification.notificationOccurred(.success)
    }

    /// Error
    func error() {
        notification.notificationOccurred(.error)
    }

    /// Save / confirm
    func confirm() {
        impactHeavy.impactOccurred(intensity: 0.7)
    }
}
