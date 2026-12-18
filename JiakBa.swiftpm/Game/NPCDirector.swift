import Foundation

enum NPCActivity: String { case sleeping, breakfast, taichi, chess, wokToss, chatting }

enum NPCDirector {
    static func activity(for hour: Double, npc: String) -> NPCActivity {
        if hour < 6 { return .sleeping }
        if hour < 8 { return npc == "aunties" ? .taichi : .breakfast }
        if (11...14).contains(hour) { return npc == "ahHuat" ? .wokToss : .chatting }
        if (14...18).contains(hour) { return npc == "uncleLim" ? .chess : .chatting }
        if hour >= 20 { return .sleeping }
        return .chatting
    }
}
