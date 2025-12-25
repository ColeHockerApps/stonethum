import SwiftUI
import Combine

struct StoneLoadingScreen: View {

    @State private var progress: Double = 0
    @State private var isVisible: Bool = true

    @State private var driftA: CGFloat = -0.18
    @State private var driftB: CGFloat = 0.22
    @State private var driftC: CGFloat = -0.12

    @State private var shimmer: CGFloat = -0.9
    @State private var pulse: Bool = false

    @State private var swirl: Double = 0
    @State private var orbit: Bool = false

    @State private var topOrbit: Double = 0
    @State private var topPulse: Bool = false

    private let total: Double = 2.2
    private let centerCount: Int = 16

    var body: some View {
        ZStack {
            StoneTheme.background
                .ignoresSafeArea()

            ambientLayer
            centerKineticLayer

            VStack(spacing: 0) {
                topHeader
                    .padding(.top, 14)
                    .padding(.horizontal, 14)

                Spacer()

                progressCard
                    .padding(.horizontal, 22)
                    .padding(.bottom, 28)
            }
        }
        .opacity(isVisible ? 1 : 0)
        .animation(.easeOut(duration: 0.32), value: isVisible)
        .onAppear {
            start()
            startTop()
        }
    }

    private var topHeader: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(StoneTheme.surfaceStrong.opacity(0.72))
                    .frame(width: 34, height: 34)
                    .overlay(
                        Circle()
                            .stroke(StoneTheme.borderSoft, lineWidth: 1)
                            .opacity(0.75)
                    )
                    .shadow(color: StoneTheme.shadow.opacity(0.65), radius: 10, x: 0, y: 8)

                Circle()
                    .stroke(StoneTheme.accent.opacity(0.35), lineWidth: 2)
                    .frame(width: 22, height: 22)

