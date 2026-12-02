import SwiftUI

@Observable
final class TableStore {
    static let shared = TableStore()
    static let houseGuestLimit = 8
    static let pinLimit = 3

    @ObservationIgnored private let storage: JSONStorage
    let catalog: SittingCatalog
    private(set) var house: HouseState
    private(set) var progress: ProgressState
    private(set) var ledger: LedgerState
    private(set) var cards: CardsState
    private(set) var customSittings: [Sitting]

    private init() {
        let storage = JSONStorage()
        let catalog = JSONStorage.bundledCatalog()
        self.storage = storage
        self.catalog = catalog
        house = storage.load(HouseState.self, from: .house) ?? HouseState()
        progress = storage.load(ProgressState.self, from: .progress) ?? ProgressState()
        ledger = storage.load(LedgerState.self, from: .wins) ?? LedgerState()
        customSittings = storage.load([Sitting].self, from: .customSittings) ?? []
        var loadedCards = storage.load(CardsState.self, from: .cards) ?? CardsState()
        for guest in catalog.guests where !loadedCards.guests.contains(where: { $0.id == guest.id }) {
            loadedCards.guests.append(guest)
        }
        cards = loadedCards
        normalizeCourse()
        SoundBoard.shared.isAllowed = { cue in
            let house = TableStore.shared.house
            return !house.isMuted && !house.mutedCues.contains(cue.rawValue)
        }
    }

    private func normalizeCourse() {
        guard var course = progress.course, let sitting = sitting(course.sittingID) else {
            progress.course = nil
            return
        }
        if course.isFinished {
            progress.course = nil
        } else if course.queueIndex >= sitting.arrival.count {
            course.seats = Array(repeating: nil, count: sitting.seatCount)
            course.queueIndex = 0
            course.placementOrder = []
            course.liftsThisAttempt = 0
            course.attempt += 1
            progress.course = course
        }
        storage.save(progress, to: .progress)
    }

    func updateHouse(_ change: (inout HouseState) -> Void) {
        change(&house)
        storage.save(house, to: .house)
    }

    private func updateProgress(_ change: (inout ProgressState) -> Void) {
        change(&progress)
        storage.save(progress, to: .progress)
    }

    private func updateLedger(_ change: (inout LedgerState) -> Void) {
        change(&ledger)
        storage.save(ledger, to: .wins)
    }

    private func updateCards(_ change: (inout CardsState) -> Void) {
        change(&cards)
        storage.save(cards, to: .cards)
    }

    private func updateCustom(_ change: (inout [Sitting]) -> Void) {
        change(&customSittings)
        storage.save(customSittings, to: .customSittings)
    }
}

extension TableStore {
    var books: [Book] {
        catalog.books
    }

    var allSittings: [Sitting] {
        books.flatMap(\.sittings) + customSittings
    }

    var shelfSittings: [Sitting] {
        customSittings.filter { !house.foldedSittingIDs.contains($0.id) }
    }

    var foldedSittings: [Sitting] {
        customSittings.filter { house.foldedSittingIDs.contains($0.id) }
    }

    func sitting(_ id: String) -> Sitting? {
        allSittings.first { $0.id == id }
    }

    func book(containing sittingID: String) -> Book? {
        books.first { book in book.sittings.contains { $0.id == sittingID } }
    }

    func book(_ id: String) -> Book? {
        books.first { $0.id == id }
    }

    func guest(_ id: String) -> Guest? {
        cards.guests.first { $0.id == id }
    }

    func guestName(_ id: String) -> String {
        guest(id)?.name ?? "A missing guest"
    }

    var tableGuests: [Guest] {
        cards.guests.filter { !$0.isHouse }
    }

    var houseGuests: [Guest] {
        cards.guests.filter(\.isHouse)
    }

    func record(_ sittingID: String) -> LevelRecord {
        progress.records[sittingID] ?? LevelRecord()
    }

