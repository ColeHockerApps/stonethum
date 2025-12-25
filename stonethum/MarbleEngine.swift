import Foundation
import Combine
import CoreGraphics

@MainActor
final class MarbleEngine: ObservableObject {

    enum Phase: Equatable {
        case idle
        case aiming
        case firing
        case resolving
        case win
        case lose
    }

    enum MarbleColor: CaseIterable, Codable, Equatable {
        case red
        case blue
        case green
        case yellow
        case purple
        case cyan

        static func random(_ rng: inout RandomNumberGenerator, palette: [MarbleColor]) -> MarbleColor {
            let p = palette.isEmpty ? Array(MarbleColor.allCases) : palette
            let i = Int.random(in: 0..<p.count, using: &rng)
            return p[i]
        }
    }

    struct Marble: Identifiable, Codable, Equatable {
        let id: UUID
        var color: MarbleColor
        var t: CGFloat
        var radius: CGFloat

        init(color: MarbleColor, t: CGFloat, radius: CGFloat) {
            self.id = UUID()
            self.color = color
            self.t = t
            self.radius = radius
        }
    }

    struct Projectile: Identifiable, Codable, Equatable {
        let id: UUID
        var color: MarbleColor
        var position: CGPoint
        var velocity: CGVector
        var radius: CGFloat
        var isActive: Bool

        init(color: MarbleColor, position: CGPoint, velocity: CGVector, radius: CGFloat) {
            self.id = UUID()
            self.color = color
            self.position = position
            self.velocity = velocity
            self.radius = radius
            self.isActive = true
        }
    }

    struct ShooterState: Codable, Equatable {
        var position: CGPoint
        var aimAngle: CGFloat
        var muzzleSpeed: CGFloat
        var current: MarbleColor
        var next: MarbleColor
    }

    struct Track: Codable, Equatable {
        var length: CGFloat
        var points: [CGPoint]
    }

    @Published private(set) var phase: Phase = .idle
    @Published private(set) var score: Int = 0
    @Published private(set) var streak: Int = 0
    @Published private(set) var chain: [Marble] = []
    @Published private(set) var projectile: Projectile? = nil
    @Published private(set) var shooter: ShooterState
    @Published private(set) var track: Track

    @Published var isHapticsEnabled: Bool = true

    private var lastTime: CFTimeInterval = 0
    private var rng: any RandomNumberGenerator = SystemRandomNumberGenerator()

    private var palette: [MarbleColor] = Array(MarbleColor.allCases)
    private var baseRadius: CGFloat = 16
    private var spacing: CGFloat = 2
    private var chainSpeed: CGFloat = 92
    private var maxChainT: CGFloat = 1.0
    private var loseT: CGFloat = 1.0
    private var winWhenEmpty: Bool = true

    private var pendingResolve: Bool = false
    private var resolveCooldown: CFTimeInterval = 0

    init() {
        let defaultTrack = MarbleEngine.makeDefaultTrack()
        self.track = defaultTrack
        self.shooter = ShooterState(
            position: MarbleEngine.defaultShooterPosition(for: defaultTrack),
            aimAngle: -.pi / 2,
            muzzleSpeed: 720,
            current: .red,
            next: .blue
        )
    }

    func configure(
        trackPoints: [CGPoint]? = nil,
        palette: [MarbleColor]? = nil,
        marbleRadius: CGFloat? = nil,
        spacing: CGFloat? = nil,
        chainSpeed: CGFloat? = nil
    ) {
        if let trackPoints, trackPoints.count >= 2 {
            let t = MarbleEngine.makeTrack(points: trackPoints)
            self.track = t
            self.shooter.position = MarbleEngine.defaultShooterPosition(for: t)
        }
        if let palette, palette.isEmpty == false {
            self.palette = palette
        }
        if let marbleRadius {
            self.baseRadius = marbleRadius
        }
        if let spacing {
            self.spacing = spacing
        }
        if let chainSpeed {
            self.chainSpeed = chainSpeed
        }
    }

