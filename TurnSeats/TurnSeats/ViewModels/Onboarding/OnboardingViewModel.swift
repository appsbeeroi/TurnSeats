import SwiftUI

@Observable
final class OnboardingViewModel {
    struct Page: Identifiable {
        let id: Int
        let eyebrow: String
        let title: String
        let message: String
        let tint: Color
    }

    private let store = TableStore.shared

    var index = 0
    var houseName = ""
    var hostName = ""
    var alert: AlertContent?

    let pages: [Page] = [
        Page(
            id: 0,
            eyebrow: "One at a time",
            title: "Guests step in alone",
            message: "Each turn the next guest walks through the door. You pick the chair, they take it, and the table slowly fills.",
            tint: .candy
        ),
        Page(
            id: 1,
            eyebrow: "The book decides",
            title: "Every sitting has its rules",
            message: "Some guests must sit beside each other, some must be kept apart, and some insist on an end of the table.",
            tint: .gold
        ),
        Page(
            id: 2,
            eyebrow: "Brighter with fewer tries",
            title: "Name your house",
            message: "Fewer attempts earn more stars. Every won night is kept in the Ledger with the toast you write for it.",
            tint: .frost
        ),
    ]

    var page: Page {
        pages[index]
    }

    var isLast: Bool {
        index == pages.count - 1
    }

    var primaryTitle: String {
        isLast ? "Open the doors" : "Next"
    }

    var stepLabel: String {
        "Step \(index + 1) of \(pages.count)"
    }

    var canFinish: Bool {
        !houseName.trimmingCharacters(in: .whitespaces).isEmpty && !hostName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    func advance(onFinish: () -> Void) {
        if isLast {
            finish(onFinish: onFinish)
            return
        }
        SoundBoard.shared.play(.page)
        Haptics.tap()
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            index += 1
        }
    }

    func goBack() {
        guard index > 0 else { return }
        SoundBoard.shared.play(.page)
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            index -= 1
        }
    }

    func jumpToNames() {
        SoundBoard.shared.play(.page)
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            index = pages.count - 1
        }
    }

    func pageChanged() {
        SoundBoard.shared.play(.page)
        Haptics.select()
    }

    private func finish(onFinish: () -> Void) {
        guard canFinish else {
            Haptics.warning()
            alert = AlertContent(
                title: "The door needs a name",
                message: "Write the name of your house and the host who keeps the seating plan. Both appear on the table and in the Hall.",
                mood: .warning,
                actions: [.primary("Write them in")]
            )
            return
        }
        store.completeOnboarding(houseName: houseName, hostName: hostName)
        SoundBoard.shared.play(.save)
        Haptics.success()
        onFinish()
    }

    var tableSeats: [TableSeatItem] {
        let guests = Array(store.catalog.guests.prefix(3))
        return (0..<6).map { index in
            let seatMap = [0: 0, 2: 1, 4: 2]
            if let guestIndex = seatMap[index], guestIndex < guests.count {
                let guest = guests[guestIndex]
                return TableSeatItem(id: index, letter: guest.initial, name: guest.firstName, seal: guest.seal, accent: index == 4 ? .lastSeated : .none)
            }
            return TableSeatItem(id: index)
        }
    }

    var arrivingGuest: Guest? {
        store.catalog.guests.dropFirst(3).first
    }

    var ruleExamples: [(kind: RuleKind, first: Guest, second: Guest?)] {
        let guests = store.catalog.guests
        guard guests.count >= 5 else { return [] }
        return [
            (.beside, guests[0], guests[1]),
            (.apart, guests[2], guests[3]),
            (.edge, guests[4], nil),
        ]
    }

    func ruleText(kind: RuleKind, first: Guest, second: Guest?) -> String {
        switch kind {
        case .beside: "\(first.firstName) sits beside \(second?.firstName ?? "")"
        case .apart: "\(first.firstName) sits apart from \(second?.firstName ?? "")"
        case .edge: "\(first.firstName) takes an end of the table"
        }
    }
}
