import AVFoundation
import Foundation

@MainActor
final class AudioDirector {
    static let shared = AudioDirector()
    private var players: [AVAudioPlayer] = []
    private var ambiencePlayer: AVAudioPlayer?
    private var musicPlayer: AVAudioPlayer?
    private var ambienceGeneration = UUID()
    private var musicGeneration = UUID()
    private var settings = AppSettings()
    private var ambienceBaseVolume: Float = 0.4
    private var musicBaseVolume: Float = 0.25

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    func applySettings(_ settings: AppSettings) {
        self.settings = settings
        ambiencePlayer?.setVolume(ambienceBaseVolume * Float(settings.ambienceVolume * settings.masterVolume), fadeDuration: 0.25)
        musicPlayer?.volume = musicBaseVolume * Float(settings.musicVolume * settings.masterVolume)
    }

    func playSeal() { playTone(frequency: 140, duration: 0.24, volume: 0.2) }
    func playClick() { playTone(frequency: 760, duration: 0.045, volume: 0.05) }
    func playCardPickup() { playTone(frequency: 690, duration: 0.09, volume: 0.04) }
    func playCardDrop() { playTone(frequency: 480, duration: 0.10, volume: 0.045) }
    func playWrongMatch() { playTone(frequency: 185, duration: 0.12, volume: 0.045) }
    func playPageTurn() { playTone(frequency: 330, duration: 0.075, volume: 0.035) }
    func playLantern() { playTone(frequency: 880, duration: 0.16, volume: 0.035) }
    func playLiftDing() { playTone(frequency: 1318, duration: 0.7, volume: 0.08) }
    func playThunder() {
        Task {
            let data = await Task.detached(priority: .utility) { SoundSynth.thunder() }.value
            self.play(data: data, volume: 0.38 * Float(self.settings.masterVolume))
        }
    }
    func startAmbience(zone: ZoneID, weather: WeatherState, hour: Double, settings: AppSettings) {
        ambienceGeneration = UUID()
        let generation = ambienceGeneration
        let kind: String
        if weather == .storm || weather == .clearing { kind = "rain" }
        else if hour >= 5 && hour < 8 { kind = "koel" }
        else if zone == .bedroom || zone == .kitchen || zone == .livingRoom { kind = "fan" }
        else if zone == .kopitiam { kind = "kopitiam" }
        else if hour < 5 || hour >= 20 { kind = "insects" }
        else { kind = "traffic" }
        ambienceBaseVolume = Float(zone == .bedroom || zone == .kitchen || zone == .livingRoom ? 0.25 : 0.45)
        let volume = ambienceBaseVolume * Float(settings.ambienceVolume * settings.masterVolume)
        Task {
            let data = await Task.detached(priority: .utility) { SoundSynth.ambience(kind: kind) }.value
            guard generation == ambienceGeneration, let next = try? AVAudioPlayer(data: data) else { return }
            next.numberOfLoops = -1
            next.volume = 0
            next.prepareToPlay()
            next.play()
            ambiencePlayer?.setVolume(0, fadeDuration: 0.45)
            ambiencePlayer = next
            next.setVolume(volume, fadeDuration: 0.45)
        }
    }

    func playMusic(warmth: Int, settings: AppSettings) {
        self.settings = settings
        let notes = [293.66, 329.63, 369.99, 440.0, 493.88]
        let index = (warmth + Int(Date().timeIntervalSince1970 / 8)) % notes.count
        let frequency = notes[index]
        musicBaseVolume = Float(warmth >= 3 ? 0.4 : 0.22)
        let generation = UUID()
        musicGeneration = generation
        Task {
            let data = await Task.detached(priority: .utility) { SoundSynth.pluck(frequency: frequency, warmth: warmth) }.value
            guard generation == musicGeneration, let next = try? AVAudioPlayer(data: data) else { return }
            next.volume = musicBaseVolume * Float(self.settings.musicVolume * self.settings.masterVolume)
            next.prepareToPlay()
            next.play()
            musicPlayer = next
        }
    }

    func playFamilyLine(_ lineID: String, caption: String, rate: Float = 1) {
        switch VoiceBank.resolve(lineID, caption: caption) {
        case let .recording(url):
            guard let player = try? AVAudioPlayer(contentsOf: url) else { return }
            retainAndPlay(player, rate: rate, volume: Float(settings.voiceVolume * settings.masterVolume))
        case let .babble(data, _):
            play(data: data, rate: rate, volume: Float(settings.voiceVolume * settings.masterVolume))
        }
    }

    func duration(for lineID: String, caption: String, rate: Float = 1) -> TimeInterval {
        switch VoiceBank.resolve(lineID, caption: caption) {
        case let .recording(url):
            return (try? AVAudioPlayer(contentsOf: url).duration).map { $0 / Double(max(rate, 0.25)) } ?? 1
        case let .babble(data, _):
            return (try? AVAudioPlayer(data: data).duration).map { $0 / Double(max(rate, 0.25)) } ?? 1
        }
    }

    func play(_ url: URL, rate: Float = 1) {
        guard let player = try? AVAudioPlayer(contentsOf: url) else { return }
        retainAndPlay(player, rate: rate, volume: Float(settings.voiceVolume * settings.masterVolume))
    }

    func stopWorldAudio() {
        ambienceGeneration = UUID()
        musicGeneration = UUID()
        ambiencePlayer?.setVolume(0, fadeDuration: 0.35)
        musicPlayer?.setVolume(0, fadeDuration: 0.35)
        ambiencePlayer = nil
        musicPlayer = nil
    }

    private func playTone(frequency: Double, duration: Double, volume: Double) {
        Task {
            let data = await Task.detached(priority: .utility) {
                SoundSynth.tone(frequency: frequency, duration: duration, volume: volume)
            }.value
            self.play(data: data, volume: Float(self.settings.masterVolume))
        }
    }

    private func play(data: Data, rate: Float = 1, volume: Float? = nil) {
        guard let player = try? AVAudioPlayer(data: data) else { return }
        retainAndPlay(player, rate: rate, volume: volume ?? Float(settings.masterVolume))
    }

    private func retainAndPlay(_ player: AVAudioPlayer, rate: Float = 1, volume: Float) {
        players.removeAll { !$0.isPlaying }
        players.append(player)
        player.enableRate = true
        player.rate = rate
        player.volume = max(0, min(1, volume))
        player.prepareToPlay()
        player.play()
    }
}
