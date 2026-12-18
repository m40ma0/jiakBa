import CoreML
import Foundation

enum EarModelError: Error { case notInstalled, invalidModel }

enum ModelStore {
    static func compiledModelURL() throws -> URL {
        guard let bundled = ResourceLocator.url("AhMaEar.mlmodelbin", subdirectory: "Models") else { throw EarModelError.notInstalled }
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("JiakBa/Models", isDirectory: true)
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        let compiled = support.appendingPathComponent("AhMaEar.mlmodelc", isDirectory: true)
        if FileManager.default.fileExists(atPath: compiled.path) { return compiled }
        let source = FileManager.default.temporaryDirectory.appendingPathComponent("AhMaEar.mlmodel")
        try? FileManager.default.removeItem(at: source)
        try FileManager.default.copyItem(at: bundled, to: source)
        let compiledURL = try MLModel.compileModel(at: source)
        if FileManager.default.fileExists(atPath: compiled.path) { try FileManager.default.removeItem(at: compiled) }
        try FileManager.default.moveItem(at: compiledURL, to: compiled)
        return compiled
    }
}
