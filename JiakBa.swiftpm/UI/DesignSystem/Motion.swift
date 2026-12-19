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

    static func fade(reduceMotion: Bool) -> Animation {
        .easeOut(duration: reduceMotion ? 0.15 : 0.2)
    }

    static func stagger(_ index: Int, milliseconds: Int = 40, reduceMotion: Bool = false) -> Animation {
        .easeOut(duration: reduceMotion ? 0.15 : 0.2).delay(Double(max(0, index)) * Double(milliseconds) / 1_000)
    }

    static func overlayTransition(reduceMotion: Bool, edge: Edge = .bottom) -> AnyTransition {
        let insertion: AnyTransition = reduceMotion
            ? .opacity
            : .offset(CGSize(width: 0, height: 16)).combined(with: .opacity)
        return .asymmetric(insertion: insertion, removal: .move(edge: edge).combined(with: .opacity))
    }
}
