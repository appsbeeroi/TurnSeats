import SwiftUI

@Observable
final class PairRemarkViewModel {
    private let store = TableStore.shared
    private let original: PairRemark?

    var first: String?
    var second: String?
    var kind: RuleKind
    var reason: String
    var alert: AlertContent?

    init(remark: PairRemark?) {
        original = remark
        first = remark?.first
        second = remark?.second
        kind = remark?.kind ?? .beside
        reason = remark?.reason ?? ""
    }

    var title: String {
        original == nil ? "New pair remark" : "Pair remark"
    }

    var guests: [Guest] {
        store.houseGuests + store.tableGuests
    }

    var kinds: [RuleKind] {
        [.beside, .apart]
    }

    var canDelete: Bool {
        original != nil
    }

    var preview: String {
        guard let first else { return "Choose the first guest" }
        guard let second else { return "\(store.guestName(first)) and who?" }
        return store.phrase(for: SeatRule(kind: kind, first: first, second: second))
    }

    func pickFirst(_ id: String) {
        SoundBoard.shared.play(.tap)
        first = first == id ? nil : id
        if second == id { second = nil }
    }

    func pickSecond(_ id: String) {
        SoundBoard.shared.play(.tap)
        second = second == id ? nil : id
    }

    func setKind(_ kind: RuleKind) {
        SoundBoard.shared.play(.toggle)
        self.kind = kind
    }

    func save(onDone: () -> Void) {
        let clean = reason.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let first, let second, first != second, !clean.isEmpty else {
            Haptics.warning()
            alert = AlertContent(
                title: "The remark is unfinished",
                message: "Choose two different guests and write a short reason. The reason is shown when the remark is offered as a rule.",
                mood: .warning,
                actions: [.primary("Finish it")]
            )
            return
        }
        var remark = original ?? PairRemark(first: first, second: second, kind: kind, reason: clean)
        remark.first = first
        remark.second = second
        remark.kind = kind
        remark.reason = clean
        store.saveRemark(remark)
        SoundBoard.shared.play(.save)
        Haptics.success()
        onDone()
    }

    func askDelete(onDone: @escaping () -> Void) {
        guard let original else { return }
        alert = AlertContent(
            title: "Forget this remark?",
            message: "It will no longer be suggested when you write House Book sittings.",
            mood: .warning,
            actions: [
                .destructive("Forget it") { [weak self] in
                    self?.store.deleteRemark(original.id)
                    SoundBoard.shared.play(.delete)
                    onDone()
                },
                .quiet("Keep it"),
            ]
        )
    }
}
