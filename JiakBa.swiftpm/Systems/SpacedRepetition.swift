import Foundation

enum SpacedRepetition {
    static let intervals = [0, 1, 3, 7, 14]

    static func markCorrect(_ progress: inout WordProgress, today: Date = Date()) {
        progress.box = min(progress.box + 1, intervals.count - 1)
        progress.level = progress.box >= 4 ? .mastered : .practiced
        progress.used += 1
        progress.nextDue = Calendar.current.date(byAdding: .day, value: intervals[progress.box], to: today)
    }

    static func dueIDs(in words: [String: WordProgress], today: Date = Date()) -> [String] {
        words.compactMap { id, progress in
            guard let due = progress.nextDue, due <= today else { return nil }
            return id
        }.sorted()
    }
}
