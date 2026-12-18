import Foundation

@MainActor
final class MusicDirector {
    private var timer: Timer?

    func start(state: GameState) {
        stop()
        timer = Timer.scheduledTimer(withTimeInterval: 8, repeats: true) { [weak state] _ in
            Task { @MainActor in
                guard let state else { return }
                AudioDirector.shared.playMusic(warmth: state.save.warmth, settings: state.save.settings)
            }
        }
    }

    func stop() { timer?.invalidate(); timer = nil }
}
