//import SwiftUI
//import Combine
//
//struct MarbleScene: View {
//
//    @StateObject private var engine = MarbleEngine()
//    @StateObject private var effects = MarbleEffects()
//    @StateObject private var haptics = MarbleHaptics()
//
//    @State private var size: CGSize = .zero
//    @State private var lastTick: TimeInterval = 0
//    @State private var dragStart: CGPoint?
//    @State private var dragNow: CGPoint?
//    @State private var isTouching: Bool = false
//
//    @State private var fpsGate: Int = 0
//
//    var body: some View {
//        GeometryReader { geo in
//            ZStack {
//                StoneTheme.background
//                    .ignoresSafeArea()
//
//                boardLayer(in: geo.size)
//
//                effectsLayer(in: geo.size)
//
//                hudLayer(in: geo.size)
//
//                touchLayer(in: geo.size)
//            }
//            .onAppear {
//                size = geo.size
//                engine.reset(size: geo.size)
//                lastTick = now()
//            }
//            .onChange(of: geo.size) { v in
//                size = v
//                engine.reset(size: v)
//            }
//            .onReceive(engine.timer) { _ in
//                tick()
//            }
//        }
//    }
//
//    private func boardLayer(in sz: CGSize) -> some View {
//        ZStack {
//            TrackView(track: engine.track)
//
//            ForEach(engine.balls) { ball in
//                BallView(ball: ball)
//            }
//
//            ShooterView(
//                shooter: engine.shooter,
//                aim: aimVector()
//            )
//        }
//        .frame(width: sz.width, height: sz.height)
//        .clipped()
//    }
//
//    private func effectsLayer(in sz: CGSize) -> some View {
//        ZStack {
//            ForEach(effects.events) { e in
//                effects.view(for: e)
//                    .opacity(effects.opacity(for: e))
//            }
//        }
//        .frame(width: sz.width, height: sz.height)
//        .allowsHitTesting(false)
//    }
//
//    private func hudLayer(in sz: CGSize) -> some View {
//        VStack(spacing: 10) {
//            HStack(spacing: 10) {
//                pill("Score", "\(engine.score.total)")
//                pill("Chain", "\(engine.score.chain)")
//                Spacer()
//                pill("Shots", "\(engine.score.shots)")
//            }
//            .padding(.horizontal, 14)
//            .padding(.top, 10)
//
//            Spacer()
//        }
//        .frame(width: sz.width, height: sz.height)
//        .allowsHitTesting(false)
//    }
//
//    private func pill(_ a: String, _ b: String) -> some View {
//        HStack(spacing: 8) {
//            Text(a)
//                .font(StoneTheme.fontCaption())
//                .foregroundColor(StoneTheme.textSecondary)
//            Text(b)
//                .font(StoneTheme.fontBody())
//                .foregroundColor(StoneTheme.textPrimary)
//        }
//        .padding(.horizontal, 12)
//        .padding(.vertical, 8)
//        .background(
//            RoundedRectangle(cornerRadius: 14, style: .continuous)
//                .fill(StoneTheme.surfaceStrong)
//                .overlay(
//                    RoundedRectangle(cornerRadius: 14, style: .continuous)
//                        .stroke(StoneTheme.borderSoft, lineWidth: 1)
//                )
//        )
//        .shadow(color: StoneTheme.shadow, radius: 10, x: 0, y: 6)
//    }
//
//    private func touchLayer(in sz: CGSize) -> some View {
//        Rectangle()
//            .fill(Color.clear)
//            .contentShape(Rectangle())
//            .gesture(
//                DragGesture(minimumDistance: 0, coordinateSpace: .local)
//                    .onChanged { v in
//                        if isTouching == false {
//                            isTouching = true
//                            dragStart = v.startLocation
//                        }
//                        dragNow = v.location
//                    }
//                    .onEnded { v in
//                        dragNow = v.location
//                        fireIfPossible()
//                        isTouching = false
//                        dragStart = nil
//                        dragNow = nil
//                    }
//            )
//            .frame(width: sz.width, height: sz.height)
//    }
//
//    private func aimVector() -> CGVector {
//        let origin = engine.shooter.origin
//        guard let p = dragNow else { return .zero }
//        let dx = p.x - origin.x
//        let dy = p.y - origin.y
//        let v = CGVector(dx: dx, dy: dy)
//        return clampAim(v)
//    }
//
//    private func clampAim(_ v: CGVector) -> CGVector {
//        let minLen: CGFloat = 40
//        let maxLen: CGFloat = 220
//
//        let len = hypot(v.dx, v.dy)
//        if len < 0.001 { return .zero }
//
//        let clamped = min(maxLen, max(minLen, len))
//        let s = clamped / len
//        return CGVector(dx: v.dx * s, dy: v.dy * s)
//    }
//
//    private func fireIfPossible() {
//        let aim = aimVector()
//        guard hypot(aim.dx, aim.dy) > 0 else { return }
//
//        let result = engine.fire(aim: aim)
//        haptics.onFire()
//
//        if result.didLaunch {
//            effects.emit(.sparkle, at: engine.shooter.origin, power: 0.9)
//        }
//    }
//
//    private func tick() {
//        let t = now()
//        if lastTick == 0 { lastTick = t }
//        let dt = min(1.0 / 20.0, max(0.0, t - lastTick))
//        lastTick = t
//
//        let events = engine.step(dt: dt)
//
//        if events.isEmpty == false {
//            for e in events {
//                handle(e)
//            }
//        }
//
//        fpsGate &+= 1
//        if fpsGate % 7 == 0 {
//            engine.trim()
//        }
//    }
//
//    private func handle(_ e: MarbleEngine.Event) {
//        switch e {
//        case .match(let p, let size, let chain):
//            effects.emitMatch(size: size, at: p, chain: chain)
//            haptics.onMatch(size: size, chain: chain)
//
//        case .pop(let p):
//            effects.emitPop(at: p)
//            haptics.onPop()
//
//        case .shock(let p):
//            effects.emitShock(at: p)
//            haptics.onShock()
//
//        case .insert(let p):
//            effects.emit(.ring, at: p, power: 0.8)
//
//        case .bounce(let p):
//            effects.emit(.sparkle, at: p, power: 0.6)
//        }
//    }
//
//    private func now() -> TimeInterval {
//        Date().timeIntervalSinceReferenceDate
//    }
//}
//
//private struct TrackView: View {
//    let track: MarbleTrack
//
//    var body: some View {
//        ZStack {
//            Path { path in
//                guard track.points.count >= 2 else { return }
//                path.move(to: track.points[0])
//                for p in track.points.dropFirst() {
//                    path.addLine(to: p)
//                }
//            }
//            .stroke(StoneTheme.borderSoft.opacity(0.65), style: StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round))
//            .shadow(color: StoneTheme.shadow.opacity(0.65), radius: 10, x: 0, y: 6)
//
//            Path { path in
//                guard track.points.count >= 2 else { return }
//                path.move(to: track.points[0])
//                for p in track.points.dropFirst() {
//                    path.addLine(to: p)
//                }
//            }
//            .stroke(StoneTheme.surfaceStrong.opacity(0.85), style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
//        }
//        .ignoresSafeArea()
//    }
//}
//
//private struct BallView: View {
//    let ball: MarbleBall
//
//    var body: some View {
//        Circle()
//            .fill(ball.color)
//            .frame(width: ball.radius * 2, height: ball.radius * 2)
//            .overlay(
//                Circle()
//                    .stroke(Color.white.opacity(0.22), lineWidth: 1)
//            )
//            .shadow(color: StoneTheme.shadow.opacity(0.8), radius: 10, x: 0, y: 7)
//            .position(ball.position)
//    }
//}
//
//private struct ShooterView: View {
//    let shooter: MarbleShooter
//    let aim: CGVector
//
//    var body: some View {
//        ZStack {
//            Circle()
//                .fill(StoneTheme.surfaceStrong)
//                .frame(width: 44, height: 44)
//                .overlay(
//                    Circle().stroke(StoneTheme.borderSoft, lineWidth: 1)
//                )
//                .shadow(color: StoneTheme.shadow, radius: 12, x: 0, y: 8)
//                .position(shooter.origin)
//
//            if hypot(aim.dx, aim.dy) > 0 {
//                Path { p in
//                    p.move(to: shooter.origin)
//                    p.addLine(to: CGPoint(x: shooter.origin.x + aim.dx, y: shooter.origin.y + aim.dy))
//                }
//                .stroke(Color.white.opacity(0.35), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
//                .shadow(color: StoneTheme.glow.opacity(0.6), radius: 10, x: 0, y: 0)
//            }
//
//            Circle()
//                .fill(shooter.nextColor)
//                .frame(width: 18, height: 18)
//                .overlay(Circle().stroke(Color.white.opacity(0.22), lineWidth: 1))
//                .shadow(color: StoneTheme.shadow.opacity(0.6), radius: 8, x: 0, y: 6)
//                .position(CGPoint(x: shooter.origin.x, y: shooter.origin.y - 30))
//        }
//        .allowsHitTesting(false)
//    }
//}
