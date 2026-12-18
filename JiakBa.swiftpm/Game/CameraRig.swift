import Foundation
import SpriteKit

@MainActor
final class CameraRig {
    weak var camera: SKCameraNode?
    var reduceMotion = false
    var lookAhead: CGFloat = 80
    var minimumX: CGFloat = 0
    var maximumX: CGFloat = Tuning.worldWidth

    func follow(_ target: CGPoint, facing: CGFloat, delta: TimeInterval) {
        guard let camera else { return }
        let aimX = min(maximumX, max(minimumX, target.x + facing * lookAhead))
        let aim = CGPoint(x: aimX, y: max(100, target.y + 50))
        if reduceMotion {
            camera.position = aim
        } else {
            let response = min(1, CGFloat(delta) * 4)
            camera.position.x += (aim.x - camera.position.x) * response
            camera.position.y += (aim.y - camera.position.y) * response
        }
    }
}
