import Foundation
import SwiftUI

struct PhoneView: View {
    @ObservedObject var state: GameState

    var body: some View {
        List {
            Section("Siti's phone") {
                panelButton("Journal", icon: "book.closed", panel: .journal)
                panelButton("Talk Board", icon: "rectangle.3.group", panel: .talkBoard)
                panelButton("Ear", icon: "waveform", panel: .ear)
                panelButton("Memory Wall", icon: "photo.artframe", panel: .memories)
                panelButton("Messages", icon: "message", panel: .phone) {
                    state.toast = "Jun: I'll help you learn alongside Ah Ma."
                    state.closePanel()
                }
                NavigationLink("Settings", destination: SettingsView(state: state))
                NavigationLink("Real Life Mode", destination: RealLifeView(state: state))
            }
            Section("Map · Go to") {
                ForEach(ZoneID.allCases, id: \.self) { zone in
                    Button {
                        state.requestedZone = zone
                        state.closePanel()
                    } label: {
                        Label(zone.displayName, systemImage: "mappin.and.ellipse")
                    }
                }
            }
        }
        .navigationTitle("Phone")
    }

    private func panelButton(_ title: String, icon: String, panel: GamePanel, action: (() -> Void)? = nil) -> some View {
        Button {
            if let action { action() } else { state.closePanel(); DispatchQueue.main.async { state.open(panel) } }
        } label: { Label(title, systemImage: icon) }
    }
}
