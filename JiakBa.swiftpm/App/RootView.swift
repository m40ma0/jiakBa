import SwiftUI

struct RootView: View {
    @ObservedObject var state: GameState
    @Environment(\.dynamicTypeSize) private var systemDynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @State private var sealStampVisible = false

    var body: some View {
        Group {
            switch state.route {
            case .title: TitleView(state: state)
            case .game: GameScreen(state: state)
            case .realLife: RealLifeView(state: state)
            case .settings: SettingsView(state: state)
            case .about: AboutView(state: state)
            case .designGallery: DesignGalleryView(state: state)
            }
        }
        .environment(\.dynamicTypeSize, adjustedDynamicTypeSize)
        .tint(JBColor.teal)
        .buttonStyle(JBButtonStyle())
        .onAppear {
            JBContrastAudit.assertAccessiblePairs()
            AudioDirector.shared.applySettings(state.save.settings)
        }
        .onChange(of: state.save.settings) { _, settings in AudioDirector.shared.applySettings(settings) }
        .overlay(alignment: .bottom) {
            if let panel = state.activePanel {
                JBSheet(isPresented: Binding(
                    get: { state.activePanel != nil },
                    set: { if !$0 { state.closePanel() } }
                )) {
                    GamePanelHost(state: state, panel: panel)
                }
            }
        }
        .overlay(alignment: .top) {
            if let toast = state.toast {
                JBToast(message: toast) {
                    withAnimation(Motion.snappy(reduceMotion: reduceMotion)) {
                        if state.toast == toast { state.toast = nil }
                    }
                }
                    .padding(.top, Space.x3)
                    .contentShape(Capsule())
                    .onTapGesture { }
            }
        }
        .overlay {
            if sealStampVisible {
                JBSeal(hanzi: Words.byID["w_jiak"]?.hanzi ?? "✦", visible: sealStampVisible)
                .transition(.scale(scale: 1.7).combined(with: .opacity))
                .allowsHitTesting(false)
                .accessibilityLabel("Journal page sealed")
            }
        }
        .onChange(of: state.sealStampCount) { _, count in
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(240))
                guard state.sealStampCount == count else { return }
                withAnimation(Motion.bouncy(reduceMotion: reduceMotion)) { sealStampVisible = true }
                try? await Task.sleep(for: .seconds(1.05))
                guard state.sealStampCount == count else { return }
                withAnimation(Motion.snappy(reduceMotion: reduceMotion)) { sealStampVisible = false }
            }
        }
        .animation(Motion.gentle(reduceMotion: reduceMotion), value: state.activePanel)
        .animation(Motion.gentle(reduceMotion: reduceMotion), value: state.toast)
    }

    private var adjustedDynamicTypeSize: DynamicTypeSize {
        let sizes: [DynamicTypeSize] = [.xSmall, .small, .medium, .large, .xLarge, .xxLarge, .xxxLarge, .accessibility1, .accessibility2, .accessibility3, .accessibility4, .accessibility5]
        let current = sizes.firstIndex(of: systemDynamicTypeSize) ?? 3
        let shift = Int(((state.save.settings.textScale - 1) * 5).rounded())
        return sizes[min(max(current + shift, 0), sizes.count - 1)]
    }

    private var reduceMotion: Bool {
        systemReduceMotion || state.save.settings.reduceMotionOverride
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
