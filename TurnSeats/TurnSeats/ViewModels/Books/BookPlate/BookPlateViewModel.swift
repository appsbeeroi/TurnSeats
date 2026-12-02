import SwiftUI

@Observable
final class BookPlateViewModel {
    private let store = TableStore.shared
    let bookID: String
    var brief: Sitting?

    init(bookID: String) {
        self.bookID = bookID
    }

    var book: Book? {
        store.book(bookID)
    }

    var title: String {
        book?.title ?? "Book"
    }

    var subtitle: String {
        book?.subtitle ?? ""
    }

    var tint: Color {
        book?.ribbon.color ?? .gold
    }

    var sittings: [Sitting] {
        book?.sittings ?? []
    }

    var starsLine: String {
        guard let book else { return "" }
        return "\(store.stars(in: book)) of \(book.sittings.count * 3) stars"
    }

    var nextUp: Sitting? {
        book.flatMap { store.firstUnfinished(in: $0) }
    }

    func record(_ sitting: Sitting) -> LevelRecord {
        store.record(sitting.id)
    }

    func number(_ sitting: Sitting) -> Int {
        (sittings.firstIndex(of: sitting) ?? 0) + 1
    }

    func isCurrent(_ sitting: Sitting) -> Bool {
        store.progress.currentSittingID == sitting.id
    }

    func openBrief(_ sitting: Sitting) {
        SoundBoard.shared.play(.tap)
        Haptics.tap()
        brief = sitting
    }

    func goToRound() {
        TabRouter.shared.open(.round)
    }
}
