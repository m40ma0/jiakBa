import Foundation
import SpriteKit

@MainActor
final class CameraRig {
    weak var camera: SKCameraNode?
    var reduceMotion = false
    var lookAhead: CGFloat = 80
    var minimumX: CGFloat = 0
    var maximumX: CGFloat = Tuning.worldWidth
    private var velocity = CGPoint.zero

    func follow(_ target: CGPoint, facing: CGFloat, delta: TimeInterval) {
        guard let camera else { return }
        let aimX = min(maximumX, max(minimumX, target.x + facing * lookAhead))
        let aim = CGPoint(x: aimX, y: max(100, target.y + 50))
        if reduceMotion {
            camera.position = aim
            velocity = .zero
        } else {
            let step = min(max(delta, 0), 1.0 / 30.0)
            let omega: CGFloat = 10
            let damping: CGFloat = 0.9
            let acceleration = CGPoint(
                x: (aim.x - camera.position.x) * omega * omega - velocity.x * 2 * damping * omega,
                y: (aim.y - camera.position.y) * omega * omega - velocity.y * 2 * damping * omega
            )
            velocity.x += acceleration.x * CGFloat(step)
            velocity.y += acceleration.y * CGFloat(step)
            camera.position.x += velocity.x * CGFloat(step)
            camera.position.y += velocity.y * CGFloat(step)
        }
    }
}
