import Foundation
import SpriteKit

enum LightingSystem {
    static func skyColor(hour: Double) -> SKColor {
        switch hour {
        case ..<6: SKColor(red: 0.11, green: 0.13, blue: 0.24, alpha: 1)
        case ..<8: SKColor(red: 0.88, green: 0.58, blue: 0.44, alpha: 1)
        case ..<17: SKColor(red: 0.60, green: 0.78, blue: 0.89, alpha: 1)
        case ..<19: SKColor(red: 0.88, green: 0.59, blue: 0.39, alpha: 1)
        default: SKColor(red: 0.11, green: 0.13, blue: 0.24, alpha: 1)
        }
    }
    static func isNight(_ hour: Double) -> Bool { hour < 6.5 || hour >= 19 }
}
