import Foundation
import Combine

@MainActor
final class MarbleScoring: ObservableObject {

    struct Snapshot: Equatable {
        var score: Int
        var chain: Int
        var bestChain: Int
        var cleared: Int
        var shots: Int
        var accuracy: Double
    }

    @Published private(set) var score: Int = 0
    @Published private(set) var chain: Int = 0
    @Published private(set) var bestChain: Int = 0
    @Published private(set) var cleared: Int = 0
    @Published private(set) var shots: Int = 0

    @Published private(set) var lastAward: Int = 0
    @Published private(set) var lastReason: String = ""

    var basePerClear: Int = 10
    var chainBonusStep: Int = 6
    var megaRunBonus: Int = 20

    var perfectShotBonus: Int = 8
    var missPenalty: Int = 3

    func reset() {
        score = 0
        chain = 0
        bestChain = 0
        cleared = 0
        shots = 0
        lastAward = 0
        lastReason = ""
    }

    func snapshot() -> Snapshot {
        Snapshot(
            score: score,
            chain: chain,
            bestChain: bestChain,
            cleared: cleared,
            shots: shots,
            accuracy: accuracy()
        )
    }

    func registerShot() {
        shots += 1
        lastAward = 0
        lastReason = ""
    }

    func registerMiss() {
        lastReason = "miss"
        let p = max(0, missPenalty)
        if p > 0 {
            score = max(0, score - p)
            lastAward = -p
        } else {
            lastAward = 0
        }
        chain = 0
    }

    func registerClear(count removed: Int, minRun: Int = 3) {
        guard removed > 0 else { return }

        cleared += removed

        chain += 1
        if chain > bestChain { bestChain = chain }

        var award = basePerClear * removed
        award += chainBonusStep * max(0, chain - 1)

        if removed >= max(minRun + 2, 5) {
            award += megaRunBonus
        }

        score += max(0, award)
        lastAward = award
        lastReason = "clear"
    }

    func registerPerfectShot() {
        lastReason = "perfect"
        let a = max(0, perfectShotBonus)
        score += a
        lastAward = a
    }

    func accuracy() -> Double {
        guard shots > 0 else { return 0 }
        return min(1.0, max(0.0, Double(cleared) / Double(shots * 3)))
    }

    func gradeLabel() -> String {
        let s = score
        if s >= 1500 { return "stellar" }
        if s >= 900 { return "sharp" }
        if s >= 500 { return "steady" }
        if s >= 200 { return "warm" }
        return "fresh"
    }
}
