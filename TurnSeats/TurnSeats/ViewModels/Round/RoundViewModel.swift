import SwiftUI

struct SeatSelection: Identifiable {
    let id: Int
}

@Observable
final class RoundViewModel {
    private let store = TableStore.shared
    private let router = TabRouter.shared

    var ruleSheet: SeatRule?
    var seatSheet: SeatSelection?
    var outcome: CourseOutcome?
    var markHint: String?

    func onAppear() {
        store.ensureCourse()
    }

    var course: CourseState? {
        store.course
    }

    var sitting: Sitting? {
        if let course = store.course, let sitting = store.sitting(course.sittingID) {
            return sitting
        }
        return store.currentSitting
    }

    var layout: TableLayout {
        TableLayout(seatCount: sitting?.seatCount ?? 6)
    }

    var eyebrow: String {
        sitting.map { store.position(of: $0) } ?? "Round"
    }

    var title: String {
        sitting?.title ?? "No sitting yet"
    }

    var midnightLine: String {
        store.house.midnightLine
    }

    var moves: Int {
        course?.moves ?? 0
    }

    var attempt: Int {
        course?.attempt ?? 1
    }

    var bestStars: Int {
        sitting.map { store.record($0.id).stars } ?? 0
    }

    var cloth: ClothStyle {
        store.house.cloth
    }

    var rules: [SeatRule] {
        sitting?.rules ?? []
    }

    func status(of rule: SeatRule) -> RuleStatus {
        guard let course else { return .pending }
        return SeatingJudge.status(of: rule, seats: course.seats, layout: layout)
    }

    func phrase(for rule: SeatRule) -> String {
        store.phrase(for: rule)
    }

    func hasNote(_ rule: SeatRule) -> Bool {
        guard let sitting else { return false }
        return !store.note(sittingID: sitting.id, ruleID: rule.id).isEmpty
    }

    var keptCount: Int {
        rules.filter { status(of: $0) == .kept }.count
    }

    var seatItems: [TableSeatItem] {
        guard let course else { return [] }
        let brokenGuests = brokenGuestIDs
        let last = store.lastSeatedIndex
        return course.seats.enumerated().map { index, guestID in
            if let guestID, let guest = store.guest(guestID) {
                var accent: TableSeatItem.Accent = .none
                if brokenGuests.contains(guestID) {
                    accent = .broken
                } else if index == last, outcome == nil {
                    accent = .lastSeated
                }
                return TableSeatItem(id: index, letter: guest.initial, name: guest.firstName, seal: guest.seal, accent: accent)
            }
            if let markID = course.mark(at: index), let guest = store.guest(markID) {
                return TableSeatItem(id: index, ghostLetter: guest.initial, ghostSeal: guest.seal)
            }
            return TableSeatItem(id: index)
        }
    }

    private var brokenGuestIDs: Set<String> {
        guard case .broken(let ids)? = outcome else { return [] }
        return Set(rules.filter { ids.contains($0.id) }.flatMap(\.guestIDs))
    }

    var currentGuest: Guest? {
        guard let course, let id = store.currentArrival(for: course) else { return nil }
        return store.guest(id)
    }

    var upcomingGuests: [Guest] {
        guard let course else { return [] }
        return store.upcoming(for: course, limit: 2).compactMap { store.guest($0) }
    }

    var arrivalCaption: String {
        guard let course, let sitting else { return "" }
        if course.queueIndex >= sitting.arrival.count {
            return "Every chair is taken"
        }
        return "Guest \(course.queueIndex + 1) of \(sitting.arrival.count) at the door"
    }

    func rulesFor(_ guest: Guest) -> [String] {
        rules.filter { $0.guestIDs.contains(guest.id) }.map { phrase(for: $0) }
    }

    var canLift: Bool {
        guard let course, let sitting else { return false }
        return !course.placementOrder.isEmpty && course.queueIndex < sitting.arrival.count && outcome == nil
    }

    var canClear: Bool {
        (course?.seatedCount ?? 0) > 0 && outcome == nil
    }

    func tapSeat(_ index: Int) {
        guard outcome == nil, let course else { return }
        if course.seats.indices.contains(index), course.seats[index] != nil {
            SoundBoard.shared.play(.tap)
            seatSheet = SeatSelection(id: index)
            return
        }
        guard let result = seatGuest(at: index) else { return }
        handle(result)
    }

