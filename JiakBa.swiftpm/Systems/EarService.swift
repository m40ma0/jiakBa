import AVFoundation
import Combine
import CoreAudio
import CoreML
import CoreMedia
import Darwin
import Foundation
import SoundAnalysis

struct EarPrediction: Identifiable, Sendable {
    let label: String
    let confidence: Double
    let time: Double
    let source: String
    var id: String { "\(source)-\(label)-\(time)" }
}

enum EarStatus: Sendable {
    case idle, analyzing, result([EarPrediction]), unsure([EarPrediction]), modelMissing, micDenied, micUnavailable, failure(String), listening
}

@MainActor
final class EarService: ObservableObject {
    @Published private(set) var status: EarStatus = .idle
    @Published private(set) var isListening = false
    private var engine: AVAudioEngine?
    private var streamAnalyzerBox: StreamAnalyzerBox?
    private var streamObservers: [EarResultsObserver] = []
    private var liveFamilyPredictions: [EarPrediction] = []
    private var liveBuiltInPredictions: [EarPrediction] = []
    private var stableFamilyLabel: String?
    private var stableFamilyWindows = 0

    func checkAvailability() {
        if ResourceLocator.url("AhMaEar.mlmodelbin", subdirectory: "Models") == nil
            || ResourceLocator.url("ahma_u_p04.m4a", subdirectory: "Voices") == nil {
            status = .modelMissing
        }
    }

    func analyzeBundledPrologue() {
        guard let clipURL = ResourceLocator.url("ahma_u_p04.m4a", subdirectory: "Voices") else {
            status = .modelMissing
            return
        }
        status = .analyzing
        Task { [weak self] in
            do {
                let predictions = try await Task.detached(priority: .userInitiated) {
                    try Self.analyzeFile(clipURL)
                }.value
                self?.status = predictions.contains(where: { $0.source == "Family model" && $0.confidence >= 0.6 })
                    ? .result(predictions)
                    : .unsure(predictions)
            } catch EarModelError.notInstalled {
                self?.status = .modelMissing
            } catch {
                self?.status = .failure(error.localizedDescription)
            }
        }
    }

    func requestLiveListening() {
        Task { [weak self] in
            guard let self else { return }
            do { _ = try ModelStore.compiledModelURL() }
            catch { self.status = .modelMissing; return }
            let granted = await AVAudioApplication.requestRecordPermission()
            guard granted else { self.status = .micDenied; return }
            self.startStream()
        }
    }

    func stopLiveListening() {
        engine?.inputNode.removeTap(onBus: 0)
        engine?.stop()
        engine = nil
        streamAnalyzerBox = nil
        streamObservers = []
        isListening = false
        liveFamilyPredictions = []
        liveBuiltInPredictions = []
        stableFamilyLabel = nil
        stableFamilyWindows = 0
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        status = .idle
    }

    private func startStream() {
        do {
            let modelURL = try ModelStore.compiledModelURL()
            let model = try MLModel(contentsOf: modelURL)
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)

            let audioEngine = AVAudioEngine()
            engine = audioEngine
            let input = audioEngine.inputNode
            let format = input.outputFormat(forBus: 0)
            guard format.sampleRate > 0, format.channelCount > 0 else {
                audioEngine.stop()
                engine = nil
                try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
                try? session.setActive(true)
                status = .micUnavailable
                return
            }

            let analyzer = SNAudioStreamAnalyzer(format: format)
            let request = try SNClassifySoundRequest(mlModel: model)
            request.windowDuration = CMTime(seconds: 1, preferredTimescale: 44_100)
            request.overlapFactor = 0.5
            let observer = EarResultsObserver { [weak self] predictions in
                Task { @MainActor in
                    guard let self else { return }
                    let recent = Array(predictions.suffix(3))
                    self.liveFamilyPredictions = recent
                    if let top = recent.first, top.confidence >= 0.6 {
                        if top.label == self.stableFamilyLabel { self.stableFamilyWindows += 1 }
                        else { self.stableFamilyLabel = top.label; self.stableFamilyWindows = 1 }
                    } else {
                        self.stableFamilyLabel = nil
                        self.stableFamilyWindows = 0
                    }
                    self.publishLivePredictions()
                }
            }
            let builtInRequest = try SNClassifySoundRequest(classifierIdentifier: .version1)
            let builtInObserver = EarResultsObserver(source: "SoundAnalysis") { [weak self] predictions in
                Task { @MainActor in
                    self?.liveBuiltInPredictions = Array(predictions.suffix(3))
                    self?.publishLivePredictions()
                }
            }
            try analyzer.add(request, withObserver: observer)
            try analyzer.add(builtInRequest, withObserver: builtInObserver)
            let analyzerBox = StreamAnalyzerBox(analyzer: analyzer, observers: [observer, builtInObserver])
            let tapHandler = Self.makeTapHandler(analyzerBox: analyzerBox)
            input.installTap(onBus: 0, bufferSize: 1024, format: format, block: tapHandler)
            try audioEngine.start()
            engine = audioEngine
            streamAnalyzerBox = analyzerBox
            streamObservers = [observer, builtInObserver]
            isListening = true
            status = .listening
        } catch {
            inputCleanup()
            status = .failure(error.localizedDescription)
        }
    }

    private func publishLivePredictions() {
        let predictions = liveFamilyPredictions + liveBuiltInPredictions
        if stableFamilyWindows >= 2 { status = .result(predictions) }
        else { status = .unsure(predictions) }
    }

    private func inputCleanup() {
        engine?.inputNode.removeTap(onBus: 0)
        engine?.stop()
        engine = nil
        streamAnalyzerBox = nil
        streamObservers = []
        isListening = false
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    nonisolated private static func analyzeFile(_ url: URL) throws -> [EarPrediction] {
        let modelURL = try ModelStore.compiledModelURL()
        let model = try MLModel(contentsOf: modelURL)
        let analyzer = try SNAudioFileAnalyzer(url: url)
        let observer = EarResultsObserver()
        let custom = try SNClassifySoundRequest(mlModel: model)
        custom.windowDuration = CMTime(seconds: 1, preferredTimescale: 44_100)
        custom.overlapFactor = 0.5
        let builtinObserver = EarResultsObserver(source: "SoundAnalysis")
        try analyzer.add(custom, withObserver: observer)
        let builtIn = try SNClassifySoundRequest(classifierIdentifier: .version1)
        try analyzer.add(builtIn, withObserver: builtinObserver)
        analyzer.analyze()
        return observer.snapshot() + builtinObserver.snapshot()
    }

    nonisolated private static func makeTapHandler(
        analyzerBox: StreamAnalyzerBox
    ) -> @Sendable (AVAudioPCMBuffer, AVAudioTime) -> Void {
        { @Sendable [analyzerBox] buffer, time in
            analyzerBox.submit(buffer, at: time.sampleTime)
        }
    }
}

