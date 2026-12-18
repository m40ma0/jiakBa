import Foundation

enum Pages {
    static let all: [JournalPage] = [
        .init(id: "pg_greeting", title: LText("Ah Ma's Greeting"), wordIDs: ["w_jiak", "w_ba"], preRevealed: ["w_buay"], decoys: []),
        .init(id: "pg_body", title: LText("Body"), wordIDs: ["w_tia", "w_kha"], preRevealed: [], decoys: []),
        .init(id: "pg_kopi", title: LText("Ah Ma's Kopi"), wordIDs: ["w_lim", "w_o", "w_peng"], preRevealed: [], decoys: [.hot]),
        .init(id: "pg_stall", title: LText("Ah Ma's Stall"), wordIDs: ["w_tiam", "w_ti_to", "w_lang"], preRevealed: [], decoys: [.home]),
        .init(id: "pg_people", title: LText("You and Me"), wordIDs: ["w_wa", "w_lu", "w_lai"], preRevealed: [], decoys: [.here]),
        .init(id: "pg_kind", title: LText("Kind Words"), wordIDs: ["w_kamsiah", "w_kuai", "w_ho"], preRevealed: [], decoys: [.tasty]),
        .init(id: "pg_needs", title: LText("Needs"), wordIDs: ["w_zui", "w_khun", "w_pangjio", "w_ioh"], preRevealed: [], decoys: [.cold]),
        .init(id: "pg_feel", title: LText("Feelings"), wordIDs: ["w_kuann", "w_jua", "w_kiann"], preRevealed: [], decoys: [.happy]),
        .init(id: "pg_home", title: LText("Going Home"), wordIDs: ["w_ai", "w_tng", "w_chu"], preRevealed: [], decoys: [.shop]),
        .init(id: "pg_body2", title: LText("Head and Tummy"), wordIDs: ["w_thaukak", "w_paktor"], preRevealed: [], decoys: [.leg]),
        .init(id: "pg_time", title: LText("Rain and Time"), wordIDs: ["w_lohhoh", "w_liao"], preRevealed: [], decoys: [])
    ]
}
