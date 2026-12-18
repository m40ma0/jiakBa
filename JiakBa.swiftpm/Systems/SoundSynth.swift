import Foundation

enum SoundSynth {
    static func ambience(kind: String, seconds: Double = 10, sampleRate: Int = 22_050) -> Data {
        let count = max(1, Int(seconds * Double(sampleRate)))
        var pcm = Data(capacity: count * 2)
        var seed: UInt64 = 0x51A7B00B
        var lowPass = 0.0
        for index in 0..<count {
            seed = 2862933555777941757 &* seed &+ 3037000493
            let noise = Double(Int32(truncatingIfNeeded: seed >> 32)) / Double(Int32.max)
            let time = Double(index) / Double(sampleRate)
            let value: Double
            switch kind {
            case "rain":
                lowPass += (noise - lowPass) * 0.035
                value = lowPass * 0.36
            case "fan":
                value = sin(2 * .pi * 72 * time) * 0.11 + noise * 0.025
            case "insects":
                let pulse = max(0, sin(2 * .pi * 0.7 * time))
                value = sin(2 * .pi * 5100 * time) * pulse * 0.035 + noise * 0.006
            case "koel":
                let period = 2.7
                let call = time.truncatingRemainder(dividingBy: period)
                let repetition = floor(time / period)
                let rise = pow(1.03, repetition)
                let firstSyllable = call < 0.15
                let secondSyllable = call >= 0.24 && call < 0.48
                if firstSyllable || secondSyllable {
                    let localTime = firstSyllable ? call : call - 0.24
                    let span = firstSyllable ? 0.15 : 0.24
                    let progress = localTime / span
                    let base = (firstSyllable ? 600.0 : 740.0) * rise
                    let frequency = base + (firstSyllable ? 170.0 : 210.0) * progress
                    let envelope = min(1, progress * 10) * max(0, 1 - progress)
                    value = (sin(2 * .pi * frequency * localTime)
                        + 0.25 * sin(4 * .pi * frequency * localTime)) * envelope * 0.10
                } else { value = noise * 0.001 }
            case "kopitiam":
                let syllable = sin(2 * .pi * 3.2 * time)
                value = noise * 0.06 * (0.45 + abs(syllable) * 0.55)
            default:
                value = lowPass * 0.07 + noise * 0.018
                lowPass += (noise - lowPass) * 0.008
            }
            let fade = min(1, Double(index) / 4400) * min(1, Double(count - index) / 4400)
            let sample = Int16(max(-1, min(1, value * fade)) * Double(Int16.max))
            var little = sample.littleEndian
            withUnsafeBytes(of: &little) { pcm.append(contentsOf: $0) }
        }
        return wav(pcm: pcm, sampleRate: sampleRate)
    }

    static func pluck(frequency: Double, duration: Double = 1.2, sampleRate: Int = 22_050, warmth: Int = 0) -> Data {
        let count = max(1, Int(duration * Double(sampleRate)))
        var pcm = Data(capacity: count * 2)
        let delayCount = max(2, Int(Double(sampleRate) / max(30, frequency)))
        var seed = UInt64(max(1, Int(frequency * 1000))) ^ 0x9E3779B97F4A7C15
        var delay = (0..<delayCount).map { _ -> Double in
            seed ^= seed << 13; seed ^= seed >> 7; seed ^= seed << 17
            return Double(Int32(truncatingIfNeeded: seed >> 32)) / Double(Int32.max) * 0.55
        }
        for index in 0..<count {
            let t = Double(index) / Double(sampleRate)
            let cursor = index % delayCount
            let next = (cursor + 1) % delayCount
            let string = delay[cursor]
            delay[cursor] = (delay[cursor] + delay[next]) * 0.5 * 0.996
            let pad = warmth >= 3 ? sin(2 * .pi * frequency * 0.5 * t) * exp(-0.65 * t) * 0.025 : 0
            let attack = min(1, t / 0.004)
            let value = string * 0.20 * attack + pad
            let sample = Int16(max(-1, min(1, value)) * Double(Int16.max))
            var little = sample.littleEndian
            withUnsafeBytes(of: &little) { pcm.append(contentsOf: $0) }
        }
        return wav(pcm: pcm, sampleRate: sampleRate)
    }

    static func thunder(duration: Double = 2.8, sampleRate: Int = 22_050) -> Data {
        let count = max(1, Int(duration * Double(sampleRate)))
        var pcm = Data(capacity: count * 2)
        var seed: UInt64 = 0x7A4D3C21
        var rumble = 0.0
        for index in 0..<count {
            seed = 2862933555777941757 &* seed &+ 3037000493
            let noise = Double(Int32(truncatingIfNeeded: seed >> 32)) / Double(Int32.max)
            let t = Double(index) / Double(sampleRate)
            rumble += (noise - rumble) * 0.018
            let envelope = exp(-2.1 * t)
            let crackle = t < 0.045 ? noise * (1 - t / 0.045) * 0.16 : 0
            let lowTone = sin(2 * .pi * 48 * t) * 0.16 + sin(2 * .pi * 71 * t) * 0.08
            let sampleValue = (rumble * 0.70 + lowTone) * envelope * 0.45 + crackle
            let sample = Int16(max(-1, min(1, sampleValue)) * Double(Int16.max))
            var little = sample.littleEndian
            withUnsafeBytes(of: &little) { pcm.append(contentsOf: $0) }
        }
        return wav(pcm: pcm, sampleRate: sampleRate)
    }

    static func tone(frequency: Double, duration: Double, volume: Double = 0.12, sampleRate: Int = 22_050) -> Data {
        let count = max(1, Int(duration * Double(sampleRate)))
        var pcm = Data(capacity: count * 2)
        for index in 0..<count {
            let phase = Double(index) / Double(sampleRate)
            let envelope = min(1, Double(index) / 500) * min(1, Double(count - index) / 1800)
            let sample = Int16(max(-1, min(1, sin(phase * frequency * 2 * .pi) * volume * envelope)) * Double(Int16.max))
            var little = sample.littleEndian
            withUnsafeBytes(of: &little) { pcm.append(contentsOf: $0) }
        }
        return wav(pcm: pcm, sampleRate: sampleRate)
    }

    static func babblePlaceholder() -> Data {
        let frequencies = [390.0, 510.0, 430.0, 570.0]
        var combined = Data()
        for frequency in frequencies {
            let wavData = tone(frequency: frequency, duration: 0.22, volume: 0.045)
            combined.append(wavData.dropFirst(44))
        }
        return wav(pcm: combined, sampleRate: 22_050)
    }

    private static func wav(pcm: Data, sampleRate: Int) -> Data {
        var result = Data()
        result.append(contentsOf: Array("RIFF".utf8))
        append(UInt32(36 + pcm.count), to: &result)
        result.append(contentsOf: Array("WAVEfmt ".utf8))
        append(UInt32(16), to: &result)
        append(UInt16(1), to: &result)
        append(UInt16(1), to: &result)
        append(UInt32(sampleRate), to: &result)
        append(UInt32(sampleRate * 2), to: &result)
        append(UInt16(2), to: &result)
        append(UInt16(16), to: &result)
        result.append(contentsOf: Array("data".utf8))
        append(UInt32(pcm.count), to: &result)
        result.append(pcm)
        return result
    }

    private static func append<T: FixedWidthInteger>(_ value: T, to data: inout Data) {
        var little = value.littleEndian
        withUnsafeBytes(of: &little) { data.append(contentsOf: $0) }
    }
}
