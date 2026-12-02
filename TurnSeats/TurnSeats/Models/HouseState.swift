import Foundation

enum ClothStyle: String, Codable, CaseIterable, Identifiable {
    case garland
    case candles
    case frost

    var id: String { rawValue }

    var title: String {
        switch self {
        case .garland: "Garland"
        case .candles: "Candlelight"
        case .frost: "Frost ribbon"
        }
    }

    var detail: String {
        switch self {
        case .garland: "A string of warm lights runs around the table edge"
        case .candles: "Striped candles stand along the runner"
        case .frost: "A cold blue ribbon with snowflakes on the corners"
        }
    }
}

struct HouseState: Codable {
    var houseName: String = ""
    var hostName: String = ""
    var midnightLine: String = "Everyone gets a chair before the clock strikes"
    var isOnboarded: Bool = false
    var pinnedBookID: String?
    var tonightBookID: String?
    var cloth: ClothStyle = .garland
    var isMuted: Bool = false
    var mutedCues: [String] = []
    var foldedSittingIDs: [String] = []
    var seenUnlockedBooks: [String] = []
}
