#!/usr/bin/env swift
import AVFoundation
import Foundation

struct AudioSource {
    let url: URL
    let label: String
    let isBackground: Bool
    let destination: URL
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let rawRoot = root.appendingPathComponent("data/ear/raw", isDirectory: true)
let testRoot = root.appendingPathComponent("data/ear/test", isDirectory: true)
let testClipsRoot = root.appendingPathComponent("data/ear/test_clips", isDirectory: true)
let trainRoot = root.appendingPathComponent("data/ear/train", isDirectory: true)
let fm = FileManager.default

func audioFiles(in folder: URL) -> [URL] {
    guard let values = try? fm.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil) else { return [] }
    return values.filter { ["m4a", "caf", "wav", "aiff", "aif"].contains($0.pathExtension.lowercased()) }
}

func readMono(_ url: URL) throws -> (samples: [Float], sampleRate: Double) {
    let file = try AVAudioFile(forReading: url)
    let format = file.processingFormat
    let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(file.length))!
    try file.read(into: buffer)
    guard let channels = buffer.floatChannelData else { throw NSError(domain: "slice", code: 1) }
    let channelCount = Int(format.channelCount)
    let frames = Int(buffer.frameLength)
    var mono = [Float](repeating: 0, count: frames)
    for channel in 0..<channelCount {
        for index in 0..<frames { mono[index] += channels[channel][index] / Float(channelCount) }
    }
    return (mono, format.sampleRate)
}

func writeMono(_ samples: [Float], sampleRate: Double, to url: URL) throws {
    let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: sampleRate, channels: 1, interleaved: false)!
    let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(samples.count))!
    buffer.frameLength = AVAudioFrameCount(samples.count)
    samples.withUnsafeBufferPointer { source in
        if let source = source.baseAddress, let destination = buffer.floatChannelData?[0] {
            destination.update(from: source, count: samples.count)
        }
    }
    let file = try AVAudioFile(forWriting: url, settings: format.settings, commonFormat: .pcmFormatFloat32, interleaved: false)
    try file.write(from: buffer)
}

func slice(_ source: AudioSource) throws -> Int {
    let audio = try readMono(source.url)
    let samplesPerSecond = Int(audio.sampleRate)
    let window = samplesPerSecond
    let hop = source.isBackground ? samplesPerSecond / 2 : samplesPerSecond * 3 / 4
    guard audio.samples.count >= window else { return 0 }
    try fm.createDirectory(at: source.destination, withIntermediateDirectories: true)
    let stem = source.url.deletingPathExtension().lastPathComponent
    var outputIndex = 0
    var offset = 0
    while offset + window <= audio.samples.count {
        let end = offset + window
        let meanSquare = audio.samples[offset..<end].reduce(0.0) { $0 + Double($1 * $1) } / Double(window)
        let rms = sqrt(meanSquare)
        if source.isBackground || rms >= 0.003 {
            let peak = audio.samples[offset..<end].map { abs($0) }.max() ?? 0
            if peak >= 0.008 {
                let filename = String(format: "%@_%04d.caf", stem, outputIndex)
                try writeMono(Array(audio.samples[offset..<end]), sampleRate: audio.sampleRate, to: source.destination.appendingPathComponent(filename))
                outputIndex += 1
            }
        }
        offset += hop
    }
    return outputIndex
}

func sources(in folder: URL, output: URL) -> [AudioSource] {
    guard let classes = try? fm.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil) else { return [] }
    return classes.filter { $0.hasDirectoryPath }.flatMap { classFolder in
        audioFiles(in: classFolder).map { file in
            AudioSource(url: file, label: classFolder.lastPathComponent,
                        isBackground: classFolder.lastPathComponent == "background",
                        destination: output.appendingPathComponent(classFolder.lastPathComponent, isDirectory: true))
        }
    }
}

let trainingSources = sources(in: rawRoot, output: trainRoot)
let testingSources = sources(in: testRoot, output: testClipsRoot)
guard !trainingSources.isEmpty || !testingSources.isEmpty else {
    fputs("No audio found. Add files under data/ear/raw/<class>/ and held-out speakers under data/ear/test/<class>/.\n", stderr)
    exit(2)
}
var total = 0
for source in trainingSources + testingSources {
    do { total += try slice(source) }
    catch { fputs("Could not slice \(source.url.lastPathComponent): \(error)\n", stderr) }
}
print("Wrote \(total) mono one-second clips at or above the source sample rate (recommended ≥16 kHz).")
