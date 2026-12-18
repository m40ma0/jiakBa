#!/usr/bin/env swift
import CreateML
import Foundation

struct EarMetricsReport: Encodable {
    let evaluatedAt: String
    let accuracyPercent: Double
    let classificationError: Double
    let perClassPrecisionRecall: String
    let confusionMatrix: String
    let trainingCounts: [String: Int]
    let testCounts: [String: Int]
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let trainingURL = root.appendingPathComponent("data/ear/train_aug", isDirectory: true)
let testingURL = root.appendingPathComponent("data/ear/test_clips", isDirectory: true)
let reportURL = root.appendingPathComponent("tools/ear_metrics.json")
let destination = root.appendingPathComponent("JiakBa.swiftpm/Resources/Models/AhMaEar.mlmodelbin")
let fm = FileManager.default

func counts(_ source: MLSoundClassifier.DataSource) throws -> [String: Int] {
    try source.labeledSounds().mapValues(\.count)
}

let training = MLSoundClassifier.DataSource.labeledDirectories(at: trainingURL)
let testing = MLSoundClassifier.DataSource.labeledDirectories(at: testingURL)
let trainingCounts = try counts(training)
let testCounts = try counts(testing)
guard !trainingCounts.isEmpty, !testCounts.isEmpty else {
    fputs("Training or held-out test audio is missing. No model or metrics were created.\n", stderr)
    exit(2)
}
for (label, count) in trainingCounts where count < 10 {
    fputs("\(label): only \(count) training clips; Apple recommends at least 10 per class.\n", stderr)
}
let missingTestClasses = Set(trainingCounts.keys).subtracting(testCounts.keys)
guard missingTestClasses.isEmpty else {
    fputs("Held-out test set is missing classes: \(missingTestClasses.sorted().joined(separator: ", ")).\n", stderr)
    exit(2)
}

let classifier = try MLSoundClassifier(trainingData: training)
let metrics = classifier.evaluation(on: testing)
guard metrics.isValid else {
    fputs("Create ML could not evaluate the held-out speakers: \(String(describing: metrics.error))\n", stderr)
    exit(3)
}
let accuracy = (1 - metrics.classificationError) * 100
let precisionRecall = String(describing: metrics.precisionRecall)
let confusion = String(describing: metrics.confusion)
print("Held-out speaker accuracy: \(String(format: "%.1f", accuracy))%")
print("Per-class precision and recall:\n\(precisionRecall)")
print("Confusion matrix:\n\(confusion)")
print("Review every class below 70% recall in the table and add more varied recordings for that class.")

let report = EarMetricsReport(
    evaluatedAt: ISO8601DateFormatter().string(from: Date()),
    accuracyPercent: accuracy,
    classificationError: metrics.classificationError,
    perClassPrecisionRecall: precisionRecall,
    confusionMatrix: confusion,
    trainingCounts: trainingCounts,
    testCounts: testCounts
)
try JSONEncoder().encode(report).write(to: reportURL, options: .atomic)

let modelURL = destination.deletingLastPathComponent().appendingPathComponent("AhMaEar.mlmodel")
let metadata = MLModelMetadata(
    author: "Jiak Ba? project",
    shortDescription: "Family-trained Hokkien keyword classifier; see ear_metrics.json for held-out speaker results.",
    license: nil,
    version: "1",
    additional: ["offline": "true", "accuracyPercent": String(format: "%.1f", accuracy)]
)
try classifier.write(to: modelURL, metadata: metadata)
try fm.createDirectory(at: destination.deletingLastPathComponent(), withIntermediateDirectories: true)
if fm.fileExists(atPath: destination.path) { try fm.removeItem(at: destination) }
try fm.moveItem(at: modelURL, to: destination)
print("Model written to \(destination.path)")
