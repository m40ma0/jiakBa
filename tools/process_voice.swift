#!/usr/bin/env swift
import AVFoundation
import Foundation

enum ProcessingError: Error, CustomStringConvertible {
    case usage
    case unsupportedAudio
    case conversionFailed(String)
    case outputExists(URL)

    var description: String {
        switch self {
        case .usage: "Usage: swift tools/process_voice.swift <chosen-take> <output-id.m4a> [--replace]"
        case .unsupportedAudio: "The input audio could not be decoded as PCM."
        case let .conversionFailed(message): "Audio conversion failed: \(message)"
        case let .outputExists(url): "Refusing to overwrite \(url.path). Pass --replace only after checking the existing file."
        }
    }
}

func readMono44100(_ url: URL) throws -> [Float] {
    let file = try AVAudioFile(forReading: url)
    let inputFormat = file.processingFormat
    let input = AVAudioPCMBuffer(pcmFormat: inputFormat, frameCapacity: AVAudioFrameCount(file.length))!
    try file.read(into: input)
    guard let converter = AVAudioConverter(from: inputFormat, to: AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!) else {
        throw ProcessingError.unsupportedAudio
    }
    let estimatedFrames = Int(Double(input.frameLength) * 44_100 / inputFormat.sampleRate) + 2048
    let output = AVAudioPCMBuffer(pcmFormat: converter.outputFormat, frameCapacity: AVAudioFrameCount(estimatedFrames))!
    var suppliedInput = false
    var conversionError: NSError?
    converter.convert(to: output, error: &conversionError) { _, status in
        guard !suppliedInput else { status.pointee = .noDataNow; return nil }
        suppliedInput = true
        status.pointee = .haveData
        return input
    }
    if let conversionError { throw ProcessingError.conversionFailed(conversionError.localizedDescription) }
    guard let channel = output.floatChannelData?.pointee, output.frameLength > 0 else { throw ProcessingError.unsupportedAudio }
    return Array(UnsafeBufferPointer(start: channel, count: Int(output.frameLength)))
}

func trim(_ samples: [Float], sampleRate: Double, threshold: Float = 0.002) -> [Float] {
    guard !samples.isEmpty else { return samples }
    let first = samples.firstIndex { abs($0) >= threshold } ?? 0
    let last = samples.lastIndex { abs($0) >= threshold } ?? (samples.count - 1)
    let padding = Int(sampleRate * 0.08)
    let start = max(0, first - padding)
    let end = min(samples.count, last + padding + 1)
    return Array(samples[start..<end])
}

func normalize(_ samples: [Float]) -> [Float] {
    guard !samples.isEmpty else { return samples }
    let squareSum = samples.reduce(0.0) { $0 + Double($1 * $1) }
    let rms = sqrt(squareSum / Double(samples.count))
    guard rms > 0.000_001 else { return samples }
    let target = pow(10.0, -16.0 / 20.0)
    let peak = Double(samples.map(abs).max() ?? 0)
    let gain = min(target / rms, peak > 0 ? pow(10.0, -1.0 / 20.0) / peak : 1)
    return samples.map { Float(max(-1, min(1, Double($0) * gain))) }
}

do {
    let arguments = Array(CommandLine.arguments.dropFirst())
    guard arguments.count == 2 || arguments.count == 3 else { throw ProcessingError.usage }
    let source = URL(fileURLWithPath: arguments[0]).standardizedFileURL
    let outputName = arguments[1]
    let replace = arguments.count == 3 && arguments[2] == "--replace"
    guard outputName.hasSuffix(".m4a"), !outputName.contains("/"), outputName != ".m4a" else { throw ProcessingError.usage }
    let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
    let destination = root.appendingPathComponent("JiakBa.swiftpm/Resources/Voices/\(outputName)")
    let temporaryDestination = destination.deletingLastPathComponent()
        .appendingPathComponent(".processing-\(UUID().uuidString).m4a")
    guard FileManager.default.fileExists(atPath: source.path) else { throw CocoaError(.fileNoSuchFile) }
    let fm = FileManager.default
    defer { try? fm.removeItem(at: temporaryDestination) }
    try fm.createDirectory(at: destination.deletingLastPathComponent(), withIntermediateDirectories: true)
    if fm.fileExists(atPath: destination.path) {
        guard replace else { throw ProcessingError.outputExists(destination) }
    }

    let sourceSamples = try readMono44100(source)
    let trimmed = trim(sourceSamples, sampleRate: 44_100)
    let samples = normalize(trimmed)
    guard !samples.isEmpty else { throw ProcessingError.unsupportedAudio }
    let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!
    let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(samples.count))!
    buffer.frameLength = AVAudioFrameCount(samples.count)
    samples.withUnsafeBufferPointer { source in
        if let base = source.baseAddress, let destination = buffer.floatChannelData?.pointee {
            destination.update(from: base, count: samples.count)
        }
    }
    let settings: [String: Any] = [
        AVFormatIDKey: kAudioFormatMPEG4AAC,
        AVSampleRateKey: 44_100,
        AVNumberOfChannelsKey: 1,
        AVEncoderBitRateKey: 64_000,
        AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
    ]
    let output = try AVAudioFile(forWriting: temporaryDestination, settings: settings)
    try output.write(from: buffer)
    if fm.fileExists(atPath: destination.path) {
        _ = try fm.replaceItemAt(destination, withItemAt: temporaryDestination)
    } else {
        try fm.moveItem(at: temporaryDestination, to: destination)
    }
    print("Processed \(source.lastPathComponent) → \(destination.path)")
    print("Mono AAC · 44.1 kHz · 64 kbps · trimmed with 80 ms padding · RMS target −16 dBFS · peak capped at −1 dBFS")
    print("Take selection remains manual: listen to all takes first and pass the clearest natural take here.")
} catch {
    fputs("\(error)\n", stderr)
    exit(2)
}
