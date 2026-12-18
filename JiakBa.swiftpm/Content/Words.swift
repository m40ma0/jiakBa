import Foundation

enum Words {
    private static func item(_ id: String, _ roman: String, _ gloss: String, _ concept: ConceptID, _ category: WordCategory,
                            poj: String? = nil, hanzi: String? = nil, ear: String? = nil, shared: String? = nil,
                            indonesian: String? = nil, filipino: String? = nil) -> Word {
        Word(id: id, roman: roman, poj: poj, hanzi: hanzi, gloss: LText(gloss, id: indonesian, fil: filipino), concept: concept,
             category: category, wordAudioID: "ahma_\(id)", earClass: ear, sharedMalay: shared, verified: false)
    }

    static let all: [Word] = [
        item("w_jiak", "jiak", "eat", .eat, .greeting, poj: "chia̍h", hanzi: "食", ear: "jiak", shared: "makan", indonesian: "makan", filipino: "kain"),
        item("w_ba", "ba", "full (eaten enough)", .full, .greeting, poj: "pá", hanzi: "飽", indonesian: "kenyang", filipino: "busog"),
        item("w_buay", "buay", "…yet? / not yet", .notYet, .greeting, poj: "bē", hanzi: "未", indonesian: "belum", filipino: "hindi pa"),
        item("w_lai", "lai", "come", .come, .people, poj: "lâi", hanzi: "來", indonesian: "sini / datang", filipino: "halika"),
        item("w_wa", "wa", "I, me", .me, .people, poj: "góa", hanzi: "我", indonesian: "saya", filipino: "ako"),
        item("w_lu", "lu", "you", .you, .people, poj: "lí", hanzi: "汝", indonesian: "kamu", filipino: "ikaw"),
        item("w_ti_chia", "ti chia", "here", .here, .people, poj: "tī chia", hanzi: "佇遮", indonesian: "di sini", filipino: "nandito"),
        item("w_kamsiah", "kam siah", "thank you", .thanks, .feelings, poj: "kám-siā", hanzi: "感謝", indonesian: "terima kasih", filipino: "salamat"),
        item("w_kuai", "kuai", "good, sweet", .goodKind, .feelings, poj: "koai", hanzi: "乖", indonesian: "baik", filipino: "mabait"),
        item("w_ho", "ho", "good / very", .good, .feelings, poj: "hó", hanzi: "好", indonesian: "baik / sangat", filipino: "mabuti / napaka"),
        item("w_tia", "tia", "pain, hurts", .pain, .body, poj: "thiàⁿ", hanzi: "疼", ear: "tia", indonesian: "sakit", filipino: "masakit"),
        item("w_kha", "kha", "leg, foot", .leg, .body, hanzi: "跤", ear: "kha", indonesian: "kaki", filipino: "binti"),
        item("w_thaukak", "thau kak", "head", .head, .body, poj: "thâu-khak", hanzi: "頭殼", indonesian: "kepala", filipino: "ulo"),
        item("w_paktor", "pak tor", "stomach", .stomach, .body, poj: "pak-tó͘", hanzi: "腹肚", indonesian: "perut", filipino: "tiyan"),
        item("w_lim", "lim", "drink", .drink, .food, poj: "lim", hanzi: "啉", indonesian: "minum", filipino: "uminom"),
        item("w_zui", "zui", "water", .water, .needs, poj: "chúi", hanzi: "水", ear: "lim_zui", indonesian: "air", filipino: "tubig"),
        item("w_khun", "khun", "sleep", .sleep, .needs, poj: "khùn", hanzi: "睏", ear: "khun", indonesian: "tidur", filipino: "matulog"),
        item("w_pangjio", "pang jio", "toilet", .toilet, .needs, poj: "pàng-jiō", hanzi: "放尿", ear: "pang_jio", indonesian: "buang air kecil", filipino: "umihi"),
        item("w_ioh", "ioh", "medicine", .medicine, .needs, poj: "io̍h", hanzi: "藥", indonesian: "obat", filipino: "gamot"),
        item("w_kuann", "kuann", "cold", .cold, .feelings, poj: "kôaⁿ", hanzi: "寒", indonesian: "dingin", filipino: "malamig"),
        item("w_jua", "jua", "hot", .hot, .feelings, poj: "joa̍h", hanzi: "熱", indonesian: "panas", filipino: "mainit"),
        item("w_kiann", "kiann", "scared", .scared, .feelings, poj: "kiaⁿ", hanzi: "驚", indonesian: "takut", filipino: "takot"),
        item("w_ai", "ai", "want", .want, .home, poj: "ài", hanzi: "愛", indonesian: "mau", filipino: "gusto"),
        item("w_tng", "tng", "go back", .goHome, .home, poj: "tńg", hanzi: "轉", indonesian: "pulang", filipino: "umuwi"),
        item("w_chu", "chu", "home, house", .home, .home, poj: "chhù", hanzi: "厝", indonesian: "rumah", filipino: "bahay"),
        item("w_tiam", "tiam", "shop, stall", .shop, .home, poj: "tiàm", hanzi: "店", indonesian: "warung", filipino: "tindahan"),
        item("w_ti_to", "ti to", "where?", .whereQ, .home, poj: "tī tó", hanzi: "佇佗", indonesian: "di mana?", filipino: "nasaan?"),
        item("w_lang", "lang", "people, person", .people, .people, poj: "lâng", hanzi: "人", indonesian: "orang", filipino: "tao"),
        item("w_o", "o", "black (no milk)", .black, .kopi, poj: "o͘", hanzi: "烏", indonesian: "hitam", filipino: "itim"),
        item("w_peng", "peng", "iced", .iced, .kopi, hanzi: "冰", indonesian: "es", filipino: "may yelo"),
        item("w_lohhoh", "loh hoh", "raining", .rain, .weather, poj: "lo̍h-hō͘", hanzi: "落雨", indonesian: "hujan", filipino: "umuulan"),
        item("w_liao", "liao", "already, done", .already, .grammar, poj: "liáu", hanzi: "了", indonesian: "sudah", filipino: "na"),
        item("w_kopi", "kopi", "coffee", .coffee, .kopi, hanzi: "咖啡", shared: "kopi", indonesian: "kopi", filipino: "kape"),
        item("w_kosong", "kosong", "no sugar (zero)", .noSugar, .kopi, shared: "kosong", indonesian: "kosong", filipino: "walang asukal"),
        item("w_makan", "makan", "eat", .eat, .food, shared: "makan", indonesian: "makan", filipino: "kain"),
        item("w_sudah", "sudah", "already", .already, .grammar, shared: "sudah", indonesian: "sudah", filipino: "na")
    ]

    static let byID = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })
}
