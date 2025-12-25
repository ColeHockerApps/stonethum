import Combine
import SwiftUI

struct MarbleContainer: View {

    @EnvironmentObject private var haptics: HapticsManager

    @State private var isPaused: Bool = false
    @State private var showOverlay: Bool = true
    @State private var showTuner: Bool = false
    @State private var runSeed: Int = 1

    var body: some View {
        ZStack {
            StoneTheme.background
                .ignoresSafeArea()

            MarbleSceneHost(
                isPaused: $isPaused,
                seed: $runSeed
            )
            .overlay(alignment: .top) {
                topBar
                    .padding(.top, 10)
                    .padding(.horizontal, 12)
                    .opacity(showOverlay ? 1 : 0)
                    .animation(.easeOut(duration: 0.2), value: showOverlay)
            }
            .overlay(alignment: .bottom) {
                bottomBar
                    .padding(.horizontal, 12)
                    .padding(.bottom, 12)
                    .opacity(showOverlay ? 1 : 0)
                    .animation(.easeOut(duration: 0.2), value: showOverlay)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                //HapticsManager.shared.tap()
                withAnimation(.easeOut(duration: 0.2)) {
                    showOverlay.toggle()
                }
            }

            if showTuner {
                tunerSheet
                    .transition(.opacity)
            }
        }
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            StoneChip(
                title: isPaused ? "Paused" : "Play",
                systemName: isPaused ? "pause.fill" : "play.fill",
                tint: isPaused ? StoneTheme.textSecondary : StoneTheme.accent
            )

            Spacer()

            StoneIconButton(systemName: isPaused ? "play.circle.fill" : "pause.circle.fill") {
              //  HapticsManager.shared.tap()
                isPaused.toggle()
            }

            StoneIconButton(systemName: "slider.horizontal.3") {
               // HapticsManager.shared.tap()
                withAnimation(.easeOut(duration: 0.2)) {
                    showTuner = true
                }
            }
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 10) {
            StonePrimaryButton(title: "New Run") {
              //  HapticsManager.shared.tap()
                isPaused = false
                runSeed = Int.random(in: 1...9_999_999)
            }

            StoneIconButton(systemName: "arrow.clockwise") {
                //HapticsManager.shared.tap()
                isPaused = false
                runSeed = runSeed &+ 1
            }
        }
    }

    private var tunerSheet: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea()
                .onTapGesture {
                    //HapticsManager.shared.tap()
                    withAnimation(.easeOut(duration: 0.2)) {
                        showTuner = false
                    }
                }

            VStack(spacing: 12) {
                HStack {
                    Text("Tuner")
                        .font(StoneTheme.fontTitle())
                        .foregroundColor(StoneTheme.textPrimary)

                    Spacer()

                    StoneIconButton(systemName: "xmark") {
                       // HapticsManager.shared.tap()
                        withAnimation(.easeOut(duration: 0.2)) {
                            showTuner = false
                        }
                    }
                }

                StoneCard {
                    VStack(spacing: 10) {
                        row("Aim Assist", value: "Off")
                        StarDividerLike()
                        row("Speed", value: "Normal")
                        StarDividerLike()
                        row("Colors", value: "4")
                    }
                }

                StonePrimaryButton(title: isPaused ? "Resume" : "Pause") {
                   // HapticsManager.shared.tap()
                    isPaused.toggle()
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(StoneTheme.surfaceStrong)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(StoneTheme.borderSoft, lineWidth: 1)
                    )
                    .shadow(color: StoneTheme.shadow, radius: 16, x: 0, y: 10)
            )
            .padding(.horizontal, 16)
        }
    }

    private func row(_ title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(StoneTheme.fontBody())
                .foregroundColor(StoneTheme.textPrimary)
            Spacer()
            Text(value)
                .font(StoneTheme.fontBody())
                .foregroundColor(StoneTheme.textSecondary)
        }
        .padding(.vertical, 4)
    }
}

private struct MarbleSceneHost: View {
    @Binding var isPaused: Bool
    @Binding var seed: Int

    @State private var localSeed: Int = 0

    var body: some View {
        ZStack {
//            MarbleScene()
//                .id(localSeed)
//                .opacity(isPaused ? 0.55 : 1.0)
//                .animation(.easeOut(duration: 0.2), value: isPaused)

            if isPaused {
                VStack(spacing: 10) {
                    Text("Paused")
                        .font(StoneTheme.fontTitle())
                        .foregroundColor(StoneTheme.textPrimary)
                    Text("Tap anywhere to toggle HUD")
                        .font(StoneTheme.fontCaption())
                        .foregroundColor(StoneTheme.textSecondary)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(StoneTheme.surfaceStrong)
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(StoneTheme.borderSoft, lineWidth: 1)
                        )
                        .shadow(color: StoneTheme.shadow, radius: 14, x: 0, y: 10)
                )
            }
        }
        .onAppear {
            localSeed = seed
        }
        .onChange(of: seed) { v in
            localSeed = v
        }
    }
}

private struct StoneChip: View {
    let title: String
    let systemName: String
    let tint: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: systemName)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(tint)

            Text(title)
                .font(StoneTheme.fontCaption())
                .foregroundColor(StoneTheme.textPrimary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(StoneTheme.surfaceStrong)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(StoneTheme.borderSoft, lineWidth: 1)
                )
        )
        .shadow(color: StoneTheme.shadow, radius: 10, x: 0, y: 6)
    }
}

private struct StarDividerLike: View {
    var body: some View {
        Rectangle()
            .fill(StoneTheme.borderSoft)
            .frame(height: 1)
            .opacity(0.6)
    }
}
