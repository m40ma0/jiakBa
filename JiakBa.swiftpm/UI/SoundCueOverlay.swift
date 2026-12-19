import SwiftUI

struct SoundCueOverlay: View {
    let text: String

    var body: some View {
        Label(text, systemImage: "speaker.wave.2.fill")
            .font(JBType.subheadlineEmphasis)
            .padding(.horizontal, Space.x4)
            .padding(.vertical, Space.x3)
            .foregroundStyle(JBColor.ink)
            .background(JBColor.surfaceButter, in: Capsule())
            .overlay(Capsule().stroke(JBColor.ink, lineWidth: 1.5))
            .contentShape(Capsule())
            .onTapGesture { }
            .accessibilityLabel("Sound cue: \(text)")
    }
}
