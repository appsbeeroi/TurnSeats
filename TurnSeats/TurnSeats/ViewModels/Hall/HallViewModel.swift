import SwiftUI

@Observable
final class HallViewModel {
    enum Room: String, Identifiable, CaseIterable {
        case bells
        case cloth
        case host
        case toy

        var id: String { rawValue }

        var title: String {
            switch self {
            case .bells: "Bells"
            case .cloth: "Cloth"
            case .host: "Host card"
            case .toy: "Rule toy"
            }
        }

        var detail: String {
            switch self {
            case .bells: "Every sound in the house"
            case .cloth: "How the table is dressed"
            case .host: "House name and midnight line"
            case .toy: "Practice beside, apart and ends"
            }
        }

        var image: ImageResource {
            switch self {
            case .bells: .bell
            case .cloth: .candle
            case .host: .waxSeal
            case .toy: .bauble
            }
        }

        var tint: Color {
            switch self {
            case .bells: .gold
            case .cloth: .candy
            case .host: .berry
            case .toy: .frost
            }
        }
    }

    private let store = TableStore.shared
    private let router = TabRouter.shared

    var room: Room?
    var isPrivacyOpen = false

    var seasonGoal: Int {
        max(1, NapkinTuning.seasonStarGoal)
    }

    var seasonProgress: Double {
        min(1, Double(store.totalStars) / Double(seasonGoal))
    }

    var seasonLine: String {
        "\(min(store.totalStars, seasonGoal)) of \(seasonGoal) stars this season"
    }

    var seasonHint: String {
        let left = seasonGoal - store.totalStars
        return left > 0 ? "\(left) to go" : "All gold"
    }

    var recentNights: [String] {
        store.ledger.nights.prefix(max(0, NapkinTuning.nightPreviewDepth)).map(\.sittingTitle)
    }

    var footerNote: String {
        NapkinTuning.footer
    }

    var versionText: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? ""
        let build = info?["CFBundleVersion"] as? String ?? ""
        return "TurnSeats \(short) (\(build))"
    }

    var houseName: String {
        store.house.houseName.isEmpty ? "Your house" : store.house.houseName
    }

    var hostLine: String {
        store.house.hostName.isEmpty ? "No host named yet" : "Hosted by \(store.house.hostName)"
    }

    var midnightLine: String {
        store.house.midnightLine
    }

    var totalStars: Int {
        store.totalStars
    }

    var nights: Int {
        store.ledger.nights.count
    }

    var openBooks: Int {
        store.unlockedBooks.count
    }

    var books: [Book] {
        store.unlockedBooks
    }

    var tonight: Book? {
        store.tonightBook
    }

    var tonightLine: String {
        guard let book = tonight, let sitting = store.firstUnfinished(in: book) else { return "" }
        return "Next up: \(sitting.title)"
    }

    var soundLine: String {
        if store.house.isMuted { return "All bells are silent" }
        let off = store.house.mutedCues.count
        return off == 0 ? "Every bell rings" : "\(off) bells silenced"
    }

    var clothLine: String {
        store.house.cloth.title
    }

    func line(for room: Room) -> String {
        switch room {
        case .bells: soundLine
        case .cloth: clothLine
        case .host: store.house.hostName.isEmpty ? room.detail : store.house.hostName
        case .toy: room.detail
        }
    }

    func open(_ room: Room) {
        SoundBoard.shared.play(.page)
        Haptics.tap()
        self.room = room
    }

    func openPrivacy() {
        SoundBoard.shared.play(.page)
        isPrivacyOpen = true
    }

    func noteRate() {
        SoundBoard.shared.play(.tap)
        Haptics.tap()
    }

    func selectTonight(_ book: Book) {
        SoundBoard.shared.play(.toggle)
        Haptics.select()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            store.updateHouse { $0.tonightBookID = book.id }
        }
    }

    func continueTonight() {
        guard let book = tonight, let sitting = store.firstUnfinished(in: book) else { return }
        if let course = store.openCourse, course.sittingID != sitting.id, let open = store.sitting(course.sittingID) {
            router.present(
                AlertContent(
                    title: "Leave \(open.title)?",
                    message: "\(course.seatedCount) guests are seated in the open course. Tonight's book continues with \(sitting.title).",
                    mood: .warning,
                    actions: [
                        .destructive("Continue \(book.title)") { [weak self] in self?.seat(sitting) },
                        .quiet("Stay with the open course"),
                    ]
                )
            )
            return
        }
        seat(sitting)
    }

    private func seat(_ sitting: Sitting) {
        if store.course?.sittingID != sitting.id || store.course?.isFinished == true {
            store.startCourse(sitting)
        }
        SoundBoard.shared.play(.seat)
        router.open(.round)
    }
}
