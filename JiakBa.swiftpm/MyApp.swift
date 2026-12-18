import SwiftUI

@main
struct JiakBaApp: App {
    @StateObject private var state = GameState()

    var body: some Scene {
        WindowGroup {
            RootView(state: state).preferredColorScheme(.light)
        }
    }
}
