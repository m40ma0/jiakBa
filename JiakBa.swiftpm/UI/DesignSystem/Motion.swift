import SwiftUI

enum Motion {
    static func snappy(reduceMotion: Bool) -> Animation {
        reduceMotion ? .easeOut(duration: 0.15) : .spring(response: 0.3, dampingFraction: 0.85)
    }

    static func gentle(reduceMotion: Bool) -> Animation {
        reduceMotion ? .easeOut(duration: 0.15) : .spring(response: 0.5, dampingFraction: 0.9)
    }

    static func bouncy(reduceMotion: Bool) -> Animation {
        reduceMotion ? .easeOut(duration: 0.15) : .spring(response: 0.45, dampingFraction: 0.65)
    }

    static let fade = Animation.easeOut(duration: 0.2)

    static func stagger(_ index: Int, milliseconds: Int = 40) -> Animation {
        .easeOut(duration: 0.2).delay(Double(max(0, index)) * Double(milliseconds) / 1_000)
    }
}
