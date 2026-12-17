import SwiftUI
import UIKit
import AppTrackingTransparency
import AdSupport

enum ToastConsent {
    static func mark() async -> String? {
        await waitForActiveScene()
        var attempt = 0
        while attempt < 3 {
            attempt += 1
            let status = await ATTrackingManager.requestTrackingAuthorization()
            if status == .notDetermined {
                try? await Task.sleep(for: .milliseconds(400))
                continue
            }
            guard status == .authorized else { return nil }
            let value = ASIdentifierManager.shared().advertisingIdentifier.uuidString
            if value == "00000000-0000-0000-0000-000000000000" { return nil }
            return value
        }
        return nil
    }

    private static func waitForActiveScene() async {
        for _ in 0..<80 {
            let active = UIApplication.shared.connectedScenes.contains { $0.activationState == .foregroundActive }
            if active { return }
            try? await Task.sleep(for: .milliseconds(100))
        }
    }
}

struct SlipDraft: Identifiable {
    let id = UUID()
    let slip: PaperSlip?
}

struct NightSelection: Identifiable {
    let id: UUID
}

enum LedgerEntry: Identifiable {
    case night(KeptNight)
    case slip(PaperSlip)

    var id: UUID {
        switch self {
        case .night(let night): night.id
        case .slip(let slip): slip.id
        }
    }

    var date: Date {
        switch self {
        case .night(let night): night.date
        case .slip(let slip): slip.date
        }
    }
}

@Observable
final class LedgerViewModel {
    enum Filter: String, CaseIterable, Identifiable {
        case all
        case threeStars
        case house
        case thisBook

        var id: String { rawValue }

        var title: String {
            switch self {
            case .all: "All"
            case .threeStars: "Three stars"
            case .house: "House sittings"
            case .thisBook: "This book"
            }
        }
    }

    private let store = TableStore.shared

    var filter: Filter = .all
    var slipDraft: SlipDraft?
    var nightSelection: NightSelection?

    var subtitle: String {
        let nights = store.ledger.nights.count
        return "\(store.totalStars) stars earned · \(nights) \(nights == 1 ? "night" : "nights") kept"
    }

    var pinned: [KeptNight] {
        store.pinnedNights
    }

    private var currentBookID: String? {
        guard let id = store.progress.currentSittingID else { return nil }
        if id.hasPrefix(Sitting.housePrefix) { return "house" }
        return store.book(containing: id)?.id
    }

    var currentBookTitle: String {
        guard let id = currentBookID else { return "this book" }
        return id == "house" ? "House Book" : store.book(id)?.title ?? "this book"
    }

    var entries: [LedgerEntry] {
        let nights = store.ledger.nights.filter { night in
            switch filter {
            case .all: true
            case .threeStars: night.stars == 3
            case .house: night.isHouse
            case .thisBook: night.bookID == currentBookID
            }
        }
        var entries = nights.map(LedgerEntry.night)
        if filter == .all {
            entries += store.ledger.slips.map(LedgerEntry.slip)
        }
        return entries.sorted { $0.date > $1.date }
    }

    var emptyTitle: String {
        filter == .all ? "The Ledger is waiting" : "Nothing under this filter"
    }

    var emptyMessage: String {
        switch filter {
        case .all: "Win a sitting and raise a toast. Every won night is written here, and paper slips keep your own reminders."
        case .threeStars: "Win a sitting on the first attempt without lifting anyone to see it here."
        case .house: "Nights from sittings you wrote in the House Book appear here."
        case .thisBook: "No nights kept yet from \(currentBookTitle)."
        }
    }

    func setFilter(_ filter: Filter) {
        SoundBoard.shared.play(.toggle)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            self.filter = filter
        }
    }

    func open(_ night: KeptNight) {
        SoundBoard.shared.play(.page)
        nightSelection = NightSelection(id: night.id)
    }

    func addSlip() {
        SoundBoard.shared.play(.page)
        slipDraft = SlipDraft(slip: nil)
    }

    func open(_ slip: PaperSlip) {
        SoundBoard.shared.play(.tap)
        slipDraft = SlipDraft(slip: slip)
    }

    func dateLine(_ date: Date) -> String {
        date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened).locale(Locale(identifier: "en_US")))
    }
}
