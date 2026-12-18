import SwiftUI

struct RealLifeView: View {
    @ObservedObject var state: GameState

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Real Life Mode").font(.largeTitle.bold())
                    Text("Large, calm tools for everyday conversations.").font(.title3)
                    Text(UIStrings.privateDevice.text(state.language)).font(.headline)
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
                        .buttonStyle(.borderedProminent)
                }
                .padding(20)
            }
            .background(Palette.paper.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
        }
        .foregroundStyle(Palette.ink)
    }

    private func hubCard(_ title: String, detail: String, icon: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.system(size: 30)).frame(width: 52)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.title3.bold())
                Text(detail).font(.subheadline)
            }
            Spacer()
            Image(systemName: "chevron.right")
        }
        .padding(16)
        .foregroundStyle(Palette.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 17))
        .overlay(RoundedRectangle(cornerRadius: 17).stroke(Palette.ink, lineWidth: 2))
    }
}
