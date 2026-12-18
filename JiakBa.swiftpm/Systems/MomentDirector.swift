import Foundation

@MainActor
final class MomentDirector {
    private weak var state: GameState?
    private var inputContinuation: CheckedContinuation<Void, Never>?
    private var activeMoment: Moment?
    private(set) var stepIndex = 0

    init(state: GameState) { self.state = state }

    func run(_ moment: Moment, resume: Bool = true) async {
        guard let state else { return }
        activeMoment = moment
        let savedStep: Int
        if resume, let checkpoint = state.save.checkpoint, checkpoint.hasPrefix("\(moment.id):"),
           let index = Int(checkpoint.split(separator: ":").last ?? "0") {
            savedStep = min(index, moment.steps.count)
        } else { savedStep = 0 }
        stepIndex = savedStep
        while stepIndex < moment.steps.count {
            let step = moment.steps[stepIndex]
            await execute(step)
            stepIndex += 1
            state.save.checkpoint = "\(moment.id):\(stepIndex)"
            if stepIndex.isMultiple(of: 3) { SaveStore.save(state.save) }
        }
        state.save.completedMoments.insert(moment.id)
        activeMoment = nil
    }

    func resumeAfterPlayerAction() {
        inputContinuation?.resume()
        inputContinuation = nil
    }

    func checkpoint(momentID: String, step: Int) {
        state?.save.checkpoint = "\(momentID):\(step)"
    }

    private func execute(_ step: MomentStep) async {
        guard let state else { return }
        switch step {
        case let .caption(text), let .endCard(text):
            state.momentCaption = text
            await waitForInput()
            state.momentCaption = nil
        case let .hint(text): state.toast = text.text(state.language)
        case let .say(id):
            state.momentLineID = id
            await waitForInput()
            state.momentLineID = nil
        case let .sayPlain(_, text, _):
            state.momentCaption = text
            await waitForInput()
            state.momentCaption = nil
        case let .gesture(_, gesture): state.momentGesture = gesture
        case let .walkNPC(_, marker): state.toast = "A neighbour moves to \(marker)."
        case let .waitPlayerAt(_, hint):
            state.toast = hint.text(state.language)
            await waitForInput()
        case let .clues(_): state.open(.journal); await waitForInput()
        case let .journal(_): state.open(.journal); await waitForInput()
        case let .talkBoard(_, _): state.open(.talkBoard); await waitForInput()
        case let .ear(_, _): state.open(.ear); await waitForInput()
        case let .choice(_): state.momentChoices = []; await waitForInput()
        case let .warmth(amount): state.save.warmth = max(0, state.save.warmth + amount)
        case let .camera(_): break
        case let .time(hour, _): state.worldHour = hour
        case let .weather(weather):
            state.weather = WeatherState(rawValue: weather.rawValue) ?? .clear
        case let .sfx(id): id == "lift" ? AudioDirector.shared.playLiftDing() : AudioDirector.shared.playClick()
        case let .music(_): AudioDirector.shared.playMusic(warmth: state.save.warmth, settings: state.save.settings)
        case let .memory(id): state.save.flags.insert("memory_\(id)")
        case let .fade(_, hold, _), let .wait(hold): try? await Task.sleep(for: .seconds(max(0, hold)))
        case let .setFlag(flag): state.save.flags.insert(flag)
        case let .branch(flag, thenSteps, elseSteps):
            for nested in state.save.flags.contains(flag) ? thenSteps : elseSteps { await execute(nested) }
        }
    }

    private func waitForInput() async {
        await withCheckedContinuation { continuation in inputContinuation = continuation }
    }
}
