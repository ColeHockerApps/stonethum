import Combine
import SwiftUI

struct SettingsScreen: View {

    @EnvironmentObject private var haptics: HapticsManager
    @EnvironmentObject private var launch: StoneLaunchPoints
    @EnvironmentObject private var orientation: StoneOrientationManager

    @StateObject private var vm = SettingsViewModel()

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            StoneTheme.background
                .ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 14) {
                    topBar

                    StoneCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 10) {
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(StoneTheme.textPrimary)

                                Text("Settings")
                                    //.font(StoneTheme.fontTitle(18))
                                    .foregroundColor(StoneTheme.textPrimary)

                                Spacer()
                            }

                            StoneDivider()

//                            toggleRow(
//                                title: "Haptics",
//                                subtitle: "Small taps and feedback",
//                                //isOn: $haptics.enabled
//                            )

                            StoneDivider()

                            toggleRow(
                                title: "Flexible rotation",
                                subtitle: "Allow any orientation",
                                isOn: Binding(
                                    get: { orientation.mode == .flexible },
                                    set: { v in
                                        haptics.tapLight()
                                        if v {
                                            orientation.allowFlexible()
                                        } else {
                                            orientation.lockLandscape()
                                        }
                                    }
                                )
                            )
                        }
                    }

                    StoneCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 10) {
                                Image(systemName: "shield.fill")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(StoneTheme.textPrimary)

//                                Text("Privacy")
//                                    .font(StoneTheme.fontTitle(18))
//                                    .foregroundColor(StoneTheme.textPrimary)

                                Spacer()
                            }

                            StoneDivider()

//                            StonePrimaryButton(title: "Open Privacy Policy") {
//                                haptics.tapLight()
//                                launch.openPrivacy()
//                            }
                        }
                    }

                    StoneCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 10) {
                                Image(systemName: "trash.fill")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(StoneTheme.textPrimary)

//                                Text("Data")
//                                    .font(StoneTheme.fontTitle(18))
//                                    .foregroundColor(StoneTheme.textPrimary)

                                Spacer()
                            }

                            StoneDivider()
//
//                            StonePrimaryButton(title: "Reset Progress") {
//                                haptics.tapMedium()
//                                vm.requestResetProgress()
//                            }
                        }
                    }

                    Spacer(minLength: 18)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 18)
            }

            if vm.didResetToast {
                toastView(text: "Reset complete")
                    .transition(.opacity)
                    .animation(.easeOut(duration: 0.2), value: vm.didResetToast)
            }
        }
        .alert("Reset Progress", isPresented: $vm.isResetProgressAlertPresented) {
            Button("Cancel", role: .cancel) {
                haptics.tapLight()
                vm.cancelResetProgress()
            }
            Button("Reset", role: .destructive) {
                haptics.tapHeavy()
                vm.confirmResetProgress(launch: launch)
            }
        } message: {
            Text("This will clear saved progress and resume state on this device.")
        }
        .onAppear {
            orientation.allowFlexible()
        }
    }

    private var topBar: some View {
        HStack {
            StoneIconButton(systemName: "chevron.left") {
                haptics.tapLight()
                dismiss()
            }

            Spacer()

            Text("Settings")
                .font(StoneTheme.fontBody(16))
                .foregroundColor(StoneTheme.textPrimary.opacity(0.9))

            Spacer()

            StoneIconButton(systemName: "xmark") {
                haptics.tapLight()
                dismiss()
            }
        }
        .padding(.top, 6)
    }

    private func toggleRow(title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(StoneTheme.fontBody(15))
                    .foregroundColor(StoneTheme.textPrimary)

                Text(subtitle)
                    .font(StoneTheme.fontBody(12))
                    .foregroundColor(StoneTheme.textSecondary)
            }

            Spacer()

            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(StoneTheme.accent)
                .onChange(of: isOn.wrappedValue) { _ in
                    haptics.tapLight()
                }
        }
        .padding(.vertical, 4)
    }

    private func toastView(text: String) -> some View {
        VStack {
            Spacer()

            Text(text)
                .font(StoneTheme.fontBody(13))
                .foregroundColor(StoneTheme.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(StoneTheme.surfaceStrong)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(StoneTheme.borderSoft, lineWidth: 1)
                        )
                        .shadow(color: StoneTheme.shadow, radius: 12, x: 0, y: 8)
                )
                .padding(.bottom, 18)
        }
        .padding(.horizontal, 16)
        .allowsHitTesting(false)
    }
}
