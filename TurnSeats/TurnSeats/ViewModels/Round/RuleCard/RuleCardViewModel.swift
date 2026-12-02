import SwiftUI

@Observable
final class RuleCardViewModel {
    private let store = TableStore.shared
    let sittingID: String
    let rule: SeatRule
    var note: String
    var isSaved = false

    init(sittingID: String, rule: SeatRule) {
        self.sittingID = sittingID
        self.rule = rule
        note = TableStore.shared.note(sittingID: sittingID, ruleID: rule.id)
    }

    var phrase: String {
        store.phrase(for: rule)
    }

    var guests: [Guest] {
        rule.guestIDs.compactMap { store.guest($0) }
    }

    var status: RuleStatus {
        guard let course = store.course, course.sittingID == sittingID, let sitting = store.sitting(sittingID) else { return .pending }
        return SeatingJudge.status(of: rule, seats: course.seats, layout: TableLayout(seatCount: sitting.seatCount))
    }

    var statusTitle: String {
        switch status {
        case .pending: "Waiting for the guests"
        case .kept: "Kept at the table"
        case .broken: "Broken right now"
        }
    }

    var statusTint: Color {
        switch status {
        case .pending: .goldSoft
        case .kept: .spruce
        case .broken: .berry
        }
    }

    var explanation: String {
        switch rule.kind {
        case .beside:
            "Their chairs must touch. Head and Foot each touch the first chair on both long sides."
        case .apart:
            "Their chairs must not touch, not even around the corner at Head or Foot."
        case .edge:
            "Only two chairs count as ends of the table: Head and Foot, marked with a gold star."
        }
    }

    var hasStoredNote: Bool {
        !store.note(sittingID: sittingID, ruleID: rule.id).isEmpty
    }

    func save() {
        store.setNote(note, sittingID: sittingID, ruleID: rule.id)
        SoundBoard.shared.play(.save)
        Haptics.success()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isSaved = true
        }
    }

    func erase() {
        note = ""
        store.setNote("", sittingID: sittingID, ruleID: rule.id)
        SoundBoard.shared.play(.delete)
        withAnimation { isSaved = false }
    }
}
