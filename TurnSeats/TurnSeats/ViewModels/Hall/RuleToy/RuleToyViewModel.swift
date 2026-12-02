import SwiftUI

@Observable
final class RuleToyViewModel {
    enum Token: String, CaseIterable, Identifiable {
        case first = "A"
        case second = "B"

        var id: String { rawValue }

        var seal: SealTint {
            self == .first ? .candy : .frost
        }
    }

    let layout = TableLayout(seatCount: 6)

    var active: Token = .first
    var positions: [Token: Int] = [:]

    var seats: [TableSeatItem] {
        (0..<layout.seatCount).map { index in
            if let token = positions.first(where: { $0.value == index })?.key {
                return TableSeatItem(id: index, letter: token.rawValue, name: layout.label(for: index), seal: token.seal)
            }
            return TableSeatItem(id: index)
        }
    }

    var lines: [(String, Color)] {
        var result: [(String, Color)] = []
        if let a = positions[.first], let b = positions[.second] {
            if layout.isAdjacent(a, b) {
                result.append(("These two sit beside", .spruce))
            } else {
                result.append(("These two sit apart", .frost))
            }
        }
        for token in Token.allCases {
            if let seat = positions[token], layout.isEdge(seat) {
                result.append(("Chair \(token.rawValue) is an end of the table", .gold))
            }
        }
        if result.isEmpty {
            result.append(("Place both chips to read the table", .creamDim))
        }
        return result
    }

    func choose(_ token: Token) {
        SoundBoard.shared.play(.toggle)
        active = token
    }

    func tap(_ seat: Int) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.65)) {
            if positions[active] == seat {
                positions[active] = nil
                SoundBoard.shared.play(.lift)
                return
            }
            if let other = positions.first(where: { $0.value == seat })?.key {
                positions[other] = nil
            }
            positions[active] = seat
            SoundBoard.shared.play(.seat)
            Haptics.tap()
            active = active == .first ? .second : .first
        }
    }

    func reset() {
        SoundBoard.shared.play(.clear)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            positions = [:]
            active = .first
        }
    }
}
