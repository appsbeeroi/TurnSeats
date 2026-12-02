import Foundation

struct SeatSnapshot: Codable, Hashable {
    var name: String
    var monogram: String
    var seal: SealTint
}

struct KeptNight: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var sittingID: String
    var sittingTitle: String
    var bookID: String
    var bookTitle: String
    var seatCount: Int
    var seats: [SeatSnapshot]
    var rules: [String]
    var toast: String
    var note: String
    var moves: Int
    var attempts: Int
    var stars: Int
    var date: Date
    var isPinned: Bool

    var isHouse: Bool {
        sittingID.hasPrefix(Sitting.housePrefix)
    }
}

struct PaperSlip: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var text: String
    var tint: SealTint
    var date: Date
}

struct LedgerState: Codable {
    var nights: [KeptNight] = []
    var slips: [PaperSlip] = []
}

struct CardsState: Codable {
    var guests: [Guest] = []
    var remarks: [PairRemark] = []
}
