import SwiftUI

@Observable
final class SittingBriefViewModel {
    private let store = TableStore.shared
    let sittingID: String
    var alert: AlertContent?

    init(sittingID: String) {
        self.sittingID = sittingID
    }

    var sitting: Sitting? {
        store.sitting(sittingID)
    }

    var title: String {
        sitting?.title ?? "Sitting"
    }

    var eyebrow: String {
        sitting.map { store.position(of: $0) } ?? ""
    }

    var arrival: [Guest] {
        sitting?.arrival.compactMap { store.guest($0) } ?? []
    }

    var rules: [String] {
        sitting?.rules.map { store.phrase(for: $0) } ?? []
    }

    var record: LevelRecord {
        store.record(sittingID)
    }

    var layout: TableLayout {
        TableLayout(seatCount: sitting?.seatCount ?? 6)
    }

    var previewSeats: [TableSeatItem] {
        (0..<layout.seatCount).map { TableSeatItem(id: $0) }
    }

    var recordLine: String {
        guard record.wins > 0 else { return "Not won yet. The first win with no lifts earns three stars." }
        let tries = record.bestAttempts == 1 ? "1 attempt" : "\(record.bestAttempts) attempts"
        return "Best: \(record.bestMoves) moves, \(tries). Won \(record.wins) times."
    }

    var seatTitle: String {
        if let course = store.openCourse, course.sittingID == sittingID {
            return "Return to the table"
        }
        return "Seat them"
    }

    func requestSeat(onSeated: @escaping () -> Void) {
        guard let sitting else { return }
        if let course = store.openCourse, course.sittingID == sittingID {
            SoundBoard.shared.play(.tap)
            onSeated()
            return
        }
        if let course = store.openCourse, let open = store.sitting(course.sittingID) {
            SoundBoard.shared.play(.tap)
            alert = AlertContent(
                title: "Leave \(open.title)?",
                message: "\(course.seatedCount) guests are seated there and attempt \(course.attempt) is under way. Stars already earned stay safe.",
                mood: .warning,
                actions: [
                    .destructive("Move to \(sitting.title)") { [weak self] in
                        self?.start(sitting, onSeated: onSeated)
                    },
                    .quiet("Stay with the open course"),
                ]
            )
            return
        }
        start(sitting, onSeated: onSeated)
    }

    private func start(_ sitting: Sitting, onSeated: () -> Void) {
        store.startCourse(sitting)
        SoundBoard.shared.play(.seat)
        Haptics.thud()
        onSeated()
    }
}
