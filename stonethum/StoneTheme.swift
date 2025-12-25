import SwiftUI
import Combine

enum StoneTheme {

    static let background = LinearGradient(
        colors: [
            Color.black,
            Color(red: 0.06, green: 0.06, blue: 0.08)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    static let accent = Color(red: 0.55, green: 0.75, blue: 0.95)
    static let accentSoft = Color(red: 0.55, green: 0.75, blue: 0.95).opacity(0.35)

    static let glow = Color(red: 0.65, green: 0.85, blue: 1.0)

    static let surfaceStrong = Color(red: 0.10, green: 0.11, blue: 0.14)
    static let surface = Color(red: 0.14, green: 0.15, blue: 0.18)

    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.6)

    static let borderSoft = Color.white.opacity(0.12)
    static let shadow = Color.black.opacity(0.6)

    static let corner: CGFloat = 22

    static func fontBody() -> Font {
        .system(size: 15, weight: .medium, design: .rounded)
    }

    static func fontBody(_ size: CGFloat) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }

    static func fontTitle() -> Font {
        .system(size: 20, weight: .semibold, design: .rounded)
    }

    static func fontCaption() -> Font {
        .system(size: 13, weight: .regular, design: .rounded)
    }
}
