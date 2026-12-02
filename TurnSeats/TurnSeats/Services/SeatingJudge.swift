import Foundation

enum SeatingJudge {
    static func status(of rule: SeatRule, seats: [String?], layout: TableLayout) -> RuleStatus {
        guard let first = seats.firstIndex(of: rule.first) else { return .pending }
        switch rule.kind {
        case .edge:
            return layout.isEdge(first) ? .kept : .broken
        case .beside, .apart:
            guard let partner = rule.second, let second = seats.firstIndex(of: partner) else { return .pending }
            let adjacent = layout.isAdjacent(first, second)
            if rule.kind == .beside {
                return adjacent ? .kept : .broken
            }
            return adjacent ? .broken : .kept
        }
    }

    static func stars(attempt: Int, lifts: Int) -> Int {
        if attempt == 1 && lifts == 0 { return 3 }
        if attempt <= 2 { return 2 }
        return 1
    }

    static func conflicts(in rules: [SeatRule], seatCount: Int) -> String? {
        var beside = Set<Set<String>>()
        var apart = Set<Set<String>>()
        var edges = Set<String>()
        var besideCount: [String: Int] = [:]
        for rule in rules {
            switch rule.kind {
            case .edge:
                edges.insert(rule.first)
            case .beside, .apart:
                guard let second = rule.second else { return "Every pair rule needs two different guests." }
                if second == rule.first { return "A guest cannot sit beside or apart from themselves." }
                let pair: Set<String> = [rule.first, second]
                if rule.kind == .beside {
                    beside.insert(pair)
                    besideCount[rule.first, default: 0] += 1
                    besideCount[second, default: 0] += 1
                } else {
                    apart.insert(pair)
                }
            }
        }
        if !beside.isDisjoint(with: apart) {
            return "The same two guests cannot be asked to sit beside and apart at once."
        }
        if edges.count > 2 {
            return "The table has only two ends, so no more than two guests can be sent there."
        }
        if besideCount.values.contains(where: { $0 > 2 }) {
            return "A guest has only two neighbours, so they can sit beside at most two people."
        }
        return nil
    }

    static func hasSolution(guests: [String], rules: [SeatRule], seatCount: Int) -> Bool {
        let layout = TableLayout(seatCount: seatCount)
        var seats = [String?](repeating: nil, count: seatCount)
        let involved = Set(rules.flatMap(\.guestIDs))
        let guests = guests.filter { involved.contains($0) }

        func consistent() -> Bool {
            rules.allSatisfy { status(of: $0, seats: seats, layout: layout) != .broken }
        }

        func place(_ index: Int) -> Bool {
            if index == guests.count { return true }
            for seat in 0..<seatCount where seats[seat] == nil {
                seats[seat] = guests[index]
                if consistent() && place(index + 1) { return true }
                seats[seat] = nil
            }
            return false
        }

        return place(0)
    }
}
