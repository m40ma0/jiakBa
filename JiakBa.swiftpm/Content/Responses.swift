import Foundation

enum Responses {
    private static func response(_ id: String, _ words: [String], _ roman: String, _ meaning: String, _ concepts: [ConceptID]) -> Response {
        let tokens = words.map { Token.word($0) }
        return Response(id: id, tokens: tokens, meaning: LText(meaning), audioID: "fam_\(id)", concepts: concepts, verified: false)
    }

    static let all: [Response] = [
        response("r01", ["w_wa", "w_buay", "w_jiak"], "Wa buay jiak.", "I haven't eaten yet.", [.me, .notYet, .eat]),
        response("r02", ["w_kha", "w_tia"], "Kha tia?", "Does your leg hurt?", [.leg, .pain]),
        response("r03", ["w_wa", "w_ti_chia"], "Wa ti chia.", "I'm here.", [.me, .here]),
        response("r04", ["w_lim", "w_zui"], "Lim zui.", "Drink some water.", [.drink, .water]),
        response("r05", ["w_jiak", "w_ioh"], "Jiak ioh.", "Time for your medicine.", [.medicine]),
        response("r06", ["w_ai", "w_pangjio"], "Ai pang jio bo?", "Do you need the toilet?", [.toilet]),
        response("r07", ["w_ai", "w_khun"], "Ai khun bo?", "Do you want to sleep?", [.sleep]),
        response("r08", ["w_kuann"], "Kuann bo?", "Are you cold?", [.cold]),
        response("r09", ["w_kiann"], "M-bian kiann.", "Don't be scared.", [.scared]),
        response("r10", ["w_tiam", "w_ho", "w_jiak"], "Ah Ma, lu e tiam ho jiak bo?", "Ah Ma, was the food at your stall good?", [.shop, .tasty]),
        response("r11", ["w_lai", "w_lim", "w_kopi"], "Lai, lim kopi.", "Come, drink your kopi.", [.come, .coffee]),
        response("r12", ["w_tiam"], "Lu e tiam bo liao.", "Your stall is gone now.", [.shop]),
        response("r13", ["w_ho", "w_jiak"], "Ho jiak!", "Delicious!", [.tasty]),
        response("r14", ["w_kamsiah"], "Kam siah.", "Thank you.", [.thanks]),
        response("r15", ["w_jiak", "w_ba", "w_buay"], "Jiak ba buay?", "Have you eaten?", [.eat]),
        response("r16", ["w_wa", "w_jiak", "w_ba", "w_liao"], "Wa jiak ba liao.", "I've eaten.", [.me, .eat, .already])
    ]

    static let byID = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })
}
