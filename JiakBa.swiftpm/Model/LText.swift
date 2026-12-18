import Foundation

enum Lang: String, Codable, CaseIterable, Hashable, Sendable {
    case en, id, fil, my

    var displayName: String {
        switch self {
        case .en: "English"
        case .id: "Bahasa Indonesia"
        case .fil: "Filipino"
        case .my: "မြန်မာ"
        }
    }
}

struct LText: Codable, Hashable, Sendable {
    var en: String
    var id: String?
    var fil: String?
    var my: String?
    var verified: Set<Lang>

    init(_ en: String, id: String? = nil, fil: String? = nil, my: String? = nil, verified: Set<Lang> = [.en]) {
        self.en = en
        self.id = id
        self.fil = fil
        self.my = my
        self.verified = verified
    }

    func text(_ language: Lang) -> String {
        switch language {
        case .en: en
        case .id: id ?? en
        case .fil: fil ?? en
        case .my: my ?? en
        }
    }

    func hasTranslation(for language: Lang) -> Bool {
        switch language {
        case .en: true
        case .id: id != nil
        case .fil: fil != nil
        case .my: my != nil
        }
    }
}
