import Foundation

enum Utterances {
    static let all: [Utterance] = [
        .init(id: "u_p01", speaker: .uncleLim, tokens: [.word("w_lohhoh"), .word("w_liao")], translation: LText("It's started raining!"), audioID: "uncleLim_u_p01", gesture: .wave, verified: false),
        .init(id: "u_p02", speaker: .ahma, tokens: [.word("w_jiak"), .word("w_ba"), .word("w_buay")], translation: LText("Have you eaten?"), audioID: "ahma_u_p02", gesture: .patBelly, verified: false),
        .init(id: "u_p03", speaker: .ahma, tokens: [.word("w_lai"), .word("w_jiak"), .word("w_makan"), .word("w_makan")], translation: LText("Come! Eat! Eat, eat!"), audioID: "ahma_u_p03", gesture: .beckon, verified: false),
        .init(id: "u_p04", speaker: .ahma, tokens: [.particle("ai-yo"), .word("w_tia"), .word("w_kha"), .word("w_tia")], translation: LText("Ouch… it hurts… my leg hurts…"), audioID: "ahma_u_p04", gesture: .rubKnee, verified: false),
        .init(id: "u_p05", speaker: .ahma, tokens: [.word("w_kamsiah"), .word("w_lu"), .word("w_ho"), .word("w_kuai")], translation: LText("Thank you… you're such a good girl."), audioID: "ahma_u_p05", gesture: .holdHand, verified: false),
        .init(id: "u_p06", speaker: .ahma, tokens: [.word("w_wa"), .particle("e"), .word("w_tiam"), .text("kway teow")], translation: LText("My stall… kway teow…"), audioID: "ahma_u_p06", gesture: .pointPhoto, verified: false),
        .init(id: "u_c01", speaker: .ahma, tokens: [.word("w_wa"), .word("w_ai"), .word("w_lim"), .word("w_kopi")], translation: LText("I want to drink coffee."), audioID: "ahma_u_c01", gesture: .mimeDrink, verified: false),
        .init(id: "u_c02", speaker: .ahma, tokens: [.word("w_kopi"), .word("w_o"), .word("w_kosong"), .word("w_peng")], translation: LText("Iced black coffee, no sugar."), audioID: "ahma_u_c02", gesture: nil, verified: false),
        .init(id: "u_c03", speaker: .ahHuat, tokens: [.word("w_kopi"), .word("w_o"), .word("w_kosong"), .word("w_peng"), .text("— ho!")], translation: LText("Iced black, no sugar, OK!"), audioID: "ahHuat_u_c03", gesture: .nod, verified: false),
        .init(id: "u_c04", speaker: .ahma, tokens: [.text("Rajan!"), .word("w_sudah"), .word("w_makan")], translation: LText("Rajan! Have you eaten?"), audioID: "ahma_u_c04", gesture: .wave, verified: false),
        .init(id: "u_c05", speaker: .rajan, tokens: [.word("w_sudah"), .text(", Ah Ma!"), .word("w_ho"), .word("w_jiak")], translation: LText("Yes, Ah Ma! Delicious!"), audioID: "rajan_u_c05", gesture: .laugh, verified: false),
        .init(id: "u_c06", speaker: .ahma, tokens: [.word("w_wa"), .particle("e"), .word("w_tiam"), .word("w_ti_to")], translation: LText("Where is my stall?"), audioID: "ahma_u_c06", gesture: .worriedLook, verified: false),
        .init(id: "u_c07", speaker: .ahma, tokens: [.word("w_ho"), .word("w_jiak"), .word("w_lang"), .word("w_lai"), .word("w_jiak")], translation: LText("So delicious! People came to eat!"), audioID: "ahma_u_c07", gesture: .laugh, verified: false),
        .init(id: "u_c08", speaker: .ahma, tokens: [.word("w_wa"), .word("w_ai"), .word("w_tng"), .word("w_chu")], translation: LText("I want to go home."), audioID: "ahma_u_c08", gesture: .worriedLook, verified: false),
        .init(id: "u_c09", speaker: .ahma, tokens: [.word("w_ho"), .word("w_jiak")], translation: LText("Delicious!"), audioID: "ahma_u_c09", gesture: .nod, verified: false),
        .init(id: "u_d01", speaker: .ahma, tokens: [.word("w_lu"), .word("w_tng"), .word("w_lai"), .word("w_liao")], translation: LText("You're back!"), audioID: "ahma_u_d01", gesture: .wave, verified: false),
        .init(id: "u_d02", speaker: .ahma, tokens: [.word("w_lu"), .word("w_ai"), .word("w_lim"), .word("w_zui"), .particle("bo")], translation: LText("Do you want to drink water?"), audioID: "ahma_u_d02", gesture: .mimeDrink, verified: false),
        .init(id: "u_d03", speaker: .ahma, tokens: [.word("w_wa"), .word("w_kuann")], translation: LText("I'm cold."), audioID: "ahma_u_d03", gesture: nil, verified: false),
        .init(id: "u_d04", speaker: .ahma, tokens: [.word("w_ho"), .word("w_jua")], translation: LText("So hot!"), audioID: "ahma_u_d04", gesture: nil, verified: false),
        .init(id: "u_d05", speaker: .ahma, tokens: [.word("w_wa"), .word("w_ai"), .word("w_khun")], translation: LText("I want to sleep."), audioID: "ahma_u_d05", gesture: nil, verified: false),
        .init(id: "u_d06", speaker: .ahma, tokens: [.word("w_wa"), .word("w_ai"), .word("w_pangjio")], translation: LText("I need the toilet."), audioID: "ahma_u_d06", gesture: nil, verified: false),
        .init(id: "u_d07", speaker: .ahma, tokens: [.word("w_jiak"), .word("w_ioh"), .word("w_buay")], translation: LText("Have you taken your medicine yet?"), audioID: "ahma_u_d07", gesture: nil, verified: false),
        .init(id: "u_d08", speaker: .ahma, tokens: [.word("w_wa"), .word("w_kiann")], translation: LText("I'm scared…"), audioID: "ahma_u_d08", gesture: nil, verified: false),
        .init(id: "u_d09", speaker: .ahma, tokens: [.word("w_thaukak"), .word("w_tia")], translation: LText("My head hurts."), audioID: "ahma_u_d09", gesture: nil, verified: false),
        .init(id: "u_d10", speaker: .ahma, tokens: [.word("w_paktor"), .word("w_tia")], translation: LText("My stomach hurts."), audioID: "ahma_u_d10", gesture: nil, verified: false),
        .init(id: "u_d11", speaker: .ahma, tokens: [.word("w_lohhoh"), .word("w_lai")], translation: LText("It's raining, come inside!"), audioID: "ahma_u_d11", gesture: .beckon, verified: false)
    ]

    static let byID = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })
}
