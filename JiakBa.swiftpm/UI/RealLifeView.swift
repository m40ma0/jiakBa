import SwiftUI

struct RealLifeView: View {
    @ObservedObject var state: GameState

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.x4) {
                    Text("Real Life Mode").font(JBType.display)
                    Text("Large, calm tools for everyday conversations.").font(JBType.headline)
                    Text(UIStrings.privateDevice.text(state.language)).font(JBType.headline)
                    NavigationLink { CareHelpView() } label: {
                        hubCard("Care tips", detail: "Simple communication reminders, with guidance from HealthHub.", icon: "heart.text.square")
                    }
                    NavigationLink { TalkBoardView(state: state, realLife: true) } label: {
                        hubCard("Two-sided Talk Board", detail: "Family voice on one side; large pictograms on the other.", icon: "rectangle.3.group")
                    }
                    NavigationLink { VoiceStudioView(state: state) } label: {
                        hubCard("Voice Studio", detail: "Record family phrases with consent.", icon: "mic")
                    }
                    NavigationLink { MemoryWallView(state: state) } label: {
                        hubCard("Memory Wall", detail: "Keep a family's recorded memories and photos on this device.", icon: "photo.artframe")
                    }
                    Button { state.open(.ear) } label: {
                        hubCard("The Ear", detail: "Analyze a bundled recording or listen live after the explanation.", icon: "waveform")
                    }
                    Button { state.open(.daily) } label: {
                        hubCard("Challenges and garden", detail: "Small real-life practice grows the corridor pots.", icon: "camera.macro")
                    }
                    Button("Back to Jiak Ba?") { state.route = .title }
                        .buttonStyle(JBButtonStyle(variant: .primary))
                }
                .padding(Space.x6)
            }
            .background(JBColor.surface.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
        }
        .foregroundStyle(JBColor.ink)
    }

    private func hubCard(_ title: String, detail: String, icon: String) -> some View {
        HStack(spacing: Space.x4) {
            Image(systemName: icon).font(JBType.iconMedium).frame(width: 52)
            VStack(alignment: .leading, spacing: Space.x1) {
                Text(title).font(JBType.title)
                Text(detail).font(JBType.subheadline)
            }
            Spacer()
            Image(systemName: "chevron.right")
        }
        .padding(Space.x4)
        .foregroundStyle(JBColor.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(JBColor.surfaceRaised, in: RoundedRectangle(cornerRadius: Radius.lg))
        .overlay(RoundedRectangle(cornerRadius: Radius.lg).stroke(JBColor.ink, lineWidth: 2))
    }
}
