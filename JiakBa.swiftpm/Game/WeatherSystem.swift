import Foundation
import SpriteKit

enum WeatherState: String, CaseIterable, Hashable, Sendable { case clear, cloudy, storm, clearing }

@MainActor
enum WeatherSystem {
    static func makeRain(speed: CGFloat = 420, alpha: CGFloat = 0.30, length: CGFloat = 18, spread: CGFloat = 1800) -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = ArtFactory.generatedTexture(color: PaletteUIColor.sky, size: CGSize(width: 2, height: length))
        emitter.particleBirthRate = Tuning.rainRate
        emitter.particleLifetime = 2.2
        emitter.particleSpeed = speed
        emitter.particleSpeedRange = speed * 0.18
        emitter.emissionAngle = -.pi / 2.0 - 0.12
        emitter.particleAlpha = alpha
        emitter.particleAlphaRange = alpha * 0.35
        emitter.particlePositionRange = CGVector(dx: spread, dy: 0)
        emitter.particleZPosition = 60
        return emitter
    }

    static func makeSteam() -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = ArtFactory.generatedTexture(color: PaletteUIColor.fluorescent, size: CGSize(width: 5, height: 7))
        emitter.particleBirthRate = 7
        emitter.particleLifetime = 1.8
        emitter.particleLifetimeRange = 0.5
        emitter.particleSpeed = 22
        emitter.particleSpeedRange = 9
        emitter.emissionAngle = .pi / 2
        emitter.emissionAngleRange = .pi / 5
        emitter.particleAlpha = 0.24
        emitter.particleAlphaRange = 0.12
        emitter.particleAlphaSpeed = -0.14
        emitter.particleScale = 0.7
        emitter.particleScaleRange = 0.35
        emitter.particleScaleSpeed = 0.12
        emitter.particlePositionRange = CGVector(dx: 34, dy: 3)
        emitter.particleZPosition = 1
        return emitter
    }

    static func makeDustMotes() -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = ArtFactory.generatedTexture(color: PaletteUIColor.butter, size: CGSize(width: 4, height: 4))
        emitter.particleBirthRate = 3
        emitter.particleLifetime = 5
        emitter.particleLifetimeRange = 2
        emitter.particleSpeed = 7
        emitter.particleSpeedRange = 12
        emitter.emissionAngle = .pi / 2
        emitter.emissionAngleRange = .pi * 2
        emitter.particleAlpha = 0.24
        emitter.particleAlphaRange = 0.16
        emitter.particleAlphaSpeed = -0.025
        emitter.particleScale = 0.8
        emitter.particleScaleRange = 0.5
        emitter.particlePositionRange = CGVector(dx: 300, dy: 145)
        emitter.particleZPosition = 2
        return emitter
    }

    static func makeSplashes() -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = ArtFactory.generatedTexture(color: PaletteUIColor.fluorescent, size: CGSize(width: 3, height: 3))
        emitter.particleBirthRate = 0
        emitter.particleLifetime = 0.28
        emitter.particleSpeed = 46
        emitter.particleSpeedRange = 25
        emitter.emissionAngle = .pi / 2
        emitter.emissionAngleRange = .pi / 3
        emitter.particleAlpha = 0.42
        emitter.particleAlphaSpeed = -1.4
        emitter.particleScale = 0.8
        emitter.particlePositionRange = CGVector(dx: Tuning.worldWidth, dy: 0)
        emitter.particleZPosition = 0
        return emitter
    }

    static func makeRoofDrips() -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = ArtFactory.generatedTexture(color: PaletteUIColor.sky, size: CGSize(width: 3, height: 10))
        emitter.particleBirthRate = 0
        emitter.particleLifetime = 1.5
        emitter.particleSpeed = 270
        emitter.particleSpeedRange = 40
        emitter.emissionAngle = -.pi / 2
        emitter.particleAlpha = 0.48
        emitter.particleAlphaSpeed = -0.24
        emitter.particlePositionRange = CGVector(dx: 1750, dy: 0)
        emitter.particleZPosition = 2
        return emitter
    }

    static func makeFallingLeaves() -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = ArtFactory.generatedTexture(color: PaletteUIColor.green, size: CGSize(width: 11, height: 6))
        emitter.particleBirthRate = 0.7
        emitter.particleLifetime = 7
        emitter.particleLifetimeRange = 2
        emitter.particleSpeed = 28
        emitter.particleSpeedRange = 18
        emitter.emissionAngle = -.pi / 2
        emitter.emissionAngleRange = .pi / 4
        emitter.particleAlpha = 0.86
        emitter.particleAlphaSpeed = -0.08
        emitter.particleScale = 1
        emitter.particleScaleRange = 0.45
        emitter.particleRotationRange = .pi
        emitter.particleRotationSpeed = 0.7
        emitter.particlePositionRange = CGVector(dx: 100, dy: 0)
        emitter.particleZPosition = 1
        return emitter
    }

    static func makeSparkles() -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = ArtFactory.generatedTexture(color: PaletteUIColor.butter, size: CGSize(width: 4, height: 4))
        emitter.particleBirthRate = 0
        emitter.particleLifetime = 0.52
        emitter.particleSpeed = 32
        emitter.particleSpeedRange = 18
        emitter.emissionAngleRange = .pi * 2
        emitter.particleAlpha = 0.8
        emitter.particleAlphaSpeed = -1.5
        emitter.particleScale = 0.65
        emitter.particleScaleRange = 0.5
        emitter.particlePositionRange = CGVector(dx: 60, dy: 42)
        emitter.particleZPosition = 8
        return emitter
    }

    static func birthRate(for state: WeatherState) -> CGFloat {
        switch state { case .clear: 0; case .cloudy: 20; case .storm: Tuning.rainRate; case .clearing: 45 }
    }
}
