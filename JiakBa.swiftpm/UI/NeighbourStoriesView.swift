import SwiftUI

struct NeighbourStoriesView: View {
    @ObservedObject var state: GameState
    let neighbourID: String

    private var title: String {
        switch neighbourID {
        case "uncleLim": "Uncle Lim"
        case "aunties": "The morning aunties"
        case "ahHuat": "Ah Huat"
        default: "Neighbour stories"
        }
    }

    var body: some View {
        List {
            Section {
                Text("Small stories from the people around Block 88. Read at your own pace.")
                    .font(JBType.subheadline)
            }
            ForEach(NeighbourStories.forNeighbour(neighbourID)) { story in
                Section {
                    Text(story.text.text(state.language))
                        .font(JBType.body)
                    Button {
                        state.markNeighbourStoryRead(story.id)
                        state.toast = "Story remembered: \(story.title.text(state.language))"
                    } label: {
                        Label(state.save.flags.contains("story_\(story.id)") ? "Remembered" : "Remember this story",
                              systemImage: state.save.flags.contains("story_\(story.id)") ? "checkmark.circle.fill" : "bookmark")
                    }
                } header: {
                    Text(story.title.text(state.language))
                }
            }
        }
        .navigationTitle(title)
    }
}
