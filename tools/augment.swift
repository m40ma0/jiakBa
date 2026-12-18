#!/usr/bin/env swift
import AVFoundation
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let inputRoot = root.appendingPathComponent("data/ear/train", isDirectory: true)
let noiseRoot = root.appendingPathComponent("data/ear/noise", isDirectory: true)
let outputRoot = root.appendingPathComponent("data/ear/train_aug", isDirectory: true)
let fm = FileManager.default

func files(_ folder: URL, extensions: Set<String>) -> [URL] {
    guard let list = try? fm.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil) else { return [] }
    return list.filter { $0.hasDirectoryPath || extensions.contains($0.pathExtension.lowercased()) }
}

func readMono(_ url: URL) throws -> (samples: [Float], rate: Double) {
    let file = try AVAudioFile(forReading: url)
    let format = file.processingFormat
    let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(file.length))!
    try file.read(into: buffer)
    guard let channels = buffer.floatChannelData else { throw NSError(domain: "augment", code: 1) }
    let count = Int(buffer.frameLength), channelCount = Int(format.channelCount)
    var samples = [Float](repeating: 0, count: count)
    for channel in 0..<channelCount { for index in 0..<count { samples[index] += channels[channel][index] / Float(channelCount) } }
    return (samples, format.sampleRate)
}

func writeMono(_ samples: [Float], rate: Double, to url: URL) throws {
    let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: rate, channels: 1, interleaved: false)!
    let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(samples.count))!
    buffer.frameLength = AVAudioFrameCount(samples.count)
    samples.withUnsafeBufferPointer { source in
        if let source = source.baseAddress, let destination = buffer.floatChannelData?[0] { destination.update(from: source, count: samples.count) }
    }
    try AVAudioFile(forWriting: url, settings: format.settings, commonFormat: .pcmFormatFloat32, interleaved: false).write(from: buffer)
}

func changeSpeed(_ input: [Float], factor: Double) -> [Float] {
    let outputCount = max(1, Int(Double(input.count) / factor))
    return (0..<outputCount).map { index in
        let sourcePosition = min(Double(input.count - 1), Double(index) * factor)
        let lower = Int(sourcePosition), upper = min(input.count - 1, lower + 1)
        let mix = Float(sourcePosition - Double(lower))
        return input[lower] * (1 - mix) + input[upper] * mix
    }
}

func mixedWithNoise(_ input: [Float], noise: [Float], gain: Float) -> [Float] {
    guard !noise.isEmpty else { return input.map { $0 * gain } }
    let offset = input.count / 3
    return input.indices.map { index in
        let noiseSample = noise[(index + offset) % noise.count] * 0.10
        return max(-1, min(1, input[index] * gain + noiseSample))
    }
}

func allAudio(_ folder: URL) -> [URL] {
    guard let children = try? fm.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil) else { return [] }
    return children.flatMap { child -> [URL] in
        child.hasDirectoryPath ? allAudio(child) : (["caf", "wav", "m4a"].contains(child.pathExtension.lowercased()) ? [child] : [])
    }
}

let noises = allAudio(noiseRoot).compactMap { try? readMono($0).samples }
let classes = files(inputRoot, extensions: []).filter(\.hasDirectoryPath)
guard !classes.isEmpty else {
    fputs("No sliced training clips found. Run tools/slice.swift after adding recordings.\n", stderr)
    exit(2)
}
var written = 0
for classFolder in classes {
    let label = classFolder.lastPathComponent
    let destination = outputRoot.appendingPathComponent(label, isDirectory: true)
    try fm.createDirectory(at: destination, withIntermediateDirectories: true)
    for sourceURL in files(classFolder, extensions: ["caf", "wav", "m4a"]) {
        do {
            let source = try readMono(sourceURL)
            let stem = sourceURL.deletingPathExtension().lastPathComponent
            let cleanURL = destination.appendingPathComponent("\(stem)_clean.caf")
            try writeMono(source.samples, rate: source.rate, to: cleanURL)
            written += 1
            let noise = noises.isEmpty ? [] : noises[written % noises.count]
            try writeMono(mixedWithNoise(source.samples, noise: noise, gain: 1), rate: source.rate, to: destination.appendingPathComponent("\(stem)_noise.caf"))
            for cents in [-100.0, 100.0] {
                let ratio = pow(2, cents / 1200)
                try writeMono(changeSpeed(source.samples, factor: 1 / ratio), rate: source.rate, to: destination.appendingPathComponent("\(stem)_pitch_\(Int(cents)).caf"))
            }
            for factor in [0.9, 1.1] {
                try writeMono(changeSpeed(source.samples, factor: factor), rate: source.rate, to: destination.appendingPathComponent("\(stem)_speed_\(factor).caf"))
            }
            for decibels in [-4.0, 4.0] {
                let gain = Float(pow(10, decibels / 20))
                try writeMono(source.samples.map { max(-1, min(1, $0 * gain)) }, rate: source.rate, to: destination.appendingPathComponent("\(stem)_gain_\(Int(decibels)).caf"))
            }
        } catch {
            fputs("Could not augment \(sourceURL.lastPathComponent): \(error)\n", stderr)
        }
    }
}
print("Created \(written) clean source clips and noise, pitch, speed, and gain variants under data/ear/train_aug/.")
