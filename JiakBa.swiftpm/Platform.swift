import CoreHaptics
import CoreGraphics
import Foundation
import ImageIO
import SpriteKit
import UIKit

@MainActor
enum ArtFactory {
    private static var cache: [String: SKTexture] = [:]
    private static var characterCache: [String: SKTexture] = [:]
    private static var customCharacterIDs: Set<String> = []
    private static var materialCache: [String: SKTexture] = [:]

    static func gradientTexture(name: String, top: UIColor, bottom: UIColor, size: CGSize) -> SKTexture {
        if let texture = materialCache[name] { return texture }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        let image = renderer.image { context in
            guard let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: [top.cgColor, bottom.cgColor] as CFArray,
                locations: [0, 1]
            ) else { return }
            context.cgContext.drawLinearGradient(
                gradient,
                start: CGPoint(x: size.width / 2, y: size.height),
                end: CGPoint(x: size.width / 2, y: 0),
                options: []
            )
        }
        let texture = SKTexture(image: image)
        texture.filteringMode = .linear
        materialCache[name] = texture
        return texture
    }

    static func paperGrainTexture(size: CGSize) -> SKTexture {
        let key = "paper-grain-\(Int(size.width))x\(Int(size.height))"
        if let texture = materialCache[key] { return texture }
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        let image = renderer.image { context in
            let stride = 17
            for index in 0..<2_400 {
                let x = CGFloat((index * 73 + 19) % max(1, Int(size.width)))
                let y = CGFloat((index * 137 + 43) % max(1, Int(size.height)))
                let alpha = CGFloat(0.035 + Double(index % 4) * 0.012)
                context.cgContext.setFillColor(UIColor(red: 0.17, green: 0.16, blue: 0.20, alpha: alpha).cgColor)
                let diameter = index.isMultiple(of: stride) ? 1.4 : 0.8
                context.cgContext.fillEllipse(in: CGRect(x: x, y: y, width: diameter, height: diameter))
            }
        }
        let texture = SKTexture(image: image)
        texture.filteringMode = .nearest
        materialCache[key] = texture
        return texture
    }

    static func glowTexture(name: String, color: UIColor, size: CGSize) -> SKTexture {
        let key = "glow-\(name)"
        if let texture = materialCache[key] { return texture }
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        let image = renderer.image { context in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            guard let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: [color.withAlphaComponent(0.5).cgColor, color.withAlphaComponent(0).cgColor] as CFArray,
                locations: [0, 1]
            ) else { return }
            context.cgContext.drawRadialGradient(
                gradient,
                startCenter: center,
                startRadius: 0,
                endCenter: center,
                endRadius: min(size.width, size.height) / 2,
                options: []
            )
        }
        let texture = SKTexture(image: image)
        texture.filteringMode = .linear
        materialCache[key] = texture
        return texture
    }

    static func texture(name: String, color: UIColor, size: CGSize) -> SKTexture {
        if let texture = cache[name] { return texture }
        if let url = ResourceLocator.url("art_\(name).png", subdirectory: "Art"),
           let image = UIImage(contentsOfFile: url.path) {
            let texture = SKTexture(image: image)
            texture.filteringMode = .nearest
            cache[name] = texture
            return texture
        }
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            let rect = CGRect(origin: .zero, size: size).insetBy(dx: 2, dy: 2)
            color.setFill()
            UIBezierPath(roundedRect: rect, cornerRadius: min(size.width, size.height) * 0.18).fill()
            UIColor(red: 0.17, green: 0.16, blue: 0.20, alpha: 1).setStroke()
            let outline = UIBezierPath(roundedRect: rect, cornerRadius: min(size.width, size.height) * 0.18)
            outline.lineWidth = 3
            outline.stroke()
            UIColor.white.withAlphaComponent(0.24).setFill()
            context.fill(CGRect(x: size.width * 0.3, y: size.height * 0.72, width: size.width * 0.38, height: size.height * 0.07))
        }
        let texture = SKTexture(image: image)
        texture.filteringMode = .nearest
        cache[name] = texture
        return texture
    }

    static func characterTexture(look: CharacterLook, eyesClosed: Bool = false) -> SKTexture {
        let key = "\(look.id)_\(eyesClosed ? "closed" : "open")"
        if let texture = characterCache[key] { return texture }
        let customFilename = eyesClosed ? "art_character_\(look.id)_closed.png" : "art_character_\(look.id).png"
        if let url = ResourceLocator.url(customFilename, subdirectory: "Art"),
           let image = UIImage(contentsOfFile: url.path) {
            let texture = SKTexture(image: image)
            texture.filteringMode = .nearest
            characterCache[key] = texture
            if !eyesClosed { customCharacterIDs.insert(look.id) }
            return texture
        }
        if eyesClosed, customCharacterIDs.contains(look.id), let open = characterCache["\(look.id)_open"] {
            characterCache[key] = open
            return open
        }
        let size = CGSize(width: 120, height: 180)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            let shadow = UIBezierPath(ovalIn: CGRect(x: 25, y: 159, width: 70, height: 12))
            UIColor.black.withAlphaComponent(0.16).setFill()
            shadow.fill()

            let legs = UIBezierPath(roundedRect: CGRect(x: 45, y: 119, width: 13, height: 42), cornerRadius: 6)
            legs.append(UIBezierPath(roundedRect: CGRect(x: 64, y: 119, width: 13, height: 42), cornerRadius: 6))
            look.skin.setFill()
            legs.fill()
            let shoes = UIBezierPath(roundedRect: CGRect(x: 37, y: 153, width: 24, height: 9), cornerRadius: 4)
            shoes.append(UIBezierPath(roundedRect: CGRect(x: 61, y: 153, width: 24, height: 9), cornerRadius: 4))
            look.shoes.setFill()
            shoes.fill()

            let shirt = UIBezierPath()
            shirt.move(to: CGPoint(x: 39, y: 68))
            shirt.addLine(to: CGPoint(x: 81, y: 68))
            shirt.addLine(to: CGPoint(x: 92, y: 124))
            shirt.addQuadCurve(to: CGPoint(x: 28, y: 124), controlPoint: CGPoint(x: 60, y: 137))
            shirt.close()
            look.clothing.setFill()
            shirt.fill()
            look.trim.setStroke()
            shirt.lineWidth = 3
            shirt.stroke()

            let arms = UIBezierPath(roundedRect: CGRect(x: 25, y: 78, width: 14, height: 47), cornerRadius: 7)
            arms.append(UIBezierPath(roundedRect: CGRect(x: 81, y: 78, width: 14, height: 47), cornerRadius: 7))
            look.skin.setFill()
            arms.fill()

            let neck = UIBezierPath(roundedRect: CGRect(x: 52, y: 61, width: 16, height: 20), cornerRadius: 6)
            look.skin.setFill()
            neck.fill()
            let face = UIBezierPath(ovalIn: CGRect(x: 38, y: 21, width: 44, height: 53))
            look.skin.setFill()
            face.fill()
            look.ink.setStroke()
            face.lineWidth = 2
            face.stroke()

            let hair = UIBezierPath()
            hair.move(to: CGPoint(x: 37, y: 49))
            hair.addCurve(to: CGPoint(x: 79, y: 43), controlPoint1: CGPoint(x: 31, y: 9), controlPoint2: CGPoint(x: 91, y: 8))
            hair.addLine(to: CGPoint(x: 77, y: 30))
            hair.addCurve(to: CGPoint(x: 42, y: 33), controlPoint1: CGPoint(x: 68, y: 20), controlPoint2: CGPoint(x: 53, y: 18))
            hair.close()
            look.hair.setFill()
            hair.fill()
            if look.hasHairBun {
                UIBezierPath(ovalIn: CGRect(x: 73, y: 28, width: 18, height: 18)).fill()
            }

            look.ink.setFill()
            if eyesClosed {
                let leftEye = UIBezierPath()
                leftEye.move(to: CGPoint(x: 47, y: 51)); leftEye.addLine(to: CGPoint(x: 54, y: 51))
                let rightEye = UIBezierPath()
                rightEye.move(to: CGPoint(x: 66, y: 51)); rightEye.addLine(to: CGPoint(x: 73, y: 51))
                leftEye.lineWidth = 2; rightEye.lineWidth = 2
                leftEye.stroke(); rightEye.stroke()
            } else {
                UIBezierPath(ovalIn: CGRect(x: 49, y: 49, width: 3, height: 4)).fill()
                UIBezierPath(ovalIn: CGRect(x: 68, y: 49, width: 3, height: 4)).fill()
            }
            let smile = UIBezierPath()
            smile.move(to: CGPoint(x: 53, y: 61))
            smile.addQuadCurve(to: CGPoint(x: 68, y: 61), controlPoint: CGPoint(x: 61, y: 67))
            smile.lineWidth = 2
            smile.stroke()

            let pocket = UIBezierPath(roundedRect: CGRect(x: 65, y: 90, width: 12, height: 15), cornerRadius: 2)
            look.trim.withAlphaComponent(0.55).setStroke()
            pocket.lineWidth = 2
            pocket.stroke()
        }
        let texture = SKTexture(image: image)
        texture.filteringMode = .nearest
        characterCache[key] = texture
        return texture
    }

    static func generatedTexture(color: UIColor, size: CGSize) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
        return SKTexture(image: image)
    }

    static func prewarm() {
        _ = texture(name: "siti", color: UIColor(red: 0.78, green: 0.45, blue: 0.31, alpha: 1), size: CGSize(width: 58, height: 100))
        _ = texture(name: "ahma", color: UIColor(red: 0.80, green: 0.73, blue: 0.62, alpha: 1), size: CGSize(width: 58, height: 92))
        for look in [CharacterLook.siti, .ahma, .jun, .uncleLim, .ahHuat, .rajan, .auntie] {
            _ = characterTexture(look: look)
            _ = characterTexture(look: look, eyesClosed: true)
        }
    }
}

@MainActor
enum Platform {
    static var shouldShowExplorePanel: Bool {
        UIAccessibility.isVoiceOverRunning || UIAccessibility.isSwitchControlRunning
    }

    static var voiceOverStatusDidChangeNotification: Notification.Name {
        UIAccessibility.voiceOverStatusDidChangeNotification
    }

    static var switchControlStatusDidChangeNotification: Notification.Name {
        UIAccessibility.switchControlStatusDidChangeNotification
    }

    static func thumbnail(from data: Data, maxPixelSize: Int = 512) -> CGImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    static func texture(contentsOfFile path: String) -> SKTexture? {
        let url = URL(fileURLWithPath: path)
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: 512
              ] as CFDictionary) else { return nil }
        return SKTexture(cgImage: image)
    }

    static func lightHaptic() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func mediumHaptic() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func softHaptic() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
    }
}
