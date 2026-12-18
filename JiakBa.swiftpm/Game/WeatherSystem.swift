import Foundation
import SpriteKit

enum WeatherState: String, CaseIterable, Hashable, Sendable { case clear, cloudy, storm, clearing }

@MainActor
enum WeatherSystem {
    static func makeRain() -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = ArtFactory.generatedTexture(color: SKColor(red: 0.75, green: 0.85, blue: 0.93, alpha: 1), size: CGSize(width: 2, height: 18))
        emitter.particleBirthRate = Tuning.rainRate
        emitter.particleLifetime = 2.2
        emitter.particleSpeed = 420
        emitter.particleSpeedRange = 80
        emitter.emissionAngle = -.pi / 2.0 - 0.12
        emitter.particleAlpha = 0.3
        emitter.particleAlphaRange = 0.15
        emitter.particlePositionRange = CGVector(dx: 1800, dy: 0)
        emitter.particleZPosition = 60
        return emitter
    }

    static func birthRate(for state: WeatherState) -> CGFloat {
        switch state { case .clear: 0; case .cloudy: 20; case .storm: Tuning.rainRate; case .clearing: 45 }
    }
}