    func stars(in book: Book) -> Int {
        book.sittings.reduce(0) { $0 + record($1.id).stars }
    }

    var totalStars: Int {
        progress.records.values.reduce(0) { $0 + $1.stars }
    }

    func isUnlocked(_ book: Book) -> Bool {
        guard let index = books.firstIndex(of: book), index > 0 else { return true }
        return books[index - 1].sittings.allSatisfy { record($0.id).stars > 0 }
    }

    func unlockHint(for book: Book) -> String {
        guard let index = books.firstIndex(of: book), index > 0 else { return "" }
        let previous = books[index - 1]
        let missing = previous.sittings.filter { record($0.id).stars == 0 }.count
        let noun = missing == 1 ? "sitting" : "sittings"
        return "Earn at least one star on every sitting in \(previous.title). \(missing) \(noun) still waiting."
    }

    var unlockedBooks: [Book] {
        books.filter { isUnlocked($0) }
    }

    var openSittingCount: Int {
        unlockedBooks.reduce(0) { $0 + $1.sittings.count } + shelfSittings.count
    }

    func firstUnfinished(in book: Book) -> Sitting? {
        book.sittings.first { record($0.id).stars < 3 } ?? book.sittings.first
    }

    var tonightBook: Book? {
        if let id = house.tonightBookID, let book = book(id), isUnlocked(book) {
            return book
        }
        return unlockedBooks.last
    }

    var currentSitting: Sitting? {
        if let id = progress.currentSittingID, let sitting = sitting(id) {
            return sitting
        }
        return books.first?.sittings.first
    }

    func nextSitting(after sitting: Sitting) -> Sitting? {
        if sitting.isHouse {
            guard let index = shelfSittings.firstIndex(where: { $0.id == sitting.id }) else { return nil }
            let next = shelfSittings.index(after: index)
            return next < shelfSittings.count ? shelfSittings[next] : nil
        }
        guard let book = book(containing: sitting.id), let index = book.sittings.firstIndex(of: sitting) else { return nil }
        if index + 1 < book.sittings.count {
            return book.sittings[index + 1]
        }
        guard let bookIndex = books.firstIndex(of: book), bookIndex + 1 < books.count else { return nil }
        let nextBook = books[bookIndex + 1]
        return isUnlocked(nextBook) ? nextBook.sittings.first : nil
    }

    func position(of sitting: Sitting) -> String {
        if sitting.isHouse {
            return "House Book"
        }
        guard let book = book(containing: sitting.id), let index = book.sittings.firstIndex(of: sitting) else { return "" }
        return "\(book.title) · \(index + 1) of \(book.sittings.count)"
    }

    func phrase(for rule: SeatRule) -> String {
        let first = guestName(rule.first)
        switch rule.kind {
        case .beside:
            return "\(first) sits beside \(guestName(rule.second ?? ""))"
        case .apart:
            return "\(first) sits apart from \(guestName(rule.second ?? ""))"
        case .edge:
            return "\(first) takes an end of the table"
        }
    }

    func noteKey(sittingID: String, ruleID: String) -> String {
        "\(sittingID)|\(ruleID)"
    }

    func note(sittingID: String, ruleID: String) -> String {
        progress.ruleNotes[noteKey(sittingID: sittingID, ruleID: ruleID)] ?? ""
    }

    func setNote(_ text: String, sittingID: String, ruleID: String) {
        let key = noteKey(sittingID: sittingID, ruleID: ruleID)
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        updateProgress { state in
            if trimmed.isEmpty {
                state.ruleNotes.removeValue(forKey: key)
            } else {
                state.ruleNotes[key] = trimmed
            }
        }
    }
}

extension TableStore {
    var course: CourseState? {
        progress.course
    }

    var openCourse: CourseState? {
        guard let course = progress.course, course.isOpen else { return nil }
        return course
    }

