import SwiftUI

@Observable
final class HostCardViewModel {
    private let store = TableStore.shared

    var houseName: String
    var hostName: String
    var midnightLine: String
    var alert: AlertContent?

    init() {
        let house = TableStore.shared.house
        houseName = house.houseName
        hostName = house.hostName
        midnightLine = house.midnightLine
    }

    let lineIdeas = [
        "Everyone gets a chair before the clock strikes",
        "No cousin sits alone tonight",
        "The last tangerine goes to the Head",
        "Twelve chimes, zero empty chairs",
    ]

    var previewHouse: String {
        houseName.trimmingCharacters(in: .whitespaces).isEmpty ? "Your house" : houseName
    }

    var previewHost: String {
        hostName.trimmingCharacters(in: .whitespaces).isEmpty ? "The host" : hostName
    }

    var previewLine: String {
        midnightLine.trimmingCharacters(in: .whitespaces).isEmpty ? "A line for the top of every round" : midnightLine
    }

    func useIdea(_ idea: String) {
        SoundBoard.shared.play(.tap)
        withAnimation(.easeInOut(duration: 0.2)) {
            midnightLine = idea
        }
    }

    func save(onDone: () -> Void) {
        guard !houseName.trimmingCharacters(in: .whitespaces).isEmpty, !hostName.trimmingCharacters(in: .whitespaces).isEmpty else {
            Haptics.warning()
            alert = AlertContent(
                title: "Names stay on the door",
                message: "The house and the host both need a name. They are shown in the Hall and on the host's place card.",
                mood: .warning,
                actions: [.primary("Write them in")]
            )
            return
        }
        store.saveHostCard(houseName: houseName, hostName: hostName, midnightLine: midnightLine)
        SoundBoard.shared.play(.save)
        Haptics.success()
        onDone()
    }
}
