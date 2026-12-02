import SwiftUI

enum AppTab: Int, CaseIterable, Identifiable {
    case round
    case books
    case cards
    case ledger
    case hall

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .round: "Round"
        case .books: "Books"
        case .cards: "Cards"
        case .ledger: "Ledger"
        case .hall: "Hall"
        }
    }

    var icon: ImageResource {
        switch self {
        case .round: .tabRound
        case .books: .tabBooks
        case .cards: .tabCards
        case .ledger: .tabLedger
        case .hall: .tabHall
        }
    }

    var activeIcon: ImageResource {
        switch self {
        case .round: .tabRoundFill
        case .books: .tabBooksFill
        case .cards: .tabCardsFill
        case .ledger: .tabLedgerFill
        case .hall: .tabHallFill
        }
    }

    var tint: Color {
        switch self {
        case .round: .candy
        case .books: .gold
        case .cards: .frost
        case .ledger: .lilac
        case .hall: .spruce
        }
    }
}
