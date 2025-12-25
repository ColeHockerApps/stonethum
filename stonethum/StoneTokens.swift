import SwiftUI
import Combine

enum StoneTokens {

    enum Storage {
        static let mainPoint = "stones.thum.main"
        static let privacyPoint = "stones.thum.privacy"
        static let resumePoint = "stones.thum.resume"
        static let marks = "stones.thum.marks"
    }

    enum Motion {
        static let loadingDuration: Double = 2.4
        static let fadeOutDuration: Double = 0.35
    }

    enum Layout {
        static let corner: CGFloat = 22
        static let padding: CGFloat = 16
    }
}
