import Combine
import SwiftUI

@MainActor
final class SettingsViewModel: ObservableObject {

    @Published var isResetProgressAlertPresented: Bool = false
    @Published var didResetToast: Bool = false

    private let toastDuration: TimeInterval = 1.2

    func requestResetProgress() {
        isResetProgressAlertPresented = true
    }

    func confirmResetProgress(launch: StoneLaunchPoints) {
        launch.resetAll()
        isResetProgressAlertPresented = false
        showResetToast()
    }

    func cancelResetProgress() {
        isResetProgressAlertPresented = false
    }

    private func showResetToast() {
        didResetToast = true
        DispatchQueue.main.asyncAfter(deadline: .now() + toastDuration) { [weak self] in
            self?.didResetToast = false
        }
    }
}