    func start(seedChainCount: Int = 28) {
        score = 0
        streak = 0
        projectile = nil
        pendingResolve = false
        resolveCooldown = 0
        phase = .idle
        lastTime = 0

        var local = SystemRandomNumberGenerator()
        rng = local

        let count = max(3, seedChainCount)
        chain = buildSeedChain(count: count)

        var g = SystemRandomNumberGenerator()
//        let a = MarbleColor.random(&g, palette: palette)
//        let b = MarbleColor.random(&g, palette: palette)
//        shooter.current = a
//        shooter.next = b
        shooter.aimAngle = -.pi / 2

        phase = .aiming
    }

    func stop() {
        phase = .idle
        projectile = nil
        pendingResolve = false
        resolveCooldown = 0
    }

    func setAimAngle(_ angle: CGFloat) {
        guard phase == .aiming || phase == .firing else { return }
        shooter.aimAngle = normalizeAngle(angle)
    }

    func setAimTarget(_ point: CGPoint) {
        guard phase == .aiming || phase == .firing else { return }
        let v = CGVector(dx: point.x - shooter.position.x, dy: point.y - shooter.position.y)
        shooter.aimAngle = atan2(v.dy, v.dx)
    }

    func fire() {
        guard phase == .aiming else { return }
        guard projectile == nil || projectile?.isActive == false else { return }

        let dir = CGVector(dx: cos(shooter.aimAngle), dy: sin(shooter.aimAngle))
        let vel = CGVector(dx: dir.dx * shooter.muzzleSpeed, dy: dir.dy * shooter.muzzleSpeed)
        projectile = Projectile(
            color: shooter.current,
            position: shooter.position,
            velocity: vel,
            radius: baseRadius
        )

        shooter.current = shooter.next
        var g = SystemRandomNumberGenerator()
      //  shooter.next = MarbleColor.random(&g, palette: palette)

        phase = .firing
    }

    func swapAmmo() {
        guard phase == .aiming else { return }
        let a = shooter.current
        shooter.current = shooter.next
        shooter.next = a
    }

    func tick(now: CFTimeInterval) {
        if lastTime == 0 {
            lastTime = now
            return
        }
        let dt = max(0, min(1.0 / 20.0, now - lastTime))
        lastTime = now
        step(dt: dt)
    }

    func step(dt: CFTimeInterval) {
        guard phase != .idle && phase != .win && phase != .lose else { return }

        if resolveCooldown > 0 {
            resolveCooldown = max(0, resolveCooldown - dt)
        }

        advanceChain(dt: dt)
        advanceProjectile(dt: dt)

        if pendingResolve, resolveCooldown == 0 {
            pendingResolve = false
            resolveAfterInsertion()
        }

        checkEndConditions()
    }

    func resetRun() {
        start(seedChainCount: 28)
    }

    func currentMarblePositions() -> [(UUID, CGPoint, MarbleColor, CGFloat)] {
        chain.map { m in
            let p = pointOnTrack(t: m.t)
            return (m.id, p, m.color, m.radius)
        }
    }

    func currentProjectileState() -> (UUID, CGPoint, MarbleColor, CGFloat)? {
        guard let p = projectile, p.isActive else { return nil }
        return (p.id, p.position, p.color, p.radius)
    }

    func trackPolyline() -> [CGPoint] {
        track.points
    }

    private func buildSeedChain(count: Int) -> [Marble] {
        var g = SystemRandomNumberGenerator()
        let r = baseRadius
        let stepT = tStepForSpacing(radius: r, spacing: spacing)
        let startT: CGFloat = 0.08

        var list: [Marble] = []
        for i in 0..<count {
            let t = startT - CGFloat(i) * stepT
           // let c = MarbleColor.random(&g, palette: palette)
           // list.append(Marble(color: c, t: t, radius: r))
        }

        list.sort { $0.t < $1.t }
        normalizeChainSpacing(&list)
        return list
    }

    private func advanceChain(dt: CFTimeInterval) {
        guard chain.isEmpty == false else { return }

        let delta = CGFloat(chainSpeed) * CGFloat(dt)
        let dtT = delta / max(1, track.length)

        for i in chain.indices {
            chain[i].t += dtT
        }

        normalizeChainSpacing(&chain)
    }

