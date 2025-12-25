import Foundation
import Combine
import SwiftUI

@MainActor
final class MarbleEffects: ObservableObject {

    enum Kind: Equatable {
        case pop
        case match3
        case match4
        case match5
        case chain
        case burst
        case sparkle
        case shock
    }

    struct Event: Identifiable, Equatable {
        let id: UUID
        let kind: Kind
        let at: CGPoint
        let power: Double
        let createdAt: TimeInterval
        let ttl: TimeInterval
    }

    @Published private(set) var events: [Event] = []

    private var clock: (() -> TimeInterval)?
    private var timer: Timer?

    init() {
        clock = { Date().timeIntervalSinceReferenceDate }
    }

    func setClock(_ block: @escaping () -> TimeInterval) {
        clock = block
    }

    func reset() {
        events.removeAll()
    }

    func emit(_ kind: Kind, at point: CGPoint, power: Double = 1.0) {
        let t = now()
        let p = clamp(power, 0.1, 2.5)
        let ttl = ttlFor(kind: kind, power: p)

        let e = Event(
            id: UUID(),
            kind: kind,
            at: point,
            power: p,
            createdAt: t,
            ttl: ttl
        )

        events.append(e)
        ensureTimer()
        purgeExpired()
    }

    func emitMatch(size: Int, at point: CGPoint, chain: Int) {
        let k: Kind
        if size >= 5 { k = .match5 }
        else if size == 4 { k = .match4 }
        else { k = .match3 }

        emit(k, at: point, power: 1.0 + Double(max(0, chain - 1)) * 0.12)

        if chain >= 2 {
            emit(.chain, at: point, power: 0.9 + Double(chain) * 0.08)
        }

        if size >= 5 {
            emit(.burst, at: point, power: 1.2)
        }
    }

    func emitPop(at point: CGPoint) {
        emit(.pop, at: point, power: 0.85)
    }

    func emitShock(at point: CGPoint) {
        emit(.shock, at: point, power: 1.0)
    }

    func emitSparkle(at point: CGPoint) {
        emit(.sparkle, at: point, power: 0.7)
    }

    func view(for event: Event) -> AnyView {
        switch event.kind {
        case .pop:
            return AnyView(PopPuff(at: event.at, power: event.power, ttl: event.ttl))
        case .match3:
            return AnyView(RingFlash(at: event.at, power: event.power, ttl: event.ttl, weight: 3))
        case .match4:
            return AnyView(RingFlash(at: event.at, power: event.power, ttl: event.ttl, weight: 4))
        case .match5:
            return AnyView(StarBurst(at: event.at, power: event.power, ttl: event.ttl))
        case .chain:
            return AnyView(ChainWave(at: event.at, power: event.power, ttl: event.ttl))
        case .burst:
            return AnyView(StarBurst(at: event.at, power: event.power, ttl: event.ttl))
        case .sparkle:
            return AnyView(SparkleDot(at: event.at, power: event.power, ttl: event.ttl))
        case .shock:
            return AnyView(ShockRipple(at: event.at, power: event.power, ttl: event.ttl))
        }
    }

    func opacity(for event: Event) -> Double {
        let t = now()
        let age = t - event.createdAt
        if age <= 0 { return 1 }
        if age >= event.ttl { return 0 }
        let x = age / event.ttl
        return 1.0 - x
    }

    private func now() -> TimeInterval {
        (clock ?? { Date().timeIntervalSinceReferenceDate })()
    }

    private func ttlFor(kind: Kind, power: Double) -> TimeInterval {
        let base: TimeInterval
        switch kind {
        case .pop: base = 0.22
        case .match3: base = 0.34
        case .match4: base = 0.40
        case .match5: base = 0.52
        case .chain: base = 0.46
        case .burst: base = 0.54
        case .sparkle: base = 0.38
        case .shock: base = 0.44
        }
        return base * (0.95 + 0.18 * power)
    }

