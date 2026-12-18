import Foundation

enum Clues {
    static let all: [Clue] = [
        .init(id: "cl_bowl", label: LText("Steaming rice bowl"), concept: .eat),
        .init(id: "cl_belly", label: LText("Ah Ma pats her belly"), concept: .full),
        .init(id: "cl_cup", label: LText("Ah Ma mimes sipping"), concept: .drink),
        .init(id: "cl_pot", label: LText("Pot of black coffee"), concept: .black),
        .init(id: "cl_icebox", label: LText("Ice box at the stall"), concept: .iced),
        .init(id: "cl_photo", label: LText("Old photo of her stall"), concept: .shop),
        .init(id: "cl_look", label: LText("Ah Ma looks around, worried"), concept: .whereQ),
        .init(id: "cl_queue", label: LText("A queue at her stall"), concept: .people)
    ]
}
