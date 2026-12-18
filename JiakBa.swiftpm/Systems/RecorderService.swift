import AVFoundation
import Combine
import Foundation

@MainActor
final class RecorderService: ObservableObject {
    static let shared = RecorderService()
    @Published private(set) var isRecording = false
    @Published private(set) var lastCompletedURL: URL?
    @Published private(set) var inputLevel = 0.0
    private var recorder: AVAudioRecorder?
    private var activeURL: URL?
    private var player: AVAudioPlayer?
    private var durationTask: Task<Void, Never>?
    private var meterTask: Task<Void, Never>?

    private init() { }

    func startRecording(fileStem: String, folder: String) async throws -> URL {
        let permitted = await AVAudioApplication.requestRecordPermission()
        guard permitted else { throw RecorderError.permissionDenied }
        let safeStem = fileStem.filter { $0.isLetter || $0.isNumber || $0 == "_" || $0 == "-" }
        let root = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(folder, isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let url = root.appendingPathComponent("\(safeStem)_\(UUID().uuidString).m4a")
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
            try session.setActive(true)
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44_100,
                AVNumberOfChannelsKey: 1,
                AVEncoderBitRateKey: 64_000
            ]
            let newRecorder = try AVAudioRecorder(url: url, settings: settings)
            newRecorder.isMeteringEnabled = true
            guard newRecorder.record() else { throw RecorderError.recordingUnavailable }
            let duration = folder == "Memories" ? 300.0 : 30.0
            recorder = newRecorder
            activeURL = url
            lastCompletedURL = nil
            isRecording = true
            meterTask?.cancel()
            meterTask = Task { @MainActor [weak self, weak newRecorder] in
                while !Task.isCancelled, let self, let newRecorder,
                      self.recorder === newRecorder, self.isRecording {
                    newRecorder.updateMeters()
                    let decibels = Double(newRecorder.averagePower(forChannel: 0))
                    self.inputLevel = max(0, min(1, (decibels + 54) / 54))
                    try? await Task.sleep(for: .milliseconds(100))
                }
            }
            durationTask?.cancel()
            durationTask = Task { @MainActor [weak self, weak newRecorder] in
                try? await Task.sleep(for: .seconds(duration))
                guard let self, let newRecorder, self.recorder === newRecorder, newRecorder.isRecording else { return }
                self.stopRecording()
            }
            return url
        } catch {
            try? FileManager.default.removeItem(at: url)
            try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try? session.setActive(true)
            throw error
        }
    }

    func stopRecording() -> URL? {
        recorder?.stop()
        durationTask?.cancel()
        durationTask = nil
        meterTask?.cancel()
        meterTask = nil
        recorder = nil
        isRecording = false
        inputLevel = 0
        lastCompletedURL = activeURL
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        return activeURL
    }

    func play(_ url: URL) {
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        player = try? AVAudioPlayer(contentsOf: url)
        player?.prepareToPlay()
        player?.play()
    }
}

enum RecorderError: Error { case permissionDenied, recordingUnavailable }
