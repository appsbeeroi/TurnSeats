import Foundation

struct TableLayout: Hashable {
    let seatCount: Int

    var side: Int {
        max((seatCount - 2) / 2, 1)
    }

    var headIndex: Int { 0 }

    var footIndex: Int { side + 1 }

    func isEdge(_ seat: Int) -> Bool {
        seat == headIndex || seat == footIndex
    }

    func isAdjacent(_ a: Int, _ b: Int) -> Bool {
        let difference = (a - b + seatCount) % seatCount
        return difference == 1 || difference == seatCount - 1
    }

    func neighbors(of seat: Int) -> [Int] {
        [(seat - 1 + seatCount) % seatCount, (seat + 1) % seatCount]
    }

    func label(for seat: Int) -> String {
        if seat == headIndex { return "Head" }
        if seat == footIndex { return "Foot" }
        if seat < footIndex { return "Left \(seat)" }
        return "Right \(seatCount - seat)"
    }

    func gridPosition(for seat: Int) -> SeatPosition {
        if seat == headIndex { return .head }
        if seat == footIndex { return .foot }
        if seat < footIndex { return .left(row: seat - 1) }
        return .right(row: seatCount - seat - 1)
    }
}

enum SeatPosition: Hashable {
    case head
    case foot
    case left(row: Int)
    case right(row: Int)
}
