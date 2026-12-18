import Foundation

enum WorldClock {
    static var currentHour: Double {
        let components = Calendar.current.dateComponents([.hour, .minute], from: Date())
        return Double(components.hour ?? 12) + Double(components.minute ?? 0) / 60
    }
}
