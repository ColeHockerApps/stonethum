import SwiftUI
import Combine

struct StoneMainScreen: View {

    @EnvironmentObject private var orientation: StoneOrientationManager
    @EnvironmentObject private var launch: StoneLaunchPoints

    @State private var showLoading: Bool = true
    @State private var minTimePassed: Bool = false
    @State private var surfaceReady: Bool = false

    @State private var didApplyFirstRotationRule: Bool = false
    @State private var pendingPoint: URL? = nil

    var body: some View {
        ZStack {
            StonePlayContainer {
                surfaceReady = true
                applyRotationIfPossible()
                tryFinishLoading()
            }
            .opacity(showLoading ? 0 : 1)
            .animation(.easeOut(duration: 0.35), value: showLoading)

            if showLoading {
                StoneLoadingScreen()
                    .transition(.opacity)
            }
        }
        .onAppear {
            orientation.allowFlexible()

            minTimePassed = false
            surfaceReady = false
            showLoading = true
            didApplyFirstRotationRule = false
            pendingPoint = nil

            DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                minTimePassed = true
                applyRotationIfPossible()
                tryFinishLoading()
            }
        }
        .onReceive(orientation.$activeValue) { next in
            pendingPoint = next
            applyRotationIfPossible()
        }
    }

    private func applyRotationIfPossible() {
        guard didApplyFirstRotationRule == false else { return }
        guard minTimePassed && surfaceReady else { return }
        guard let next = pendingPoint else { return }

        let base = launch.mainPoint
        if isSamePoint(next, base) {
            StoneFlowDelegate.shared?.forceLandscape()
        } else {
            StoneFlowDelegate.shared?.clearForced()
        }

        didApplyFirstRotationRule = true
    }

    private func tryFinishLoading() {
        guard minTimePassed && surfaceReady else { return }
        withAnimation(.easeOut(duration: 0.35)) {
            showLoading = false
        }
    }

    private func isSamePoint(_ a: URL, _ b: URL) -> Bool {
        normalize(a) == normalize(b)
    }

    private func normalize(_ u: URL) -> String {
        var s = u.absoluteString
        while s.count > 1, s.hasSuffix("/") { s.removeLast() }
        return s
    }
}