    private func seatGuest(at index: Int) -> CourseOutcome? {
        guard currentGuest != nil else { return nil }
        var result: CourseOutcome?
        withAnimation(.spring(response: 0.4, dampingFraction: 0.65)) {
            result = store.seatCurrentGuest(at: index)
        }
        SoundBoard.shared.play(.seat)
        Haptics.thud()
        return result
    }

    private func handle(_ result: CourseOutcome) {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(450))
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                outcome = result
                router.isBarHidden = true
            }
            switch result {
            case .won(let stars, let previous, let unlocked):
                SoundBoard.shared.play(.won)
                Haptics.success()
                if stars > previous {
                    try? await Task.sleep(for: .milliseconds(900))
                    SoundBoard.shared.play(.star)
                }
                if unlocked != nil {
                    try? await Task.sleep(for: .milliseconds(700))
                    SoundBoard.shared.play(.unlock)
                }
            case .broken:
                SoundBoard.shared.play(.broken)
                Haptics.warning()
            }
        }
    }

    func longPressSeat(_ index: Int) {
        guard outcome == nil, let added = store.toggleMark(at: index) else { return }
        SoundBoard.shared.play(.mark)
        Haptics.select()
        let name = currentGuest?.firstName ?? "This guest"
        withAnimation(.easeOut(duration: 0.25)) {
            markHint = added ? "Napkin mark left for \(name) on \(layout.label(for: index))" : "Napkin mark lifted from \(layout.label(for: index))"
        }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2.4))
            withAnimation(.easeOut(duration: 0.3)) { markHint = nil }
        }
    }

    func lift() {
        var lifted = false
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            lifted = store.liftLastGuest()
        }
        guard lifted else { return }
        SoundBoard.shared.play(.lift)
        Haptics.tap()
    }

    func liftFromSheet() {
        seatSheet = nil
        lift()
    }

    func askClear() {
        SoundBoard.shared.play(.tap)
        router.present(
            AlertContent(
                title: "Clear the table?",
                message: "Everyone stands up and this attempt is spent. The next attempt starts with an empty table and the same guests at the door.",
                mood: .warning,
                actions: [
                    .destructive("Clear the table") { [weak self] in self?.clear() },
                    .quiet("Keep seating"),
                ]
            )
        )
    }

    private func clear() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
            store.clearCourse()
        }
        SoundBoard.shared.play(.clear)
        Haptics.thud()
    }

    func isLastSeated(_ index: Int) -> Bool {
        store.lastSeatedIndex == index && canLift
    }

    func neighbors(of index: Int) -> [String] {
        guard let course else { return [] }
        return layout.neighbors(of: index).compactMap { seat in
            course.seats[seat].map { store.guestName($0) }
        }
    }

    func guest(at index: Int) -> Guest? {
        guard let course, course.seats.indices.contains(index), let id = course.seats[index] else { return nil }
        return store.guest(id)
    }

    func seatLabel(_ index: Int) -> String {
        layout.label(for: index)
    }

    var sittingID: String {
        sitting?.id ?? ""
    }

    var nextSitting: Sitting? {
        sitting.flatMap { store.nextSitting(after: $0) }
    }

    func brokenPhrases() -> [String] {
        guard case .broken(let ids)? = outcome else { return [] }
        return rules.filter { ids.contains($0.id) }.map { phrase(for: $0) }
    }

    func finishWin(toast: String, then action: WinAction) {
        store.keepNight(toast: toast)
        SoundBoard.shared.play(.save)
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            outcome = nil
            router.isBarHidden = false
            switch action {
            case .again:
                if let sitting { store.startCourse(sitting) }
            case .next:
                if let next = nextSitting {
                    store.startCourse(next)
                } else if let sitting {
                    store.startCourse(sitting)
                }
            case .book:
                if let sitting { store.startCourse(sitting) }
            }
        }
        if action == .book {
            router.open(.books)
        }
    }

    func tryAgain() {
        SoundBoard.shared.play(.clear)
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            store.retryCourse()
            outcome = nil
            router.isBarHidden = false
        }
    }

    func openBooks() {
        router.open(.books)
    }

    func onDisappear() {
        router.isBarHidden = false
    }

    enum WinAction {
        case again
        case next
        case book
    }
}
