import Foundation

enum CameraShot: Sendable {
    case follow
    case focus(interactableID: String, zoom: Double)
    case liftRide(from: ZoneID, to: ZoneID)
}

enum MomentWeather: String, Sendable { case clear, cloudy, storm, clearing }

enum MomentStep: Sendable {
    case caption(LText)
    case hint(LText)
    case say(String)
    case sayPlain(SpeakerID, LText, audioID: String?)
    case gesture(SpeakerID, Gesture)
    case walkNPC(SpeakerID, to: String)
    case waitPlayerAt(String, hint: LText)
    case clues([String])
    case journal(String)
    case talkBoard(offer: [String], expect: [String]?)
    case ear(clipID: String, page: String?)
    case choice([ChoiceOption])
    case warmth(Int)
    case camera(CameraShot)
    case time(hour: Double, over: Double)
    case weather(MomentWeather)
    case sfx(String)
    case music(String)
    case memory(String)
    case fade(out: Double, hold: Double, in: Double)
    case wait(Double)
    case endCard(LText)
    case setFlag(String)
    case branch(flag: String, then: [MomentStep], else: [MomentStep])
}

enum MomentTrigger: Sendable { case onStart, enterZone(ZoneID), interact(String), daily, after(String) }

struct Moment: Sendable {
    let id: String
    let zone: ZoneID
    let trigger: MomentTrigger
    let steps: [MomentStep]
}
