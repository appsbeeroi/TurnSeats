import SwiftUI

@Observable
final class KeptNightViewModel {
    private let store = TableStore.shared
    let nightID: UUID

    var toast: String
    var note: String
    var alert: AlertContent?
    var isChoosingReplacement = false
    var compareSelection: NightSelection?
    var isSaved = false

    init(nightID: UUID) {
        self.nightID = nightID
        let night = TableStore.shared.night(nightID)
        toast = night?.toast ?? ""
        note = night?.note ?? ""
    }

    var night: KeptNight? {
        store.night(nightID)
    }

    var layout: TableLayout {
        TableLayout(seatCount: night?.seatCount ?? 6)
    }

    var seats: [TableSeatItem] {
        guard let night else { return [] }
        return night.seats.enumerated().map { index, snapshot in
            TableSeatItem(
                id: index,
                letter: snapshot.monogram,
                name: snapshot.name.split(separator: " ").first.map(String.init) ?? snapshot.name,
                seal: snapshot.seal
            )
        }
    }

    var dateLine: String {
        guard let night else { return "" }
        return night.date.formatted(Date.FormatStyle(date: .complete, time: .shortened).locale(Locale(identifier: "en_US")))
    }

    var isPinned: Bool {
        night?.isPinned ?? false
    }

    var pinned: [KeptNight] {
        store.pinnedNights
    }

    var compareCandidates: [KeptNight] {
        guard let night else { return [] }
        return store.ledger.nights.filter { $0.id != night.id && $0.seatCount == night.seatCount }
    }

    var hasChanges: Bool {
        guard let night else { return false }
        return night.toast != toast.trimmingCharacters(in: .whitespacesAndNewlines) || night.note != note.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func save() {
        guard var night else { return }
        night.toast = toast.trimmingCharacters(in: .whitespacesAndNewlines)
        night.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        store.saveNight(night)
        SoundBoard.shared.play(.save)
        Haptics.success()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isSaved = true
        }
    }

    func togglePin() {
        guard let night else { return }
        if night.isPinned {
            store.unpin(night.id)
            SoundBoard.shared.play(.toggle)
            return
        }
        if store.pinnedNights.count >= TableStore.pinLimit {
            SoundBoard.shared.play(.tap)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                isChoosingReplacement = true
            }
            return
        }
        store.pin(night.id, replacing: nil)
        SoundBoard.shared.play(.star)
        Haptics.success()
    }

    func replace(_ old: KeptNight) {
        store.pin(nightID, replacing: old.id)
        SoundBoard.shared.play(.star)
        Haptics.success()
        withAnimation(.easeOut(duration: 0.2)) {
            isChoosingReplacement = false
        }
    }

    func cancelReplacement() {
        withAnimation(.easeOut(duration: 0.2)) {
            isChoosingReplacement = false
        }
    }

    func compare() {
        guard !compareCandidates.isEmpty else {
            alert = AlertContent(
                title: "Nothing to set beside it",
                message: "Comparing needs another kept night at a table with \(layout.seatCount) chairs.",
                actions: [.primary("All right")]
            )
            return
        }
        SoundBoard.shared.play(.page)
        compareSelection = NightSelection(id: nightID)
    }

    func askDelete(onDone: @escaping () -> Void) {
        alert = AlertContent(
            title: "Tear this night out?",
            message: "The toast, the note and the seating plan leave the Ledger. Stars earned for the sitting stay where they are.",
            mood: .warning,
            actions: [
                .destructive("Tear it out") { [weak self] in
                    guard let self else { return }
                    store.deleteNight(nightID)
                    SoundBoard.shared.play(.delete)
                    Haptics.thud()
                    onDone()
                },
                .quiet("Keep the night"),
            ]
        )
    }
}
