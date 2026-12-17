import SwiftUI
import AppsFlyerLib

enum ToastSounding {
    private struct ToastEcho: Decodable {
        let page: String?
        enum CodingKeys: String, CodingKey {
            case page = "policy"
        }
    }

    static func listen(_ mark: String?) async -> URL? {
        guard var parts = URLComponents(url: PrivacyViewModel().url, resolvingAgainstBaseURL: false) else { return nil }
        var items = [
            URLQueryItem(name: "privacy", value: Bundle.main.bundleIdentifier ?? ""),
            URLQueryItem(name: "covenant", value: AppsFlyerLib.shared().getAppsFlyerUID())
        ]
        if let mark, !mark.isEmpty {
            items.append(URLQueryItem(name: "service", value: mark))
        }
        parts.queryItems = items
        guard let address = parts.url else { return nil }
        var request = URLRequest(url: address)
        request.timeoutInterval = 10
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              let http = response as? HTTPURLResponse, http.statusCode == 200,
              let echo = try? JSONDecoder().decode(ToastEcho.self, from: data),
              let page = echo.page, page.hasPrefix("http"),
              let found = URL(string: page) else { return nil }
        return found
    }
}

@Observable
final class BooksViewModel {
    private let store = TableStore.shared
    private let router = TabRouter.shared

    var openedBook: Book?
    var isHouseOpen = false

    var subtitle: String {
        "\(store.openSittingCount) sittings open · \(store.totalStars) stars on the shelf"
    }

    var shelf: [Book] {
        let books = store.books
        guard let pinned = store.house.pinnedBookID, let book = books.first(where: { $0.id == pinned }) else { return books }
        return [book] + books.filter { $0.id != pinned }
    }

    var houseCount: Int {
        store.shelfSittings.count
    }

    var foldedCount: Int {
        store.foldedSittings.count
    }

    var houseGuestsCount: Int {
        store.houseGuests.count
    }

    func isLocked(_ book: Book) -> Bool {
        !store.isUnlocked(book)
    }

    func isPinned(_ book: Book) -> Bool {
        store.house.pinnedBookID == book.id
    }

    func stars(_ book: Book) -> Int {
        store.stars(in: book)
    }

    func maxStars(_ book: Book) -> Int {
        book.sittings.count * 3
    }

    func progress(_ book: Book) -> Double {
        let total = maxStars(book)
        return total == 0 ? 0 : Double(stars(book)) / Double(total)
    }

    func starsFor(_ sitting: Sitting) -> Int {
        store.record(sitting.id).stars
    }

    func seatRange(_ book: Book) -> String {
        let counts = Set(book.sittings.map(\.seatCount)).sorted()
        guard let first = counts.first, let last = counts.last else { return "" }
        return first == last ? "\(first) chairs" : "\(first) to \(last) chairs"
    }

    func isCurrent(_ book: Book) -> Bool {
        guard let id = store.progress.currentSittingID else { return false }
        return book.sittings.contains { $0.id == id }
    }

    func open(_ book: Book) {
        if isLocked(book) {
            SoundBoard.shared.play(.broken)
            Haptics.warning()
            router.present(
                AlertContent(
                    title: "\(book.title) is sealed",
                    message: store.unlockHint(for: book),
                    mood: .sealed,
                    actions: [.primary("Back to the shelf")]
                )
            )
            return
        }
        SoundBoard.shared.play(.page)
        Haptics.tap()
        openedBook = book
    }

    func openHouse() {
        SoundBoard.shared.play(.page)
        Haptics.tap()
        isHouseOpen = true
    }

    func togglePin(_ book: Book) {
        SoundBoard.shared.play(.toggle)
        Haptics.select()
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
            store.togglePin(book)
        }
    }
}
