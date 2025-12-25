import SwiftUI
import Combine

@main
struct StonesThumApp: App {

    @UIApplicationDelegateAdaptor(StoneFlowDelegate.self) private var delegate

    @StateObject private var router = AppRouter()
    @StateObject private var orientation = StoneOrientationManager.shared
    @StateObject private var launch = StoneLaunchPoints()
   // @StateObject private var haptics = HapticsManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(router)
                .environmentObject(orientation)
                .environmentObject(launch)
                //.environmentObject(haptics)
                .onAppear {
                    orientation.allowFlexible()
                }
        }
    }
}

private struct RootView: View {
    @EnvironmentObject private var router: AppRouter

    var body: some View {
        ZStack {
            switch router.route {
            case .main:
                StoneMainScreen()
            case .settings:
                SettingsScreen()
            case .privacy:
                PrivacyPageView()
            }
        }
    }
}