    private func ensureTimer() {
        guard timer == nil else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.purgeExpired()
        }
        if let timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    private func purgeExpired() {
        let t = now()
        events.removeAll { (t - $0.createdAt) >= $0.ttl }
        if events.isEmpty {
            timer?.invalidate()
            timer = nil
        }
    }

    private func clamp(_ x: Double, _ a: Double, _ b: Double) -> Double {
        min(b, max(a, x))
    }
}

private struct PopPuff: View {
    let at: CGPoint
    let power: Double
    let ttl: TimeInterval

    @State private var grow: Bool = false

    var body: some View {
        Circle()
            .fill(StoneTheme.accent.opacity(0.22))
            .frame(width: 10, height: 10)
            .scaleEffect(grow ? (1.9 + power * 0.6) : 0.2)
            .opacity(grow ? 0.0 : 0.9)
            .position(at)
            .onAppear {
                withAnimation(.easeOut(duration: ttl)) {
                    grow = true
                }
            }
    }
}

private struct RingFlash: View {
    let at: CGPoint
    let power: Double
    let ttl: TimeInterval
    let weight: CGFloat

    @State private var go: Bool = false

    var body: some View {
        Circle()
            .stroke(StoneTheme.accent.opacity(0.95), lineWidth: weight)
            .frame(width: 10, height: 10)
            .scaleEffect(go ? (2.4 + power * 0.55) : 0.15)
            .opacity(go ? 0.0 : 0.9)
            .position(at)
            .onAppear {
                withAnimation(.easeOut(duration: ttl)) {
                    go = true
                }
            }
    }
}

private struct StarBurst: View {
    let at: CGPoint
    let power: Double
    let ttl: TimeInterval

    @State private var go: Bool = false

    var body: some View {
        ZStack {
            ForEach(0..<8, id: \.self) { i in
                Capsule(style: .continuous)
                    .fill(StoneTheme.accent.opacity(0.9))
                    .frame(width: 3, height: 14)
                    .offset(y: -14)
                    .rotationEffect(.degrees(Double(i) * 45))
                    .opacity(go ? 0.0 : 0.9)
            }
        }
        .scaleEffect(go ? (1.8 + power * 0.55) : 0.35)
        .position(at)
        .onAppear {
            withAnimation(.easeOut(duration: ttl)) {
                go = true
            }
        }
    }
}

private struct ChainWave: View {
    let at: CGPoint
    let power: Double
    let ttl: TimeInterval

    @State private var go: Bool = false

    var body: some View {
        Circle()
            .stroke(StoneTheme.glow.opacity(0.85), lineWidth: 2)
            .frame(width: 18, height: 18)
            .scaleEffect(go ? (3.0 + power * 0.8) : 0.35)
            .opacity(go ? 0.0 : 0.75)
            .position(at)
            .onAppear {
                withAnimation(.easeOut(duration: ttl)) {
                    go = true
                }
            }
    }
}

private struct SparkleDot: View {
    let at: CGPoint
    let power: Double
    let ttl: TimeInterval

    @State private var go: Bool = false

    var body: some View {
        Circle()
            .fill(Color.white.opacity(0.9))
            .frame(width: 6, height: 6)
            .shadow(color: StoneTheme.glow.opacity(0.8), radius: 10, x: 0, y: 0)
            .scaleEffect(go ? (0.6 + power * 0.4) : 0.2)
            .opacity(go ? 0.0 : 1.0)
            .position(at)
            .onAppear {
                withAnimation(.easeOut(duration: ttl)) {
                    go = true
                }
            }
    }
}

private struct ShockRipple: View {
    let at: CGPoint
    let power: Double
    let ttl: TimeInterval

    @State private var go: Bool = false

    var body: some View {
        Circle()
            .stroke(Color.white.opacity(0.75), lineWidth: 1.5)
            .frame(width: 14, height: 14)
            .scaleEffect(go ? (3.2 + power * 0.9) : 0.25)
            .opacity(go ? 0.0 : 0.9)
            .position(at)
            .onAppear {
                withAnimation(.easeOut(duration: ttl)) {
                    go = true
                }
            }
    }
}
