import Foundation
import SpriteKit

enum LightingSystem {
    static func skyColor(hour: Double) -> SKColor {
        let night = SKColor(red: 0.12, green: 0.13, blue: 0.25, alpha: 1)
        let dawn = SKColor(red: 0.88, green: 0.67, blue: 0.54, alpha: 1)
        let day = SKColor(red: 0.75, green: 0.85, blue: 0.93, alpha: 1)
        let golden = SKColor(red: 0.95, green: 0.65, blue: 0.35, alpha: 1)
        let stops: [(Double, SKColor)] = [
            (0, night), (5, night), (6, dawn), (8, day), (12, day),
            (17.5, golden), (19, night), (21, night), (24, night)
        ]
        let value = hour.truncatingRemainder(dividingBy: 24)
        let normalized = value < 0 ? value + 24 : value
        for index in 0..<(stops.count - 1) where normalized <= stops[index + 1].0 {
            let (startHour, startColor) = stops[index]
            let (endHour, endColor) = stops[index + 1]
            let t = CGFloat((normalized - startHour) / max(0.001, endHour - startHour))
            var sr: CGFloat = 0, sg: CGFloat = 0, sb: CGFloat = 0, sa: CGFloat = 0
            var er: CGFloat = 0, eg: CGFloat = 0, eb: CGFloat = 0, ea: CGFloat = 0
            startColor.getRed(&sr, green: &sg, blue: &sb, alpha: &sa)
            endColor.getRed(&er, green: &eg, blue: &eb, alpha: &ea)
            return SKColor(
                red: sr + (er - sr) * t,
                green: sg + (eg - sg) * t,
                blue: sb + (eb - sb) * t,
                alpha: sa + (ea - sa) * t
            )
        }
        return night
    }
    static func isNight(_ hour: Double) -> Bool { hour < 6.5 || hour >= 19 }
}
