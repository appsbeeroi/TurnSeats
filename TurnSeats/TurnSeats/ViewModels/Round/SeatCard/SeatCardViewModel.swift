import SwiftUI

@Observable
final class SeatCardViewModel {
    private let store = TableStore.shared
    let seat: Int

    init(seat: Int) {
        self.seat = seat
    }

    private var course: CourseState? {
        store.course
    }

    private var sitting: Sitting? {
        course.flatMap { store.sitting($0.sittingID) }
    }

    private var layout: TableLayout {
        TableLayout(seatCount: sitting?.seatCount ?? 6)
    }

    var guest: Guest? {
        guard let course, course.seats.indices.contains(seat), let id = course.seats[seat] else { return nil }
        return store.guest(id)
    }

    var seatLabel: String {
        layout.label(for: seat)
    }

    var isEnd: Bool {
        layout.isEdge(seat)
    }

    var neighbors: [Guest] {
        guard let course else { return [] }
        return layout.neighbors(of: seat).compactMap { index in
            course.seats[index].flatMap { store.guest($0) }
        }
    }

    var emptyNeighbors: Int {
        guard let course else { return 0 }
        return layout.neighbors(of: seat).filter { course.seats[$0] == nil }.count
    }

    var ruleLines: [(String, RuleStatus)] {
        guard let guest, let sitting, let course else { return [] }
        return sitting.rules
            .filter { $0.guestIDs.contains(guest.id) }
            .map { (store.phrase(for: $0), SeatingJudge.status(of: $0, seats: course.seats, layout: layout)) }
    }

    var canLift: Bool {
        guard let course, let sitting else { return false }
        return store.lastSeatedIndex == seat && course.queueIndex < sitting.arrival.count
    }
}
