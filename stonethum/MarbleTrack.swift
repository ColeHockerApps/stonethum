import Foundation
import Combine
import CoreGraphics

struct MarbleTrack: Codable, Equatable {

    struct Sample: Equatable {
        let point: CGPoint
        let tangent: CGVector
        let distance: CGFloat
    }

    var points: [CGPoint]
    var length: CGFloat

    init(points: [CGPoint]) {
        self.points = points
        self.length = MarbleTrack.computeLength(points)
    }

    func point(at progress: CGFloat) -> CGPoint {
        sample(at: progress).point
    }

    func tangent(at progress: CGFloat) -> CGVector {
        sample(at: progress).tangent
    }

    func sample(at progress: CGFloat) -> Sample {
        guard points.count >= 2 else {
            return Sample(point: points.first ?? .zero, tangent: CGVector(dx: 1, dy: 0), distance: 0)
        }

        let t = clamp(progress, 0, 1)
        let segLens = MarbleTrack.segmentLengths(points)
        let total = max(0.0001, segLens.reduce(0, +))
        let dist = t * total

        var acc: CGFloat = 0
        for i in 0..<(points.count - 1) {
            let seg = segLens[i]
            if acc + seg >= dist {
                let local = (dist - acc) / max(0.0001, seg)
                let a = points[i]
                let b = points[i + 1]
                let p = CGPoint(x: a.x + (b.x - a.x) * local, y: a.y + (b.y - a.y) * local)

                let vx = b.x - a.x
                let vy = b.y - a.y
                let vlen = max(0.0001, hypot(vx, vy))
                let tan = CGVector(dx: vx / vlen, dy: vy / vlen)

                return Sample(point: p, tangent: tan, distance: dist)
            }
            acc += seg
        }

        let a = points[points.count - 2]
        let b = points[points.count - 1]
        let vx = b.x - a.x
        let vy = b.y - a.y
        let vlen = max(0.0001, hypot(vx, vy))
        let tan = CGVector(dx: vx / vlen, dy: vy / vlen)
        return Sample(point: b, tangent: tan, distance: total)
    }

    func rescaled(toFit size: CGSize, padding: CGFloat = 24) -> MarbleTrack {
        guard points.count >= 2 else { return self }

        let rect = bounds()
        let w = max(1, rect.width)
        let h = max(1, rect.height)

        let targetW = max(1, size.width - padding * 2)
        let targetH = max(1, size.height - padding * 2)

        let s = min(targetW / w, targetH / h)

        let cx = rect.midX
        let cy = rect.midY

        let tx = size.width * 0.5
        let ty = size.height * 0.5

        let out = points.map { p -> CGPoint in
            let x = (p.x - cx) * s + tx
            let y = (p.y - cy) * s + ty
            return CGPoint(x: x, y: y)
        }

        return MarbleTrack(points: out)
    }

    func bounds() -> CGRect {
        guard let first = points.first else { return .zero }
        var minX = first.x
        var maxX = first.x
        var minY = first.y
        var maxY = first.y

        for p in points.dropFirst() {
            minX = min(minX, p.x)
            maxX = max(maxX, p.x)
            minY = min(minY, p.y)
            maxY = max(maxY, p.y)
        }

        return CGRect(x: minX, y: minY, width: max(0, maxX - minX), height: max(0, maxY - minY))
    }

    static func makeDefault() -> MarbleTrack {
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
        return MarbleTrack(points: pts)
    }

    private static func computeLength(_ points: [CGPoint]) -> CGFloat {
        guard points.count >= 2 else { return 0 }
        return segmentLengths(points).reduce(0, +)
    }

    private static func segmentLengths(_ points: [CGPoint]) -> [CGFloat] {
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

    private func clamp(_ v: CGFloat, _ a: CGFloat, _ b: CGFloat) -> CGFloat {
        max(a, min(b, v))
    }
}
