import Foundation

struct NeighbourStory: Identifiable, Sendable {
    let id: String
    let neighbourID: String
    let title: LText
    let text: LText
}

enum NeighbourStories {
    static let all: [NeighbourStory] = [
        .init(id: "uncleLim_1", neighbourID: "uncleLim", title: LText("A game after the rain"), text: LText("When the rain eases, Uncle Lim sets the chessboard back on the void-deck table.")),
        .init(id: "uncleLim_2", neighbourID: "uncleLim", title: LText("One more move"), text: LText("A neighbour stops to watch. Uncle Lim offers the empty chair and the game begins again.")),
        .init(id: "uncleLim_3", neighbourID: "uncleLim", title: LText("Good game"), text: LText("The players pack the pieces away slowly, still talking about the last move.")),
        .init(id: "aunties_1", neighbourID: "aunties", title: LText("First light"), text: LText("At dawn, the aunties meet along the covered walkway and move through their warm-up together.")),
        .init(id: "aunties_2", neighbourID: "aunties", title: LText("Count together"), text: LText("One auntie counts the steps. The others follow at a pace that feels comfortable.")),
        .init(id: "aunties_3", neighbourID: "aunties", title: LText("A clear path"), text: LText("After their morning exercise, they leave room for neighbours heading to work.")),
        .init(id: "ahHuat_1", neighbourID: "ahHuat", title: LText("The usual order"), text: LText("Ah Huat listens carefully, repeats the kopi order, and checks that he heard it right.")),
        .init(id: "ahHuat_2", neighbourID: "ahHuat", title: LText("A cup for the table"), text: LText("He sets the drinks down where everyone can reach them, then heads back to the counter.")),
        .init(id: "ahHuat_3", neighbourID: "ahHuat", title: LText("Tray return"), text: LText("When the meal is over, the tray return keeps the shared tables ready for the next family."))
    ]

    static func forNeighbour(_ id: String) -> [NeighbourStory] { all.filter { $0.neighbourID == id } }
}
