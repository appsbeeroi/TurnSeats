import SwiftUI

@Observable
final class HouseSittingEditorViewModel {
    private let store = TableStore.shared
    private let original: Sitting?

    var title: String
    var seatCount: Int
    var arrival: [String]
    var rules: [SeatRule]
    var composerKind: RuleKind = .beside
    var composerFirst: String?
    var composerSecond: String?
    var alert: AlertContent?
    var isSaved = false

    let seatOptions = [6, 8, 10]

    init(sitting: Sitting?) {
        original = sitting
        title = sitting?.title ?? ""
        seatCount = sitting?.seatCount ?? 6
        arrival = sitting?.arrival ?? []
        rules = sitting?.rules ?? []
    }

    var isEditing: Bool {
        original != nil
    }

    var headerTitle: String {
        isEditing ? "Edit sitting" : "New sitting"
    }

    var allGuests: [Guest] {
        store.houseGuests + store.tableGuests
    }

    var selectedGuests: [Guest] {
        arrival.compactMap { store.guest($0) }
    }

    func isSelected(_ guest: Guest) -> Bool {
        arrival.contains(guest.id)
    }

    var pickedLine: String {
        "\(arrival.count) of \(seatCount) guests picked"
    }

    func setSeatCount(_ count: Int) {
        SoundBoard.shared.play(.toggle)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            seatCount = count
            if arrival.count > count {
                let removed = Set(arrival.suffix(arrival.count - count))
                arrival = Array(arrival.prefix(count))
                rules.removeAll { !Set($0.guestIDs).isDisjoint(with: removed) }
            }
        }
    }

    func toggle(_ guest: Guest) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            if let index = arrival.firstIndex(of: guest.id) {
                arrival.remove(at: index)
                rules.removeAll { $0.guestIDs.contains(guest.id) }
                if composerFirst == guest.id { composerFirst = nil }
                if composerSecond == guest.id { composerSecond = nil }
                SoundBoard.shared.play(.tap)
                return
            }
            guard arrival.count < seatCount else {
                Haptics.warning()
                alert = AlertContent(
                    title: "Every chair is spoken for",
                    message: "This table has \(seatCount) chairs. Take a guest off the list or choose a larger table first.",
                    mood: .warning,
                    actions: [.primary("Understood")]
                )
                return
            }
            if guest.speaksFirst {
                let speakers = arrival.prefix { store.guest($0)?.speaksFirst == true }.count
                arrival.insert(guest.id, at: speakers)
            } else {
                arrival.append(guest.id)
            }
            SoundBoard.shared.play(.seat)
            Haptics.tap()
        }
    }

    func move(_ guestID: String, by offset: Int) {
        guard let index = arrival.firstIndex(of: guestID) else { return }
        let target = index + offset
        guard arrival.indices.contains(target) else { return }
        SoundBoard.shared.play(.tap)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            arrival.swapAt(index, target)
        }
    }

    func setKind(_ kind: RuleKind) {
        SoundBoard.shared.play(.toggle)
        composerKind = kind
        if !kind.needsPartner { composerSecond = nil }
    }

    func pickFirst(_ id: String) {
        SoundBoard.shared.play(.tap)
        composerFirst = composerFirst == id ? nil : id
        if composerSecond == id { composerSecond = nil }
    }

    func pickSecond(_ id: String) {
        SoundBoard.shared.play(.tap)
        composerSecond = composerSecond == id ? nil : id
    }

    var canAddRule: Bool {
        guard let first = composerFirst else { return false }
        if composerKind.needsPartner {
            guard let second = composerSecond, second != first else { return false }
        }
        return true
    }

    var composerPreview: String {
        guard let first = composerFirst else { return "Pick a guest for the rule" }
        let rule = SeatRule(kind: composerKind, first: first, second: composerSecond)
        if composerKind.needsPartner && composerSecond == nil {
            return "\(store.guestName(first)) and who?"
        }
        return store.phrase(for: rule)
    }

    func addRule() {
        guard canAddRule, let first = composerFirst else { return }
        let rule = SeatRule(kind: composerKind, first: first, second: composerKind.needsPartner ? composerSecond : nil)
        append(rule)
        composerFirst = nil
        composerSecond = nil
    }

    private func append(_ rule: SeatRule) {
        if let problem = SeatingJudge.conflicts(in: rules + [rule], seatCount: seatCount) {
            Haptics.warning()
            alert = AlertContent(title: "That rule fights another", message: problem, mood: .warning, actions: [.primary("Rethink it")])
            return
        }
        SoundBoard.shared.play(.save)
        Haptics.tap()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            rules.append(rule)
        }
    }

    func removeRule(_ rule: SeatRule) {
        SoundBoard.shared.play(.delete)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            rules.removeAll { $0.id == rule.id }
        }
    }

    func phrase(_ rule: SeatRule) -> String {
        store.phrase(for: rule)
    }

    var suggestions: [PairRemark] {
        store.remarks(for: Set(arrival)).filter { remark in
            !rules.contains { rule in
                rule.kind != .edge && Set(rule.guestIDs) == Set([remark.first, remark.second])
            }
        }
    }

    func suggestionText(_ remark: PairRemark) -> String {
        let rule = SeatRule(kind: remark.kind, first: remark.first, second: remark.second)
        return store.phrase(for: rule)
    }

    func askSuggestion(_ remark: PairRemark) {
        SoundBoard.shared.play(.tap)
        alert = AlertContent(
            title: "Use this remark as a rule?",
            message: "\(suggestionText(remark)). Noted because: \(remark.reason)",
            actions: [
                .primary("Add the rule") { [weak self] in
                    self?.append(SeatRule(kind: remark.kind, first: remark.first, second: remark.second))
                },
                .quiet("Not this time"),
            ]
        )
    }

    var problem: String? {
        if title.trimmingCharacters(in: .whitespaces).isEmpty {
            return "Give the sitting a name so it can stand on the shelf."
        }
        if arrival.count != seatCount {
            return "Pick exactly \(seatCount) guests. \(arrival.count) are on the list now."
        }
        if rules.isEmpty {
            return "Add at least one rule, otherwise any seating wins."
        }
        if let conflict = SeatingJudge.conflicts(in: rules, seatCount: seatCount) {
            return conflict
        }
        if !SeatingJudge.hasSolution(guests: arrival, rules: rules, seatCount: seatCount) {
            return "No seating keeps all of these rules at once. Loosen one of them."
        }
        return nil
    }

    func save(onDone: () -> Void) {
        if let problem {
            Haptics.warning()
            SoundBoard.shared.play(.broken)
            alert = AlertContent(title: "Not ready for guests", message: problem, mood: .warning, actions: [.primary("Back to writing")])
            return
        }
        var sitting = original ?? Sitting.blank()
        sitting.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        sitting.seatCount = seatCount
        sitting.arrival = arrival
        sitting.rules = rules
        store.saveSitting(sitting)
        SoundBoard.shared.play(.save)
        Haptics.success()
        onDone()
    }
}
