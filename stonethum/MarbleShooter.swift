import Foundation
import Combine
import CoreGraphics

enum MarbleTone: String, CaseIterable, Codable, Equatable, Hashable {
    case red
    case orange
    case yellow
    case green
    case teal
    case blue
    case purple
    case pink
    case white
    case black

    static func pick(from allowed: [MarbleTone]) -> MarbleTone {
        let pool = allowed.isEmpty ? Array(MarbleTone.allCases) : allowed
        return pool[Int.random(in: 0..<pool.count)]
    }
}

struct MarbleProjectile: Codable, Equatable {
    var id: UUID
    var tone: MarbleTone
    var position: CGPoint
    var velocity: CGVector
    var radius: CGFloat
    var isActive: Bool

    init(tone: MarbleTone, position: CGPoint, velocity: CGVector, radius: CGFloat = 14) {
        self.id = UUID()
        self.tone = tone
        self.position = position
        self.velocity = velocity
        self.radius = radius
        self.isActive = true
    }
}

@MainActor
final class MarbleShooter: ObservableObject {

    @Published private(set) var currentTone: MarbleTone
    @Published private(set) var nextTone: MarbleTone
    @Published private(set) var activeShots: [MarbleProjectile] = []

    @Published var aimAngle: CGFloat = 0
    @Published var power: CGFloat = 980
    @Published var shotRadius: CGFloat = 14

    @Published private(set) var allowedTones: [MarbleTone] = Array(MarbleTone.allCases)

    var onShotCreated: ((MarbleProjectile) -> Void)?
    var onSwap: ((MarbleTone, MarbleTone) -> Void)?
    var onShotExpired: ((UUID) -> Void)?

    private var lifetimeCap: TimeInterval = 2.6
    private var bornAt: [UUID: TimeInterval] = [:]

    init(initialAllowed: [MarbleTone] = Array(MarbleTone.allCases)) {
        let pool = initialAllowed.isEmpty ? Array(MarbleTone.allCases) : initialAllowed
        self.allowedTones = pool
        self.currentTone = MarbleTone.pick(from: pool)
        self.nextTone = MarbleTone.pick(from: pool)
    }

    func setAllowedTones(_ tones: [MarbleTone]) {
        let pool = tones.isEmpty ? Array(MarbleTone.allCases) : tones
        allowedTones = pool
        if pool.contains(currentTone) == false { currentTone = MarbleTone.pick(from: pool) }
        if pool.contains(nextTone) == false { nextTone = MarbleTone.pick(from: pool) }
    }

    func swapTones() {
        let a = currentTone
        let b = nextTone
        currentTone = b
        nextTone = a
        onSwap?(currentTone, nextTone)
    }

    func primeIfNeeded() {
        if allowedTones.contains(currentTone) == false { currentTone = MarbleTone.pick(from: allowedTones) }
        if allowedTones.contains(nextTone) == false { nextTone = MarbleTone.pick(from: allowedTones) }
    }

    func fire(from origin: CGPoint, now: TimeInterval) {
        primeIfNeeded()

        let v = makeVelocity(angle: aimAngle, strength: power)
        var shot = MarbleProjectile(tone: currentTone, position: origin, velocity: v, radius: shotRadius)
        activeShots.append(shot)
        bornAt[shot.id] = now
        onShotCreated?(shot)

        currentTone = nextTone
        nextTone = MarbleTone.pick(from: allowedTones)
    }

    func update(now: TimeInterval, delta: TimeInterval, bounds: CGRect, wallBounce: Bool = true) {
        guard delta > 0 else { return }
        if activeShots.isEmpty { return }

        var next: [MarbleProjectile] = []
        next.reserveCapacity(activeShots.count)

        for var s in activeShots {
            if s.isActive == false { continue }

            s.position.x += s.velocity.dx * delta
            s.position.y += s.velocity.dy * delta

            if wallBounce {
                let left = bounds.minX + s.radius
                let right = bounds.maxX - s.radius
                if s.position.x < left {
                    s.position.x = left
                    s.velocity.dx = abs(s.velocity.dx)
                } else if s.position.x > right {
                    s.position.x = right
                    s.velocity.dx = -abs(s.velocity.dx)
                }
            }

            let born = bornAt[s.id] ?? now
            if (now - born) >= lifetimeCap {
                s.isActive = false
                bornAt.removeValue(forKey: s.id)
                onShotExpired?(s.id)
                continue
            }

            let outTop = s.position.y < (bounds.minY - s.radius * 2)
            let outBottom = s.position.y > (bounds.maxY + s.radius * 2)
            let outLeft = s.position.x < (bounds.minX - s.radius * 2)
            let outRight = s.position.x > (bounds.maxX + s.radius * 2)

            if outTop || outBottom || outLeft || outRight {
                s.isActive = false
                bornAt.removeValue(forKey: s.id)
                onShotExpired?(s.id)
                continue
            }

            next.append(s)
        }

        activeShots = next
    }

    func consumeShot(_ id: UUID) {
        activeShots.removeAll { $0.id == id }
        bornAt.removeValue(forKey: id)
    }

    func clearShots() {
        activeShots.removeAll()
        bornAt.removeAll()
    }

    func setLifetimeCap(_ seconds: TimeInterval) {
        lifetimeCap = max(0.6, seconds)
    }

    func hitTestClosest(to point: CGPoint, maxDistance: CGFloat) -> MarbleProjectile? {
        guard maxDistance > 0 else { return nil }
        var best: MarbleProjectile?
        var bestD = maxDistance

        for s in activeShots where s.isActive {
            let d = hypot(s.position.x - point.x, s.position.y - point.y)
            if d < bestD {
                bestD = d
                best = s
            }
        }
        return best
    }

    private func makeVelocity(angle: CGFloat, strength: CGFloat) -> CGVector {
        let a = angle
        let dx = cos(a) * strength
        let dy = sin(a) * strength
        return CGVector(dx: dx, dy: dy)
    }
}
