import AVFoundation
import Foundation

@MainActor
final class SpeechDirector {
    static let shared = SpeechDirector()
    private let synthesizer = AVSpeechSynthesizer()

    func speak(_ text: String, language: Lang) -> Bool {
        let code: String
        switch language { case .en: code = "en-SG"; case .id: code = "id-ID"; case .fil: code = "fil-PH"; case .my: code = "my-MM" }
        guard let voice = AVSpeechSynthesisVoice(language: code) else { return false }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = voice
        synthesizer.speak(utterance)
        return true
    }
}
