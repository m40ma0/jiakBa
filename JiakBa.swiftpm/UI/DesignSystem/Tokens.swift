import Foundation
import SwiftUI

enum Space {
    static let x1: CGFloat = 4
    static let x2: CGFloat = 8
    static let x3: CGFloat = 12
    static let x4: CGFloat = 16
    static let x6: CGFloat = 24
    static let x8: CGFloat = 32
    static let x12: CGFloat = 48
}

enum Radius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let full: CGFloat = 999
}

enum JBType {
    static let display = Font.system(.largeTitle, design: .rounded).weight(.heavy)
    static let title = Font.system(.title, design: .rounded).weight(.bold)
    static let headline = Font.headline.weight(.semibold)
    static let subheadline = Font.subheadline
    static let subheadlineEmphasis = Font.subheadline.weight(.semibold)
    static let body = Font.body
    static let bodyEmphasis = Font.body.weight(.semibold)
    static let caption = Font.caption
    static let captionEmphasis = Font.caption.weight(.semibold)
    static let micro = Font.caption2
    static let microEmphasis = Font.caption2.weight(.black)
    static let hokkien = Font.system(.title3, design: .rounded).weight(.semibold)
    static let hanzi = Font.system(.title2, design: .serif).weight(.medium)
    static let icon = Font.system(.largeTitle)
    static let iconMedium = Font.system(.title2)
}

enum JBColor {
    static let surface = Color(hex: 0xF3E9D2)
    static let surfaceRaised = Color(hex: 0xF4F1EA)
    static let surfaceSunken = Color(hex: 0xCFC8BD)
    static let ink = Color(hex: 0x2B2A33)
    static let inkMuted = Color(hex: 0x575660)
    static let accent = Color(hex: 0xC8342B)
    static let accentPressed = Color(hex: 0x9E2922)
    static let accentInk = Color(hex: 0xFFFFFF)
    static let teal = Color(hex: 0x2F7F7A)
    static let success = Color(hex: 0x276144)
    static let outline = Color(hex: 0x2B2A33).opacity(0.12)
    static let scrim = Color(hex: 0x17171D).opacity(0.56)

    static let surfaceMint = Color(hex: 0xBFE3D0)
    static let surfacePeach = Color(hex: 0xF6C9A8)
    static let surfaceButter = Color(hex: 0xF7E3A1)
    static let surfaceSky = Color(hex: 0xBFD9EE)
    static let surfaceWood = Color(hex: 0x8A5A3B)
    static let accentRust = Color(hex: 0xB5523B)
    static let nightSky = Color(hex: 0x1E2240)
    static let stormSky = Color(hex: 0x6F7A86)
    static let fluorescent = Color(hex: 0xE8F4FF)
    static let warmGlow = Color(hex: 0xF2A65A)

}

enum Elevation {
    static let sm = JBShadow(colorOpacity: 0.10, blur: Space.x1, verticalOffset: Space.x1)
    static let md = JBShadow(colorOpacity: 0.14, blur: Space.x2, verticalOffset: Space.x2)
    static let lg = JBShadow(colorOpacity: 0.18, blur: Space.x4, verticalOffset: Space.x3)
}

struct JBShadow {
    let colorOpacity: Double
    let blur: CGFloat
    let verticalOffset: CGFloat
}

enum JBLayout {
    static let storyCardMaxHeight: CGFloat = 230
    static let storyCardMaxWidth: CGFloat = 920
    static let explorePanelMaxWidth: CGFloat = 310
    static let explorePanelMaxHeight: CGFloat = 390
    static let titleContentMaxWidth: CGFloat = 420
    static let minimumTapTarget: CGFloat = 44
    static let largeTapTarget: CGFloat = 56
    static let talkBoardTapTarget: CGFloat = 88
    static let iconColumnWidth: CGFloat = 52
    static let memoryCardMinimumWidth: CGFloat = 170
    static let thumbnailHeight: CGFloat = 95
    static let soundCueTopOffset: CGFloat = 76
}

private extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}

enum JBContrastAudit {
    private static let pairs: [(name: String, text: UInt32, surface: UInt32)] = [
        ("ink on surface", 0x2B2A33, 0xF3E9D2),
        ("ink on raised surface", 0x2B2A33, 0xF4F1EA),
        ("ink on sunken surface", 0x2B2A33, 0xCFC8BD),
        ("ink on mint", 0x2B2A33, 0xBFE3D0),
        ("ink on peach", 0x2B2A33, 0xF6C9A8),
        ("ink on butter", 0x2B2A33, 0xF7E3A1),
        ("ink on sky", 0x2B2A33, 0xBFD9EE),
        ("muted ink on raised surface", 0x575660, 0xF4F1EA),
        ("muted ink on mint", 0x575660, 0xBFE3D0),
        ("muted ink on peach", 0x575660, 0xF6C9A8),
        ("muted ink on butter", 0x575660, 0xF7E3A1),
        ("muted ink on sky", 0x575660, 0xBFD9EE),
        ("white on accent", 0xFFFFFF, 0xC8342B),
        ("white on pressed accent", 0xFFFFFF, 0x9E2922),
        ("white on ink", 0xFFFFFF, 0x2B2A33),
        ("white on teal", 0xFFFFFF, 0x2F7F7A),
        ("success on raised surface", 0x276144, 0xF4F1EA),
        ("success on mint", 0x276144, 0xBFE3D0),
        ("rust on surface", 0xB5523B, 0xF3E9D2)
    ]

    static func assertAccessiblePairs() {
        #if DEBUG
        for pair in pairs {
            assert(contrast(pair.text, pair.surface) >= 4.5, "Insufficient contrast: \(pair.name)")
        }
        #endif
    }

    private static func contrast(_ foreground: UInt32, _ background: UInt32) -> Double {
        let first = luminance(foreground)
        let second = luminance(background)
        return (max(first, second) + 0.05) / (min(first, second) + 0.05)
    }

    private static func luminance(_ hex: UInt32) -> Double {
        let channels = [Double((hex >> 16) & 0xFF), Double((hex >> 8) & 0xFF), Double(hex & 0xFF)]
        let linear = channels.map { value -> Double in
            let normalized = value / 255
            return normalized <= 0.04045 ? normalized / 12.92 : pow((normalized + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]
    }
}
