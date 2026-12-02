import SwiftUI

@Observable
final class CompareViewModel {
    private let store = TableStore.shared
    let nightID: UUID
    var otherID: UUID?

    init(nightID: UUID) {
        self.nightID = nightID
        otherID = TableStore.shared.ledger.nights.first { night in
            night.id != nightID && night.seatCount == TableStore.shared.night(nightID)?.seatCount
        }?.id
    }

    var night: KeptNight? {
        store.night(nightID)
    }

    var other: KeptNight? {
        otherID.flatMap { store.night($0) }
    }

    var candidates: [KeptNight] {
        guard let night else { return [] }
        return store.ledger.nights.filter { $0.id != night.id && $0.seatCount == night.seatCount }
    }

    func select(_ night: KeptNight) {
        SoundBoard.shared.play(.toggle)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            otherID = night.id
        }
    }

    func seats(for night: KeptNight) -> [TableSeatItem] {
        night.seats.enumerated().map { index, snapshot in
            TableSeatItem(id: index, letter: snapshot.monogram, seal: snapshot.seal)
        }
    }

    func sameSeats(_ a: KeptNight, _ b: KeptNight) -> Int {
        zip(a.seats, b.seats).filter { $0.name == $1.name }.count
    }

    var verdict: String {
        guard let night, let other else { return "" }
        if night.stars != other.stars {
            let better = night.stars > other.stars ? night : other
            return "\(better.sittingTitle) shines brighter with \(better.stars) stars."
        }
        if night.moves != other.moves {
            let better = night.moves < other.moves ? night : other
            return "Same stars, but \(better.sittingTitle) took fewer moves."
        }
        return "Both nights went equally well. Keep the one with the better toast."
    }

    func remember(_ keep: KeptNight) {
        let pinned = store.pinnedNights
        if keep.isPinned {
            SoundBoard.shared.play(.tap)
            return
        }
        let replaced = pinned.count >= TableStore.pinLimit ? pinned.min { $0.date < $1.date }?.id : nil
        store.pin(keep.id, replacing: replaced)
        SoundBoard.shared.play(.star)
        Haptics.success()
    }
}
