import SwiftUI
import Combine
import WebKit

struct PrivacyPageView: View {

    @EnvironmentObject private var launch: StoneLaunchPoints
    @EnvironmentObject private var orientation: StoneOrientationManager

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            StoneTheme.background
                .ignoresSafeArea()

            PrivacyWebView(url: launch.privacyPoint)
                .ignoresSafeArea()

            topBar
        }
        .onAppear {
            orientation.allowFlexible()
        }
    }

    private var topBar: some View {
        VStack {
            HStack {
//                StoneIconButton(systemName: "chevron.left") {
//                    dismiss()
//                }

                Spacer()

//                Text("Privacy")
//                    .font(StoneTheme.fontBody(16))
//                    .foregroundColor(StoneTheme.textPrimary.opacity(0.9))

                Spacer()

//                StoneIconButton(systemName: "xmark") {
//                    dismiss()
//                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)

            Spacer()
        }
    }
}

private struct PrivacyWebView: UIViewRepresentable {

    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView(frame: .zero)
        view.allowsBackForwardNavigationGestures = true
        view.scrollView.showsVerticalScrollIndicator = false
        view.scrollView.showsHorizontalScrollIndicator = false
        view.isOpaque = false
        view.backgroundColor = .black
        view.scrollView.backgroundColor = .black
        view.load(URLRequest(url: url))
        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
