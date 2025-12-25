import SwiftUI
import Combine

enum StoneGlyphs {

    static func pebble(size: CGFloat, color: Color) -> some View {
        RoundedRectangle(cornerRadius: size * 0.35, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        color.opacity(0.95),
                        color.opacity(0.65)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: size, height: size * 0.9)
            .shadow(color: color.opacity(0.35), radius: size * 0.25, x: 0, y: size * 0.15)
    }

    static func orb(size: CGFloat, color: Color) -> some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [
                        color.opacity(0.95),
                        color.opacity(0.55),
                        color.opacity(0.25)
                    ],
                    center: .topLeading,
                    startRadius: 2,
                    endRadius: size * 0.6
                )
            )
            .frame(width: size, height: size)
            .shadow(color: color.opacity(0.45), radius: size * 0.3, x: 0, y: size * 0.2)
    }

    static func shard(size: CGFloat, color: Color) -> some View {
        Capsule(style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        color.opacity(0.9),
                        color.opacity(0.4)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: size * 0.45, height: size)
            .rotationEffect(.degrees(18))
            .shadow(color: color.opacity(0.35), radius: size * 0.25, x: 0, y: size * 0.15)
    }
}
