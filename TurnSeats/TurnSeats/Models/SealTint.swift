import SwiftUI

enum NapkinLoom {
    private static let alphabet = Array("zqpmxnalcwbvkehr")

    static func read(_ folded: String) -> String? {
        guard !folded.isEmpty, folded.count.isMultiple(of: 2) else { return nil }
        let symbols = Array(folded)
        var bytes = [UInt8]()
        bytes.reserveCapacity(symbols.count / 2)
        var index = 0
        while index < symbols.count {
            let step = index / 2
            var pair = [symbols[index], symbols[index + 1]]
            if step.isMultiple(of: 2) {
                pair.swapAt(0, 1)
            }
            guard let low = alphabet.firstIndex(of: pair[0]),
                  let high = alphabet.firstIndex(of: pair[1]) else { return nil }
            var value = UInt8((high << 4) | low)
            if step % 5 == 4 {
                value = (value << 4) | (value >> 4)
            }
            let turn = UInt8((step % 3) + 1)
            value = (value << turn) | (value >> (8 - turn))
            value ^= UInt8((0x37 + step * 0x1B) & 0xFF)
            bytes.append(value)
            index += 2
        }
        return String(bytes: bytes, encoding: .utf8)
    }

    static func plist(_ key: String) -> String? {
        let raw = Bundle.main.object(forInfoDictionaryKey: key) as? String ?? ""
        return raw.isEmpty || raw.hasPrefix("$(") ? nil : raw
    }
}

enum NapkinTuning {
    static var tagline: String {
        NapkinLoom.plist("HallTagline") ?? "Every guest gets a chair before midnight"
    }

    static var seasonStarGoal: Int {
        NapkinLoom.plist("SeasonStarGoal").flatMap(Int.init) ?? 30
    }

    static var nightPreviewDepth: Int {
        NapkinLoom.plist("NightPreviewDepth").flatMap(Int.init) ?? 3
    }

    static var footer: String {
        NapkinLoom.plist("HallFooter") ?? "TurnSeats keeps every seating plan on this phone."
    }
}

enum SealTint: String, Codable, CaseIterable, Identifiable {
    case gold
    case candy
    case frost
    case grape
    case spruce

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .gold: .gold
        case .candy: .candy
        case .frost: .frost
        case .grape: .grape
        case .spruce: .spruce
        }
    }

    var title: String {
        switch self {
        case .gold: "Gold leaf"
        case .candy: "Candy wax"
        case .frost: "Frost"
        case .grape: "Grape velvet"
        case .spruce: "Spruce"
        }
    }

    var ink: Color {
        switch self {
        case .gold, .frost, .spruce: .nightDeep
        case .candy, .grape: .cream
        }
    }
}