    func ensureCourse() {
        guard let sitting = currentSitting else { return }
        if let course = progress.course, course.sittingID == sitting.id, !course.isFinished {
            return
        }
        updateProgress { state in
            state.currentSittingID = sitting.id
            state.course = CourseState(sitting: sitting)
        }
    }

    func startCourse(_ sitting: Sitting) {
        updateProgress { state in
            state.currentSittingID = sitting.id
            state.course = CourseState(sitting: sitting)
        }
    }

    func currentArrival(for course: CourseState) -> String? {
        guard let sitting = sitting(course.sittingID), course.queueIndex < sitting.arrival.count else { return nil }
        return sitting.arrival[course.queueIndex]
    }

    func upcoming(for course: CourseState, limit: Int) -> [String] {
        guard let sitting = sitting(course.sittingID) else { return [] }
        let start = course.queueIndex + 1
        guard start < sitting.arrival.count else { return [] }
        return Array(sitting.arrival[start..<min(sitting.arrival.count, start + limit)])
    }

    func seatCurrentGuest(at seat: Int) -> CourseOutcome? {
        guard
            var course = progress.course,
            let sitting = sitting(course.sittingID),
            !course.isFinished,
            course.seats.indices.contains(seat),
            course.seats[seat] == nil,
            course.queueIndex < sitting.arrival.count
        else { return nil }
        course.seats[seat] = sitting.arrival[course.queueIndex]
        course.queueIndex += 1
        course.moves += 1
        course.placementOrder.append(seat)
        course.marks.removeValue(forKey: String(seat))
        var state = progress
        var outcome: CourseOutcome?
        if course.queueIndex == sitting.arrival.count {
            outcome = judge(&course, sitting: sitting, state: &state)
        }
        state.course = course
        progress = state
        storage.save(progress, to: .progress)
        return outcome
    }

    private func judge(_ course: inout CourseState, sitting: Sitting, state: inout ProgressState) -> CourseOutcome {
        let layout = TableLayout(seatCount: sitting.seatCount)
        let broken = sitting.rules.filter { SeatingJudge.status(of: $0, seats: course.seats, layout: layout) != .kept }
        guard broken.isEmpty else {
            return .broken(ruleIDs: broken.map(\.id))
        }
        let unlockedBefore = Set(unlockedBooks.map(\.id))
        let stars = SeatingJudge.stars(attempt: course.attempt, lifts: course.liftsThisAttempt)
        var record = state.records[sitting.id] ?? LevelRecord()
        let previous = record.stars
        record.stars = max(record.stars, stars)
        record.bestMoves = record.bestMoves == 0 ? course.moves : min(record.bestMoves, course.moves)
        record.bestAttempts = record.bestAttempts == 0 ? course.attempt : min(record.bestAttempts, course.attempt)
        record.wins += 1
        state.records[sitting.id] = record
        course.isFinished = true
        let unlockedNow = books.filter { book in
            guard let index = books.firstIndex(of: book), index > 0 else { return true }
            return books[index - 1].sittings.allSatisfy { (state.records[$0.id]?.stars ?? 0) > 0 }
        }
        let fresh = unlockedNow.first { !unlockedBefore.contains($0.id) }
        return .won(stars: stars, previousStars: previous, unlockedBook: fresh?.title)
    }

    func retryCourse() {
        guard var course = progress.course, let sitting = sitting(course.sittingID) else { return }
        course.seats = Array(repeating: nil, count: sitting.seatCount)
        course.queueIndex = 0
        course.placementOrder = []
        course.liftsThisAttempt = 0
        course.attempt += 1
        course.isFinished = false
        updateProgress { $0.course = course }
    }

    func clearCourse() {
        guard let course = progress.course, course.seatedCount > 0 else { return }
        retryCourse()
    }

