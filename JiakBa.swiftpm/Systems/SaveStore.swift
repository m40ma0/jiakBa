import Foundation

enum SaveStore {
    private static var folder: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("JiakBa", isDirectory: true)
    }

    private static var file: URL { folder.appendingPathComponent("save.json") }

    static func load() -> SaveGame {
        guard FileManager.default.fileExists(atPath: file.path) else { return SaveGame() }
        do { return try JSONDecoder().decode(SaveGame.self, from: Data(contentsOf: file)) }
        catch {
            let stamp = ISO8601DateFormatter().string(from: Date()).replacingOccurrences(of: ":", with: "-")
            let backup = folder.appendingPathComponent("save-unreadable-\(stamp).json")
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try? FileManager.default.copyItem(at: file, to: backup)
            return SaveGame()
        }
    }

    static func save(_ game: SaveGame) {
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(game)
            try data.write(to: file, options: .atomic)
        } catch {
            // A save failure must never stop the story.
        }
    }
}
