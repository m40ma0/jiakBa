@MainActor
enum Haptics {
    static func light() { Platform.lightHaptic() }
    static func medium() { Platform.mediumHaptic() }
    static func soft() { Platform.softHaptic() }
}
