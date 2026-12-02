import SwiftUI

struct GuestDraft: Identifiable {
    let id = UUID()
    let guest: Guest?
}

struct RemarkDraft: Identifiable {
    let id = UUID()
    let remark: PairRemark?
}

@Observable
final class CardsViewModel {
    enum Group: String, CaseIterable, Identifiable {
        case table
        case house

        var id: String { rawValue }

        var title: String {
            switch self {
            case .table: "At the table"
            case .house: "House guests"
            }
        }
    }

    private let store = TableStore.shared
    private let router = TabRouter.shared

    var group: Group = .table
    var query = ""
    var guestDraft: GuestDraft?
    var remarkDraft: RemarkDraft?

    var subtitle: String {
        "\(store.tableGuests.count) at the table · \(store.houseGuests.count) of \(TableStore.houseGuestLimit) house guests"
    }

    var guests: [Guest] {
        let source = group == .table ? store.tableGuests : store.houseGuests
        let needle = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !needle.isEmpty else { return source }
        return source.filter { $0.name.lowercased().contains(needle) || $0.manner.lowercased().contains(needle) }
    }

    var remarks: [PairRemark] {
        store.cards.remarks
    }

    var emptyTitle: String {
        if !query.isEmpty { return "No card matches" }
        return group == .house ? "No house guests yet" : "The cards are missing"
    }

    var emptyMessage: String {
        if !query.isEmpty { return "Try another name or a word from their manner." }
        return group == .house
            ? "Add the people from your own table. They can join sittings you write in the House Book."
            : "The table guests could not be read."
    }

    func count(_ group: Group) -> Int {
        group == .table ? store.tableGuests.count : store.houseGuests.count
    }

    func setGroup(_ group: Group) {
        SoundBoard.shared.play(.toggle)
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
            self.group = group
        }
    }

    func open(_ guest: Guest) {
        SoundBoard.shared.play(.tap)
        guestDraft = GuestDraft(guest: guest)
    }

    func addGuest() {
        guard store.canAddHouseGuest else {
            Haptics.warning()
            router.present(
                AlertContent(
                    title: "The guest book is full",
                    message: "A house can keep \(TableStore.houseGuestLimit) house guests. Remove one card before writing another.",
                    mood: .warning,
                    actions: [.primary("All right")]
                )
            )
            return
        }
        SoundBoard.shared.play(.page)
        guestDraft = GuestDraft(guest: nil)
    }

    func toggleSpeaksFirst(_ guest: Guest) {
        var updated = guest
        updated.speaksFirst.toggle()
        SoundBoard.shared.play(.toggle)
        Haptics.select()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            store.saveGuest(updated)
        }
    }

    func addRemark() {
        SoundBoard.shared.play(.page)
        remarkDraft = RemarkDraft(remark: nil)
    }

    func openRemark(_ remark: PairRemark) {
        SoundBoard.shared.play(.tap)
        remarkDraft = RemarkDraft(remark: remark)
    }

    func guest(_ id: String) -> Guest? {
        store.guest(id)
    }

    func remarkLine(_ remark: PairRemark) -> String {
        let rule = SeatRule(kind: remark.kind, first: remark.first, second: remark.second)
        return store.phrase(for: rule)
    }

    func tilt(for guest: Guest) -> Double {
        let value = guest.id.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        return Double(value % 5 - 2) * 0.9
    }
}
