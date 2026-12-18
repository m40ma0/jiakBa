import SwiftUI

enum Palette {
    static let paper = Color(red: 0.96, green: 0.91, blue: 0.82)
    static let mint = Color(red: 0.75, green: 0.89, blue: 0.82)
    static let peach = Color(red: 0.96, green: 0.79, blue: 0.66)
    static let butter = Color(red: 0.97, green: 0.89, blue: 0.63)
    static let sky = Color(red: 0.75, green: 0.85, blue: 0.93)
    static let teal = Color(red: 0.18, green: 0.50, blue: 0.48)
    static let rust = Color(red: 0.71, green: 0.32, blue: 0.23)
    static let green = Color(red: 0.24, green: 0.56, blue: 0.37)
    static let wood = Color(red: 0.54, green: 0.35, blue: 0.23)
    static let red = Color(red: 0.78, green: 0.20, blue: 0.17)
    static let ink = Color(red: 0.17, green: 0.16, blue: 0.20)
    static let night = Color(red: 0.12, green: 0.13, blue: 0.25)
    static let storm = Color(red: 0.44, green: 0.48, blue: 0.53)

    static func card(_ color: Color = .white) -> some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(color)
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(ink, lineWidth: 2))
            .shadow(color: ink.opacity(0.15), radius: 0, x: 0, y: 5)
    }
}

extension View {
    func paperCard(_ color: Color = .white) -> some View {
        background(Palette.card(color))
            .foregroundStyle(Palette.ink)
    }
}
