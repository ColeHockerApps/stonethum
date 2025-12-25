//import Foundation
//import Combine
//import CoreGraphics
//
//struct MarbleMatch: Codable, Equatable {
//    var tone: MarbleTone
//    var indices: [Int]
//}
//
//struct MarbleDrop: Codable, Equatable {
//    var index: Int
//    var tone: MarbleTone
//    var position: CGPoint
//    var velocity: CGVector
//    var radius: CGFloat
//
//    init(index: Int, tone: MarbleTone, position: CGPoint, velocity: CGVector, radius: CGFloat = 14) {
//        self.index = index
//        self.tone = tone
//        self.position = position
//        self.velocity = velocity
//        self.radius = radius
//    }
//}
//
////@MainActor
////final class MarbleMatchResolver: ObservableObject {
////
////    @Published private(set) var lastMatches: [MarbleMatch] = []
////    @Published private(set) var lastDrops: [MarbleDrop] = []
////
////    @Published var minRun: Int = 3
////    @Published var dropKick: CGFloat = 520
////    @Published var gravity: CGFloat = 1100
////
////    func clear() {
////        lastMatches = []
////        lastDrops = []
////    }
////
//////    func resolve(
//////        track: MarbleTrack,
//////        originIndex: Int,
//////        detachedRadius: CGFloat = 14,
//////        now: TimeInterval = 0
//////    ) -> (removed: [Int], drops: [MarbleDrop]) {
////
////        lastMatches = []
////        lastDrops = []
////
//////        guard track.count > 0 else { return ([], []) }
//////        guard originIndex >= 0 && originIndex < track.count else { return ([], []) }
//////        guard let tone = track.tone(at: originIndex) else { return ([], []) }
////
//////        let run = contiguousRun(track: track, from: originIndex, tone: tone)
//////        guard run.count >= minRun else { return ([], []) }
////
////      //  lastMatches = [MarbleMatch(tone: tone, indices: run)]
////
////        //var removeSet = Set(run)
////       // let before = track.snapshot()
////
////      //  let keptIndices = before.indices.filter { removeSet.contains($0) == false }
////       // let removed = run.sorted()
////
////       // let connected = track.connectedIndices()
////
//////        let floating = keptIndices.filter { connected.contains($0) == false }
//////        if floating.isEmpty == false {
//////            for i in floating { removeSet.insert(i) }
//////        }
////
//////        var drops: [MarbleDrop] = []
//////        drops.reserveCapacity(floating.count)
////
//////        for i in floating {
//////            let t = before[i].tone
//////            let p = before[i].position
//////            let jitterX = CGFloat.random(in: -0.18...0.18)
//////            let v = CGVector(
//////                dx: jitterX * dropKick,
//////                dy: -CGFloat.random(in: 0.05...0.22) * dropKick
//////            )
//////            drops.append(MarbleDrop(index: i, tone: t, position: p, velocity: v, radius: detachedRadius))
//////        }
////
//////        lastDrops = drops
////
////        return (Array(removeSet).sorted(), drops)
////    }
//
//    func updateDrops(_ drops: inout [MarbleDrop], delta: TimeInterval) {
//        guard delta > 0 else { return }
//        if drops.isEmpty { return }
//
//        for i in drops.indices {
//            //drops[i].velocity.dy += gravity * delta
//            drops[i].position.x += drops[i].velocity.dx * delta
//            drops[i].position.y += drops[i].velocity.dy * delta
//        }
//    }
//
//    func trimDrops(_ drops: inout [MarbleDrop], bounds: CGRect) {
//        drops.removeAll { d in
//            let outBottom = d.position.y > (bounds.maxY + d.radius * 3)
//            let outLeft = d.position.x < (bounds.minX - d.radius * 3)
//            let outRight = d.position.x > (bounds.maxX + d.radius * 3)
//            return outBottom || outLeft || outRight
//        }
//    }
//
//    private func contiguousRun(track: MarbleTrack, from index: Int, tone: MarbleTone) -> [Int] {
//        var left = index
//        var right = index
//
//        while left - 1 >= 0, track.tone(at: left - 1) == tone { left -= 1 }
//        while right + 1 < track.count, track.tone(at: right + 1) == tone { right += 1 }
//
//        if left == right { return [index] }
//        return Array(left...right)
//    }
//}