    private func advanceProjectile(dt: CFTimeInterval) {
        guard var p = projectile, p.isActive else {
            if phase == .firing {
                phase = .aiming
            }
            return
        }

        p.position.x += p.velocity.dx * CGFloat(dt)
        p.position.y += p.velocity.dy * CGFloat(dt)

        if !isOnReasonableBounds(p.position) {
            p.isActive = false
            projectile = p
            phase = .aiming
            return
        }

        if let hit = detectHit(projectile: p) {
            p.isActive = false
            projectile = p
            insertProjectile(color: p.color, hitIndex: hit.index, insertAfter: hit.insertAfter, impactPoint: hit.point)
            phase = .resolving
            return
        }

        projectile = p
    }

    private func detectHit(projectile p: Projectile) -> (index: Int, insertAfter: Bool, point: CGPoint)? {
        guard chain.isEmpty == false else { return nil }

        var bestIndex: Int? = nil
        var bestDist: CGFloat = .greatestFiniteMagnitude
        var bestPoint: CGPoint = .zero

        for i in chain.indices {
            let m = chain[i]
            let pos = pointOnTrack(t: m.t)
            let d = hypot(p.position.x - pos.x, p.position.y - pos.y)
            let threshold = (p.radius + m.radius) * 0.98
            if d <= threshold, d < bestDist {
                bestDist = d
                bestIndex = i
                bestPoint = pos
            }
        }

        guard let idx = bestIndex else { return nil }

        let mPos = pointOnTrack(t: chain[idx].t)
        let dir = CGVector(dx: p.position.x - mPos.x, dy: p.position.y - mPos.y)
        let tangent = trackTangent(at: chain[idx].t)

        let cross = dir.dx * tangent.dy - dir.dy * tangent.dx
        let insertAfter = cross < 0
        return (idx, insertAfter, bestPoint)
    }

    private func insertProjectile(color: MarbleColor, hitIndex: Int, insertAfter: Bool, impactPoint: CGPoint) {
        let r = baseRadius
        let stepT = tStepForSpacing(radius: r, spacing: spacing)

        let targetT = chain[hitIndex].t
        let newT: CGFloat

        if insertAfter {
            newT = targetT + stepT
        } else {
            newT = targetT - stepT
        }

        var new = Marble(color: color, t: newT, radius: r)

        if chain.isEmpty {
            new.t = 0.08
            chain = [new]
        } else {
            let insertIndex = insertAfter ? min(chain.count, hitIndex + 1) : max(0, hitIndex)
            chain.insert(new, at: insertIndex)
        }

        normalizeChainSpacing(&chain)

        pendingResolve = true
        resolveCooldown = 0.06
    }

    private func resolveAfterInsertion() {
        guard chain.isEmpty == false else {
            phase = .aiming
            return
        }

        var anyRemoved = false
        var removedTotal = 0

        while true {
            guard let match = findFirstMatch(minCount: 3) else { break }
            let removed = removeMatch(range: match)
            removedTotal += removed
            anyRemoved = anyRemoved || (removed > 0)

            compactGaps()
            if chain.isEmpty { break }
        }

        if anyRemoved {
            streak = min(999, streak + 1)
            score += scoringForRemoved(count: removedTotal, streak: streak)
        } else {
            streak = 0
        }

        phase = .aiming
    }

    private func findFirstMatch(minCount: Int) -> Range<Int>? {
        guard chain.count >= minCount else { return nil }

        var i = 0
        while i < chain.count {
            let c = chain[i].color
            var j = i + 1
            while j < chain.count, chain[j].color == c {
                j += 1
            }
            let count = j - i
            if count >= minCount {
                return i..<j
            }
            i = j
        }
        return nil
    }

    private func removeMatch(range: Range<Int>) -> Int {
        let removed = range.count
        chain.removeSubrange(range)
        return removed
    }

    private func compactGaps() {
        normalizeChainSpacing(&chain)
    }

    private func scoringForRemoved(count: Int, streak: Int) -> Int {
        let base = max(0, count) * 10
        let bonus = max(0, count - 3) * 6
        let mult = 1 + min(6, max(0, streak - 1))
        return (base + bonus) * mult
    }

    private func checkEndConditions() {
        if chain.isEmpty, winWhenEmpty {
            phase = .win
            return
        }

        if let last = chain.last, last.t >= loseT {
            phase = .lose
            return
        }
    }

    private func normalizeChainSpacing(_ list: inout [Marble]) {
        guard list.isEmpty == false else { return }

        list.sort { $0.t < $1.t }

        let stepT = tStepForSpacing(radius: baseRadius, spacing: spacing)

        for i in 1..<list.count {
            let prev = list[i - 1].t
            let want = prev + stepT
            if list[i].t < want {
                list[i].t = want
            }
        }
    }

