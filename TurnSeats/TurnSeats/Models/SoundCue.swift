import Foundation

enum SoundCue: String, CaseIterable, Identifiable {
    case launch = "launch_chime"
    case tap
    case tab = "tab_switch"
    case seat = "seat_place"
    case lift = "seat_lift"
    case clear = "course_clear"
    case broken = "rule_broken"
    case won = "course_won"
    case star = "star_earned"
    case unlock = "book_unlock"
    case save
    case delete
    case page = "page_turn"
    case toggle
    case mark = "napkin_mark"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .launch: "Doors open"
        case .tap: "Soft tap"
        case .tab: "Room change"
        case .seat: "Guest seated"
        case .lift: "Guest lifted"
        case .clear: "Table cleared"
        case .broken: "Rule broken"
        case .won: "Sitting won"
        case .star: "Star earned"
        case .unlock: "Book unsealed"
        case .save: "Saved"
        case .delete: "Removed"
        case .page: "Page turn"
        case .toggle: "Switch"
        case .mark: "Napkin mark"
        }
    }

    var detail: String {
        switch self {
        case .launch: "Plays while the table is being set"
        case .tap: "Light touch on cards and chips"
        case .tab: "Moving between rooms of the house"
        case .seat: "A guest takes a chair"
        case .lift: "The last guest stands up again"
        case .clear: "Everyone leaves the table"
        case .broken: "A seating rule was not kept"
        case .won: "Every chair filled and every rule kept"
        case .star: "A new best for the sitting"
        case .unlock: "A sealed book opens"
        case .save: "Cards, notes and sittings stored"
        case .delete: "Something taken off the table"
        case .page: "Onboarding pages and sheets"
        case .toggle: "Switches in the hall"
        case .mark: "A ghost monogram on a chair"
        }
    }
}