    func liftLastGuest() -> Bool {
        guard
            var course = progress.course,
            let sitting = sitting(course.sittingID),
            !course.isFinished,
            course.queueIndex < sitting.arrival.count,
            let seat = course.placementOrder.popLast()
        else { return false }
        course.seats[seat] = nil
        course.queueIndex -= 1
        course.moves += 1
        course.liftsThisAttempt += 1
        updateProgress { $0.course = course }
        return true
    }

    var lastSeatedIndex: Int? {
        progress.course?.placementOrder.last
    }

    func toggleMark(at seat: Int) -> Bool? {
        guard
            var course = progress.course,
            course.seats.indices.contains(seat),
            course.seats[seat] == nil,
            let guestID = currentArrival(for: course)
        else { return nil }
        let key = String(seat)
        let added: Bool
        if course.marks[key] == guestID {
            course.marks.removeValue(forKey: key)
            added = false
        } else {
            course.marks = course.marks.filter { $0.value != guestID }
            course.marks[key] = guestID
            added = true
        }
        updateProgress { $0.course = course }
        return added
    }

    func keepNight(toast: String) {
        guard let course = progress.course, let sitting = sitting(course.sittingID), course.isFinished else { return }
        let book = book(containing: sitting.id)
        let snapshots = course.seats.map { id -> SeatSnapshot in
            let guest = id.flatMap { self.guest($0) }
            return SeatSnapshot(name: guest?.name ?? "Empty", monogram: guest?.initial ?? "", seal: guest?.seal ?? .grape)
        }
        let night = KeptNight(
            sittingID: sitting.id,
            sittingTitle: sitting.title,
            bookID: book?.id ?? "house",
            bookTitle: book?.title ?? "House Book",
            seatCount: sitting.seatCount,
            seats: snapshots,
            rules: sitting.rules.map { phrase(for: $0) },
            toast: toast.trimmingCharacters(in: .whitespacesAndNewlines),
            note: "",
            moves: course.moves,
            attempts: course.attempt,
            stars: SeatingJudge.stars(attempt: course.attempt, lifts: course.liftsThisAttempt),
            date: Date(),
            isPinned: false
        )
        updateLedger { $0.nights.insert(night, at: 0) }
    }
}

extension TableStore {
    var pinnedNights: [KeptNight] {
        ledger.nights.filter(\.isPinned)
    }

    func night(_ id: UUID) -> KeptNight? {
        ledger.nights.first { $0.id == id }
    }

    func saveNight(_ night: KeptNight) {
        updateLedger { state in
            if let index = state.nights.firstIndex(where: { $0.id == night.id }) {
                state.nights[index] = night
            }
        }
    }

    func deleteNight(_ id: UUID) {
        updateLedger { $0.nights.removeAll { $0.id == id } }
    }

    func pin(_ id: UUID, replacing replaced: UUID?) {
        updateLedger { state in
            if let replaced, let index = state.nights.firstIndex(where: { $0.id == replaced }) {
                state.nights[index].isPinned = false
            }
            if let index = state.nights.firstIndex(where: { $0.id == id }) {
                state.nights[index].isPinned = true
            }
        }
    }

    func unpin(_ id: UUID) {
        updateLedger { state in
            if let index = state.nights.firstIndex(where: { $0.id == id }) {
                state.nights[index].isPinned = false
            }
        }
    }

    func saveSlip(_ slip: PaperSlip) {
        updateLedger { state in
            if let index = state.slips.firstIndex(where: { $0.id == slip.id }) {
                state.slips[index] = slip
            } else {
                state.slips.insert(slip, at: 0)
            }
        }
    }

    func deleteSlip(_ id: UUID) {
        updateLedger { $0.slips.removeAll { $0.id == id } }
    }
}

extension TableStore {
    var canAddHouseGuest: Bool {
        houseGuests.count < Self.houseGuestLimit
    }

    func saveGuest(_ guest: Guest) {
        updateCards { state in
            if let index = state.guests.firstIndex(where: { $0.id == guest.id }) {
                state.guests[index] = guest
            } else {
                state.guests.append(guest)
            }
        }
    }