/// A private copy of one tap buffer. Safe to send: created here, only read on the analyzer queue.
private final class PCMSnapshot: @unchecked Sendable {
    let buffer: AVAudioPCMBuffer

    init?(copying source: AVAudioPCMBuffer) {
        guard let copy = AVAudioPCMBuffer(pcmFormat: source.format, frameCapacity: source.frameLength) else { return nil }
        copy.frameLength = source.frameLength
        let from = UnsafeMutableAudioBufferListPointer(source.mutableAudioBufferList)
        let to = UnsafeMutableAudioBufferListPointer(copy.mutableAudioBufferList)
        for (src, dst) in zip(from, to) {
            guard let s = src.mData, let d = dst.mData else { continue }
            memcpy(d, s, Int(min(src.mDataByteSize, dst.mDataByteSize)))
        }
        buffer = copy
    }
}

private final class StreamAnalyzerBox: @unchecked Sendable {
    // Request setup finishes before streaming; every analyze call then uses this serial queue.
    private let analyzer: SNAudioStreamAnalyzer
    private let observers: [EarResultsObserver]
    private let queue = DispatchQueue(label: "JiakBa.EarService.StreamAnalyzer")

    init(analyzer: SNAudioStreamAnalyzer, observers: [EarResultsObserver]) {
        self.analyzer = analyzer
        self.observers = observers
    }

    func submit(_ source: AVAudioPCMBuffer, at framePosition: AVAudioFramePosition) {
        guard let snapshot = PCMSnapshot(copying: source) else { return }
        queue.async { [self, snapshot] in
            analyzer.analyze(snapshot.buffer, atAudioFramePosition: framePosition)
        }
    }
}

private final class EarResultsObserver: NSObject, SNResultsObserving, @unchecked Sendable {
    private let lock = NSLock()
    private var predictions: [EarPrediction] = []
    private let source: String
    private let onUpdate: (@Sendable ([EarPrediction]) -> Void)?

    init(source: String = "Family model", onUpdate: (@Sendable ([EarPrediction]) -> Void)? = nil) {
        self.source = source
        self.onUpdate = onUpdate
    }

    func request(_ request: SNRequest, didProduce result: SNResult) {
        guard let classifications = (result as? SNClassificationResult)?.classifications else { return }
        let windowStart = (result as? SNClassificationResult)?.timeRange.start.seconds ?? .nan
        let time = windowStart.isFinite ? windowStart : Date.timeIntervalSinceReferenceDate
        let copied = classifications.prefix(3).map {
            SendableClassification(label: $0.identifier, confidence: Double($0.confidence))
        }
        let values = copied.map {
            EarPrediction(label: $0.label, confidence: $0.confidence, time: time, source: source)
        }
        lock.lock()
        predictions.append(contentsOf: values)
        let snapshot = predictions
        lock.unlock()
        onUpdate?(snapshot)
    }

    func request(_ request: SNRequest, didFailWithError error: Error) { }
    func requestDidComplete(_ request: SNRequest) { }

    func snapshot() -> [EarPrediction] {
        lock.lock()
        defer { lock.unlock() }
        return predictions.sorted { $0.time < $1.time }
    }
}

private struct SendableClassification: Sendable {
    let label: String
    let confidence: Double
}
