import SwiftUI

struct DebugMenu: View {
    @ObservedObject var state: GameState

    var body: some View {
        VStack(alignment: .leading, spacing: Space.x2) {
            Text("Debug").font(JBType.headline)
            HStack {
                Button("Prologue") { state.startPrologueOver(); state.route = .game }
                Button("Chapter 1") { state.save.prologueCompleted = true; state.save.chapterOneBeat = 0; state.route = .game }
                Button("Reset save") { state.resetSave() }
            }
            Button("Design Gallery") { state.route = .designGallery }
            Button("Play storm sequence") { state.playStormSequence() }
            Slider(value: $state.worldHour, in: 6...22, step: 0.5)
            Picker("Weather", selection: $state.weather) {
                ForEach(WeatherState.allCases, id: \.self) { weather in Text(weather.rawValue.capitalized).tag(weather) }
            }
            Toggle("Show Explore panel", isOn: $state.debugExploreOverride)
        }
        .font(JBType.caption)
        .padding(Space.x3)
        .foregroundStyle(JBColor.ink)
        .background(JBColor.surfaceButter, in: RoundedRectangle(cornerRadius: Radius.md))
    }
}

struct ExplorePanel: View {
    @ObservedObject var state: GameState
    let holder: SceneHolder

    private var nearbyItems: [WorldInteractable] {
        Interactables.all.sorted { left, right in
            let leftDistance = Pathfinder.route(from: holder.scene.currentZone, to: left.zone).count
            let rightDistance = Pathfinder.route(from: holder.scene.currentZone, to: right.zone).count
            if leftDistance == rightDistance { return left.label.en < right.label.en }
            return leftDistance < rightDistance
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Space.x2) {
            Text("Explore · Nearby and Go to").font(JBType.headline)
            Text("Every world interaction is also available as a button.").font(JBType.caption)
            ScrollView {
                VStack(alignment: .leading, spacing: Space.x2) {
                    Text("Nearby").font(JBType.subheadlineEmphasis)
                    ForEach(nearbyItems) { item in
                        Button {
                            holder.scene.goTo(item.zone)
                            switch item.id {
                            case "bowl":
                                if let clue = Clues.all.first(where: { $0.id == "cl_bowl" }) { state.collectClue(clue) }
                            case "ahma":
                                if let clue = Clues.all.first(where: { $0.id == "cl_belly" }) { state.collectClue(clue) }
                                state.toast = "Ah Ma is inside, waiting by the kitchen table."
                            case "chess": state.openNeighbourStories("uncleLim")
                            case "stall": state.openNeighbourStories("ahHuat")
                            case "aunties": state.openNeighbourStories("aunties")
                            case "lift": state.toast = "Take the lift to the seventh floor."
                            default: state.toast = "Siti is exploring the flat."
                            }
                        } label: {
                            Label("\(item.label.text(state.language)) · \(item.kind)", systemImage: "location")
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    Divider()
                    Text("Go to").font(JBType.subheadlineEmphasis)
                    ForEach(ZoneID.allCases.sorted { a, b in
                        Pathfinder.route(from: holder.scene.currentZone, to: a).count < Pathfinder.route(from: holder.scene.currentZone, to: b).count
                    }, id: \.self) { zone in
                        Button(zone.displayName) { holder.scene.goTo(zone) }
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            Button("Close Explore") { state.showExplorePanel = false; state.debugExploreOverride = false }
                .buttonStyle(JBButtonStyle(variant: .primary))
        }
        .padding(Space.x4)
        .foregroundStyle(JBColor.ink)
        .background(JBColor.surface, in: RoundedRectangle(cornerRadius: Radius.lg))
        .overlay(RoundedRectangle(cornerRadius: Radius.lg).stroke(JBColor.ink, lineWidth: 2))
        .contentShape(RoundedRectangle(cornerRadius: Radius.lg))
        .onTapGesture { }
        .accessibilityElement(children: .contain)
    }
}
