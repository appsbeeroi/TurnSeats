import Foundation

struct Sitting: Codable, Identifiable, Hashable {
    var id: String
    var title: String
    var seatCount: Int
    var arrival: [String]
    var rules: [SeatRule]

    var isHouse: Bool {
        id.hasPrefix(Sitting.housePrefix)
    }

    static let housePrefix = "house-sitting-"

    static func blank() -> Sitting {
        Sitting(id: housePrefix + UUID().uuidString, title: "", seatCount: 6, arrival: [], rules: [])
    }
}

struct Book: Codable, Identifiable, Hashable {
    var id: String
    var title: String
    var subtitle: String
    var ribbon: SealTint
    var sittings: [Sitting]
}

struct SittingCatalog: Codable {
    var guests: [Guest]
    var books: [Book]

    static let empty = SittingCatalog(guests: [], books: [])
}

struct PairRemark: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var first: String
    var second: String
    var kind: RuleKind
    var reason: String
}
