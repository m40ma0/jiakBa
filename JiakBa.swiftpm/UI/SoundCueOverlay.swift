import SwiftUI

struct SoundCueOverlay: View {
    let text: String

    var body: some View {
        Label(text, systemImage: "speaker.wave.2.fill")
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .foregroundStyle(Palette.ink)
            .background(Palette.butter, in: Capsule())
            .overlay(Capsule().stroke(Palette.ink, lineWidth: 1.5))
            .contentShape(Capsule())
            .onTapGesture { }
            .accessibilityLabel("Sound cue: \(text)")
    }
}
