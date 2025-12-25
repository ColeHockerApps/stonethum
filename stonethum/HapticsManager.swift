import Foundation
import UIKit
import Combine

@MainActor
final class HapticsManager: ObservableObject {

    static let shared = HapticsManager()

    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)

    private let notification = UINotificationFeedbackGenerator()
    private let selection = UISelectionFeedbackGenerator()

    private init() {
        lightImpact.prepare()
        mediumImpact.prepare()
        heavyImpact.prepare()
        notification.prepare()
        selection.prepare()
    }

    func tapLight() {
        lightImpact.impactOccurred()
    }

    func tapMedium() {
        mediumImpact.impactOccurred()
    }

    func tapHeavy() {
        heavyImpact.impactOccurred()
    }

    func success() {
        notification.notificationOccurred(.success)
    }

    func warning() {
        notification.notificationOccurred(.warning)
    }

    func error() {
        notification.notificationOccurred(.error)
    }

    func select() {
        selection.selectionChanged()
    }
}
