import Foundation

enum VoiceResolution {
    case recording(URL)
    case babble(Data, caption: String)
}

enum VoiceBank {
    private struct Manifest: Codable {
        var speaker = "Family"
        var relationship = ""
        var consentNoted = false
        var consentDate: String?
        var lines: [String: String] = [:]
        var speakers: [String: String] = [:]

        private enum CodingKeys: String, CodingKey { case speaker, relationship, consentNoted, consentDate, lines, speakers }

        init() { }

        init(from decoder: Decoder) throws {
            let values = try decoder.container(keyedBy: CodingKeys.self)
            speaker = try values.decodeIfPresent(String.self, forKey: .speaker) ?? "Family"
            relationship = try values.decodeIfPresent(String.self, forKey: .relationship) ?? ""
            consentNoted = try values.decodeIfPresent(Bool.self, forKey: .consentNoted) ?? false
            consentDate = try values.decodeIfPresent(String.self, forKey: .consentDate)
            lines = try values.decodeIfPresent([String: String].self, forKey: .lines) ?? [:]
            speakers = try values.decodeIfPresent([String: String].self, forKey: .speakers) ?? [:]
        }
    }

    static func resolve(_ lineID: String, caption: String) -> VoiceResolution {
        let packFolder = packFolder(named: "Family")
        let family = packFolder.appendingPathComponent("manifest.json")
        if let data = try? Data(contentsOf: family),
           let manifest = try? JSONDecoder().decode(Manifest.self, from: data),
           manifest.consentNoted,
           let filename = manifest.lines[lineID] {
            let voice = packFolder.appendingPathComponent(filename)
            if FileManager.default.fileExists(atPath: voice.path) { return .recording(voice) }
        }
        let bundled = ResourceLocator.url("\(lineID).m4a", subdirectory: "Voices")
        if let bundled { return .recording(bundled) }
        return .babble(SoundSynth.babblePlaceholder(), caption: "Babble placeholder — not Hokkien. \(caption)")
    }

    static func helperRecordingURL(for wordID: String) -> URL? {
        let folder = packFolder(named: "Helper")
        let manifestURL = folder.appendingPathComponent("manifest.json")
        guard let data = try? Data(contentsOf: manifestURL),
              let manifest = try? JSONDecoder().decode(Manifest.self, from: data),
              manifest.consentNoted,
              let filename = manifest.lines["helper_\(wordID)"] else { return nil }
        let url = folder.appendingPathComponent(filename)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    static func familySpeaker(for lineID: String) -> String? {
        let folder = packFolder(named: "Family")
        guard let data = try? Data(contentsOf: folder.appendingPathComponent("manifest.json")),
              let manifest = try? JSONDecoder().decode(Manifest.self, from: data),
              manifest.consentNoted, manifest.lines[lineID] != nil else { return nil }
        return manifest.speakers[lineID] ?? manifest.speaker
    }

    static var familyCredits: [String] {
        let folder = packFolder(named: "Family")
        guard let data = try? Data(contentsOf: folder.appendingPathComponent("manifest.json")),
              let manifest = try? JSONDecoder().decode(Manifest.self, from: data), manifest.consentNoted else { return [] }
        let names = Set(manifest.speakers.values.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty })
        return names.isEmpty && !manifest.lines.isEmpty ? [manifest.speaker] : names.sorted()
    }

    static var helperCredits: [String] {
        let folder = packFolder(named: "Helper")
        guard let data = try? Data(contentsOf: folder.appendingPathComponent("manifest.json")),
              let manifest = try? JSONDecoder().decode(Manifest.self, from: data), manifest.consentNoted else { return [] }
        let names = Set(manifest.speakers.values.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty })
        return names.isEmpty && !manifest.lines.isEmpty ? [manifest.speaker] : names.sorted()
    }

    static func setRecording(_ filename: String, for lineID: String, speaker: String, relationship: String = "", consent: Bool, pack: String = "Family") {
        let folder = packFolder(named: pack)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let manifestURL = folder.appendingPathComponent("manifest.json")
            var manifest = (try? JSONDecoder().decode(Manifest.self, from: Data(contentsOf: manifestURL))) ?? Manifest()
            manifest.speaker = speaker
            manifest.relationship = relationship
            manifest.consentNoted = consent
            manifest.consentDate = ISO8601DateFormatter().string(from: Date())
            manifest.lines[lineID] = filename
            manifest.speakers[lineID] = speaker
            try JSONEncoder().encode(manifest).write(to: manifestURL, options: .atomic)
        } catch {
            // A voice that cannot be registered remains on disk and is not treated as active.
        }
    }

    private static func packFolder(named name: String) -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("VoicePacks/\(name)", isDirectory: true)
    }
}