    func sittingsUsing(_ guestID: String) -> [Sitting] {
        customSittings.filter { $0.arrival.contains(guestID) }
    }

    func deleteGuest(_ id: String) {
        updateCards { state in
            state.guests.removeAll { $0.id == id && $0.isHouse }
            state.remarks.removeAll { $0.first == id || $0.second == id }
        }
    }

    func originalGuest(_ id: String) -> Guest? {
        catalog.guests.first { $0.id == id }
    }

    func saveRemark(_ remark: PairRemark) {
        updateCards { state in
            if let index = state.remarks.firstIndex(where: { $0.id == remark.id }) {
                state.remarks[index] = remark
            } else {
                state.remarks.insert(remark, at: 0)
            }
        }
    }

    func deleteRemark(_ id: UUID) {
        updateCards { $0.remarks.removeAll { $0.id == id } }
    }

    func remarks(for guestIDs: Set<String>) -> [PairRemark] {
        cards.remarks.filter { guestIDs.contains($0.first) && guestIDs.contains($0.second) }
    }
}

extension TableStore {
    func saveSitting(_ sitting: Sitting) {
        updateCustom { list in
            if let index = list.firstIndex(where: { $0.id == sitting.id }) {
                list[index] = sitting
            } else {
                list.append(sitting)
            }
        }
        if progress.course?.sittingID == sitting.id {
            startCourse(sitting)
        }
    }

    func deleteSitting(_ id: String) {
        updateCustom { $0.removeAll { $0.id == id } }
        updateHouse { $0.foldedSittingIDs.removeAll { $0 == id } }
        if progress.currentSittingID == id {
            updateProgress { state in
                state.currentSittingID = nil
                state.course = nil
            }
        }
    }

    func setFolded(_ folded: Bool, sittingID: String) {
        updateHouse { state in
            state.foldedSittingIDs.removeAll { $0 == sittingID }
            if folded {
                state.foldedSittingIDs.append(sittingID)
            }
        }
    }

    func togglePin(_ book: Book) {
        updateHouse { $0.pinnedBookID = $0.pinnedBookID == book.id ? nil : book.id }
    }

    func completeOnboarding(houseName: String, hostName: String) {
        let house = houseName.trimmingCharacters(in: .whitespacesAndNewlines)
        let host = hostName.trimmingCharacters(in: .whitespacesAndNewlines)
        updateHouse { state in
            state.houseName = house
            state.hostName = host
            state.isOnboarded = true
        }
        syncHostCard(name: host)
    }

    func saveHostCard(houseName: String, hostName: String, midnightLine: String) {
        let host = hostName.trimmingCharacters(in: .whitespacesAndNewlines)
        updateHouse { state in
            state.houseName = houseName.trimmingCharacters(in: .whitespacesAndNewlines)
            state.hostName = host
            state.midnightLine = midnightLine.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        syncHostCard(name: host)
    }

    private func syncHostCard(name: String) {
        guard !name.isEmpty else { return }
        if var host = cards.guests.first(where: \.isHost) {
            host.name = name
            host.monogram = String(name.prefix(1)).uppercased()
            saveGuest(host)
        } else {
            let host = Guest(
                name: name,
                manner: "Hosts the table tonight and keeps the seating plan",
                monogram: String(name.prefix(1)).uppercased(),
                seal: .gold,
                speaksFirst: true,
                isHost: true
            )
            saveGuest(host)
        }
    }

    func setCueMuted(_ cue: SoundCue, muted: Bool) {
        updateHouse { state in
            state.mutedCues.removeAll { $0 == cue.rawValue }
            if muted {
                state.mutedCues.append(cue.rawValue)
            }
        }
    }

    func isCueOn(_ cue: SoundCue) -> Bool {
        !house.mutedCues.contains(cue.rawValue)
    }
}