    private func tStepForSpacing(radius: CGFloat, spacing: CGFloat) -> CGFloat {
        let d = max(1, (radius * 2) + spacing)
        let t = d / max(1, track.length)
        return t
    }

    private func pointOnTrack(t: CGFloat) -> CGPoint {
        let tt = max(0, min(maxChainT, t))
        return interpolatePolyline(points: track.points, at: tt)
    }

    private func trackTangent(at t: CGFloat) -> CGVector {
        let eps: CGFloat = 0.0025
        let a = interpolatePolyline(points: track.points, at: max(0, min(1, t - eps)))
        let b = interpolatePolyline(points: track.points, at: max(0, min(1, t + eps)))
        let v = CGVector(dx: b.x - a.x, dy: b.y - a.y)
        let len = max(0.0001, hypot(v.dx, v.dy))
        return CGVector(dx: v.dx / len, dy: v.dy / len)
    }

    private func interpolatePolyline(points: [CGPoint], at t: CGFloat) -> CGPoint {
        guard points.count >= 2 else { return points.first ?? .zero }

        let tt = max(0, min(1, t))
        let lengths = polylineSegmentLengths(points)
        let total = max(0.0001, lengths.reduce(0, +))
        let dist = tt * total

        var acc: CGFloat = 0
        for i in 0..<(points.count - 1) {
            let seg = lengths[i]
            if acc + seg >= dist {
                let local = (dist - acc) / max(0.0001, seg)
                let a = points[i]
                let b = points[i + 1]
                return CGPoint(
                    x: a.x + (b.x - a.x) * local,
                    y: a.y + (b.y - a.y) * local
                )
            }
            acc += seg
        }
        return points.last ?? .zero
    }

    private func polylineSegmentLengths(_ points: [CGPoint]) -> [CGFloat] {
        guard points.count >= 2 else { return [] }
        var out: [CGFloat] = []
        out.reserveCapacity(points.count - 1)
        for i in 0..<(points.count - 1) {
            let a = points[i]
            let b = points[i + 1]
            out.append(hypot(b.x - a.x, b.y - a.y))
        }
        return out
    }

    private func isOnReasonableBounds(_ p: CGPoint) -> Bool {
        let minX: CGFloat = -2400
        let maxX: CGFloat = 2400
        let minY: CGFloat = -2400
        let maxY: CGFloat = 2400
        return p.x >= minX && p.x <= maxX && p.y >= minY && p.y <= maxY
    }

    private func normalizeAngle(_ a: CGFloat) -> CGFloat {
        var v = a
        while v <= -.pi { v += 2 * .pi }
        while v > .pi { v -= 2 * .pi }
        return v
    }

    static func makeDefaultTrack() -> Track {
        let pts: [CGPoint] = [
            CGPoint(x: -260, y: -380),
            CGPoint(x:  160, y: -380),
            CGPoint(x:  240, y: -260),
            CGPoint(x:  240, y:   40),
            CGPoint(x:  120, y:  190),
            CGPoint(x: -120, y:  190),
            CGPoint(x: -240, y:   20),
            CGPoint(x: -180, y: -140),
            CGPoint(x:   40, y: -140),
            CGPoint(x:  160, y:  -20),
            CGPoint(x:   60, y:  120),
            CGPoint(x: -120, y:   90)
        ]
        return makeTrack(points: pts)
    }

    static func makeTrack(points: [CGPoint]) -> Track {
        let lengths: [CGFloat] = {
            guard points.count >= 2 else { return [] }
            var out: [CGFloat] = []
            out.reserveCapacity(points.count - 1)
            for i in 0..<(points.count - 1) {
                out.append(hypot(points[i + 1].x - points[i].x, points[i + 1].y - points[i].y))
            }
            return out
        }()
        let total = max(1, lengths.reduce(0, +))
        return Track(length: total, points: points)
    }

    static func defaultShooterPosition(for track: Track) -> CGPoint {
        guard track.points.count >= 2 else { return .zero }
        let mid = track.points[track.points.count / 2]
        return CGPoint(x: mid.x, y: mid.y + 260)
    }
}
