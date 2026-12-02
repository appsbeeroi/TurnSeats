import SwiftUI

@Observable
final class ClothViewModel {
    private let store = TableStore.shared

    let styles = ClothStyle.allCases
    let layout = TableLayout(seatCount: 6)

    var selected: ClothStyle {
        store.house.cloth
    }

    var previewSeats: [TableSeatItem] {
        let guests = Array(store.catalog.guests.prefix(6))
        return guests.enumerated().map { index, guest in
            TableSeatItem(id: index, letter: guest.initial, seal: guest.seal)
        }
    }

    func select(_ style: ClothStyle) {
        guard style != selected else { return }
        SoundBoard.shared.play(.save)
        Haptics.select()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
            store.updateHouse { $0.cloth = style }
        }
    }
}