                Circle()
                    .fill(StoneTheme.accent)
                    .frame(width: 5, height: 5)
                    .offset(y: -11)
                    .rotationEffect(.degrees(topOrbit))
            }
            .scaleEffect(topPulse ? 1.05 : 0.95)
            .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: topPulse)

            VStack(alignment: .leading, spacing: 2) {
                Text("Stones Thum")
                    .font(StoneTheme.fontBody())
                    .foregroundColor(StoneTheme.textPrimary.opacity(0.92))

                Text("Setting the track…")
                    .font(StoneTheme.fontCaption())
                    .foregroundColor(StoneTheme.textSecondary)
            }

            Spacer()

            Text("\(Int(progress * 100))%")
                .font(StoneTheme.fontCaption())
                .foregroundColor(StoneTheme.textSecondary.opacity(0.9))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    Capsule(style: .continuous)
                        .fill(StoneTheme.surfaceStrong.opacity(0.72))
                        .overlay(
                            Capsule(style: .continuous)
                                .stroke(StoneTheme.borderSoft, lineWidth: 1)
                                .opacity(0.65)
                        )
                )
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(StoneTheme.surface.opacity(0.55))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(StoneTheme.borderSoft, lineWidth: 1)
                        .opacity(0.55)
                )
                .shadow(color: StoneTheme.shadow.opacity(0.55), radius: 14, x: 0, y: 10)
        )
    }

    private var ambientLayer: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.opacity(0.25)

                softBlob(
                    size: min(geo.size.width, geo.size.height) * 0.92,
                    x: geo.size.width * 0.18,
                    y: geo.size.height * 0.22,
                    colorA: StoneTheme.accent.opacity(0.30),
                    colorB: StoneTheme.accentSoft.opacity(0.16),
                    drift: driftA
                )

                softBlob(
                    size: min(geo.size.width, geo.size.height) * 0.72,
                    x: geo.size.width * 0.78,
                    y: geo.size.height * 0.36,
                    colorA: StoneTheme.accent.opacity(0.26),
                    colorB: StoneTheme.accentSoft.opacity(0.14),
                    drift: driftB
                )

                softBlob(
                    size: min(geo.size.width, geo.size.height) * 0.62,
                    x: geo.size.width * 0.42,
                    y: geo.size.height * 0.72,
                    colorA: StoneTheme.accentSoft.opacity(0.24),
                    colorB: StoneTheme.accent.opacity(0.10),
                    drift: driftC
                )

                vignette
            }
            .ignoresSafeArea()
        }
    }

    private func softBlob(
        size: CGFloat,
        x: CGFloat,
        y: CGFloat,
        colorA: Color,
        colorB: Color,
        drift: CGFloat
    ) -> some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [colorA, colorB, Color.clear],
                    center: .center,
                    startRadius: 4,
                    endRadius: size * 0.55
                )
            )
            .frame(width: size, height: size)
            .position(x: x, y: y)
            .scaleEffect(pulse ? 1.05 : 0.96)
            .offset(x: drift * 160, y: drift * 120)
            .blur(radius: 22)
            .blendMode(.screen)
            .animation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true), value: pulse)
            .animation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true), value: driftA)
    }

    private var vignette: some View {
        Rectangle()
            .fill(
                RadialGradient(
                    colors: [
                        Color.clear,
                        Color.black.opacity(0.25),
                        Color.black.opacity(0.55)
                    ],
                    center: .center,
                    startRadius: 140,
                    endRadius: 620
                )
            )
            .blendMode(.multiply)
            .allowsHitTesting(false)
    }

    private var centerKineticLayer: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let center = CGPoint(x: geo.size.width * 0.5, y: geo.size.height * 0.44)

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                StoneTheme.accentSoft.opacity(0.22),
                                StoneTheme.accent.opacity(0.10),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 6,
                            endRadius: side * 0.26
                        )
                    )
                    .frame(width: side * 0.56, height: side * 0.56)
                    .position(center)
                    .scaleEffect(pulse ? 1.03 : 0.97)
                    .blur(radius: 10)
                    .blendMode(.screen)
                    .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: pulse)

                ForEach(0..<centerCount, id: \.self) { i in
                    let a = Double(i) / Double(centerCount) * 2.0 * Double.pi
                    let baseR = side * 0.18
                    let wobble = (Double(i % 5) - 2.0) * 0.006
                    let r = baseR * (1.0 + CGFloat(wobble)) * (orbit ? 1.02 : 0.98)

                    StoneCenterShard(index: i, progress: progress)
                        .position(
                            x: center.x + cos(a + swirl) * r,
                            y: center.y + sin(a + swirl) * r
                        )
                        .opacity(orbit ? 1.0 : 0.92)
                }
            }
            .animation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true), value: orbit)
        }
        .allowsHitTesting(false)
    }

    private var progressCard: some View {
        VStack(spacing: 14) {
            progressBar
            thinGlowLine
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(StoneTheme.surfaceStrong)
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(StoneTheme.borderSoft, lineWidth: 1)
                )
                .shadow(color: StoneTheme.shadow, radius: 14, x: 0, y: 10)
        )
    }

    private var progressBar: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: h / 2, style: .continuous)
                    .fill(Color.white.opacity(0.08))

                RoundedRectangle(cornerRadius: h / 2, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                StoneTheme.accent.opacity(0.95),
                                StoneTheme.accentSoft.opacity(0.85),
                                StoneTheme.accent.opacity(0.75)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(10, w * progress))
                    .overlay(shimmerOverlay(height: h))
                    .shadow(color: StoneTheme.accentSoft.opacity(0.8), radius: 14, x: 0, y: 0)

                RoundedRectangle(cornerRadius: h / 2, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            }
            .animation(.easeInOut(duration: 0.18), value: progress)
        }
        .frame(height: 14)
    }

    private func shimmerOverlay(height: CGFloat) -> some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        Color.clear,
                        Color.white.opacity(0.22),
                        Color.clear
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .rotationEffect(.degrees(18))
            .offset(x: shimmer * 220, y: 0)
            .blendMode(.screen)
            .mask(
                RoundedRectangle(cornerRadius: height / 2, style: .continuous)
            )
            .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: false), value: shimmer)
            .allowsHitTesting(false)
    }

    private var thinGlowLine: some View {
        RoundedRectangle(cornerRadius: 2, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.0),
                        StoneTheme.accentSoft.opacity(0.55),
                        Color.white.opacity(0.0)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 2)
            .opacity(pulse ? 1.0 : 0.65)
            .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: pulse)
    }

    private func startTop() {
        topPulse = true
        withAnimation(.linear(duration: 1.15).repeatForever(autoreverses: false)) {
            topOrbit = 360
        }
    }

    private func start() {
        pulse = true
        orbit = true

        withAnimation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true)) {
            driftA = 0.22
            driftB = -0.18
            driftC = 0.16
        }

        withAnimation(.linear(duration: 4.4).repeatForever(autoreverses: false)) {
            swirl = Double.pi * 2.0
        }

        shimmer = 0.9

        let steps = 45
        let interval = total / Double(steps)

        var current = 0
        Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { timer in
            current += 1

            let t = min(1.0, Double(current) / Double(steps))
            let eased = t < 0.85 ? (t / 0.85) : (0.96 + (t - 0.85) * 0.04 / 0.15)
            progress = min(1.0, max(0.0, eased))

            if current >= steps {
                timer.invalidate()
                finish()
            }
        }
    }

    private func finish() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) {
            isVisible = false
        }
    }
}

private struct StoneCenterShard: View {
    let index: Int
    let progress: Double

    var body: some View {
        let t = max(0.0, min(1.0, progress))
        let size = CGFloat(10 + (index % 4) * 4)
        let stretch = CGFloat(1.2 + Double(index % 3) * 0.18)
        let local = max(0.15, min(1.0, t + Double(index) * 0.02))

        RoundedRectangle(cornerRadius: 6, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        StoneTheme.accent.opacity(0.95),
                        StoneTheme.accentSoft.opacity(0.75),
                        StoneTheme.accent.opacity(0.55)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: size * stretch, height: size)
            .rotationEffect(.degrees(Double(index * 27) + local * 140))
            .shadow(color: StoneTheme.accentSoft.opacity(0.85), radius: 10, x: 0, y: 0)
            .opacity(0.25 + local * 0.75)
            .scaleEffect(0.85 + local * 0.25)
    }
}
