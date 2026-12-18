import SwiftUI

struct RootView: View {
    @ObservedObject var state: GameState
    @Environment(\.dynamicTypeSize) private var systemDynamicTypeSize

    var body: some View {
        Group {
            switch state.route {
            case .title: TitleView(state: state)
            case .game: GameScreen(state: state)
            case .realLife: RealLifeView(state: state)
            case .settings: SettingsView(state: state)
            case .about: AboutView(state: state)
            }
        }
        .preferredColorScheme(state.save.settings.highContrast ? .light : nil)
        .environment(\.dynamicTypeSize, adjustedDynamicTypeSize)
        .tint(Palette.teal)
        .onAppear { AudioDirector.shared.applySettings(state.save.settings) }
        .onChange(of: state.save.settings) { _, settings in AudioDirector.shared.applySettings(settings) }
        .sheet(item: $state.activePanel) { panel in
            GamePanelHost(state: state, panel: panel)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .overlay(alignment: .top) {
            if let toast = state.toast {
                Text(toast)
                    .font(.headline)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Palette.ink, in: Capsule())
                    .foregroundStyle(.white)
                    .padding(.top, 12)
                    .accessibilityAddTraits(.updatesFrequently)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                            if state.toast == toast { state.toast = nil }
                        }
                    }
            }
        }
    }

    private var adjustedDynamicTypeSize: DynamicTypeSize {
        let sizes: [DynamicTypeSize] = [.xSmall, .small, .medium, .large, .xLarge, .xxLarge, .xxxLarge, .accessibility1, .accessibility2, .accessibility3, .accessibility4, .accessibility5]
        let current = sizes.firstIndex(of: systemDynamicTypeSize) ?? 3
        let shift = Int(((state.save.settings.textScale - 1) * 5).rounded())
        return sizes[min(max(current + shift, 0), sizes.count - 1)]
    }
}

struct GamePanelHost: View {
    @ObservedObject var state: GameState
    let panel: GamePanel

    var body: some View {
        NavigationStack {
            Group {
                switch panel {
                case .journal: JournalView(state: state)
                case .talkBoard: TalkBoardView(state: state, realLife: false)
                case .ear: EarView(state: state)
                case .phone: PhoneView(state: state)
                case .memories: MemoryWallView(state: state)
                case .voiceStudio: VoiceStudioView(state: state)
                case .daily: DailyView(state: state)
                case .help: CareHelpView()
                case .neighbourStories: NeighbourStoriesView(state: state, neighbourID: state.selectedNeighbourID)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { state.closePanel() }
                        .accessibilityLabel("Close")
                }
            }
        }
    }
}
