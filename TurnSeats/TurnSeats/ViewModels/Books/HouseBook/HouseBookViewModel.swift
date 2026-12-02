import SwiftUI

struct SittingDraft: Identifiable {
    let id = UUID()
    let sitting: Sitting?
}

@Observable
final class HouseBookViewModel {
    private let store = TableStore.shared

    var showsFolded = false
    var draft: SittingDraft?
    var brief: Sitting?
    var alert: AlertContent?

    var sittings: [Sitting] {
        showsFolded ? store.foldedSittings : store.shelfSittings
    }

    var shelfCount: Int {
        store.shelfSittings.count
    }

    var foldedCount: Int {
        store.foldedSittings.count
    }

    var emptyTitle: String {
        showsFolded ? "Nothing folded away" : "The House Book is blank"
    }

    var emptyMessage: String {
        showsFolded
            ? "Fold a sitting to keep it off the shelf without losing it."
            : "Write your first sitting: pick the chairs, the guests at the door and the rules they must keep."
    }

    func guests(in sitting: Sitting) -> [Guest] {
        sitting.arrival.compactMap { store.guest($0) }
    }

    func stars(_ sitting: Sitting) -> Int {
        store.record(sitting.id).stars
    }

    func setFolded(_ showsFolded: Bool) {
        SoundBoard.shared.play(.toggle)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            self.showsFolded = showsFolded
        }
    }

    func create() {
        SoundBoard.shared.play(.page)
        draft = SittingDraft(sitting: nil)
    }

    func edit(_ sitting: Sitting) {
        SoundBoard.shared.play(.page)
        draft = SittingDraft(sitting: sitting)
    }

    func play(_ sitting: Sitting) {
        SoundBoard.shared.play(.tap)
        brief = sitting
    }

    func toggleFold(_ sitting: Sitting) {
        let folded = store.house.foldedSittingIDs.contains(sitting.id)
        SoundBoard.shared.play(.page)
        Haptics.select()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
            store.setFolded(!folded, sittingID: sitting.id)
        }
    }

    func isFolded(_ sitting: Sitting) -> Bool {
        store.house.foldedSittingIDs.contains(sitting.id)
    }

    func askDelete(_ sitting: Sitting) {
        SoundBoard.shared.play(.tap)
        alert = AlertContent(
            title: "Tear out \(sitting.title)?",
            message: "The sitting, its stars and its rule notes leave the House Book. Nights already kept in the Ledger stay there.",
            mood: .warning,
            actions: [
                .destructive("Tear it out") { [weak self] in
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                        self?.store.deleteSitting(sitting.id)
                    }
                    SoundBoard.shared.play(.delete)
                    Haptics.thud()
                },
                .quiet("Keep it"),
            ]
        )
    }

    func goToRound() {
        TabRouter.shared.open(.round)
    }
}
