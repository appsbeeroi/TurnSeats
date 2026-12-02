import Foundation

struct Guest: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var manner: String
    var monogram: String
    var seal: SealTint
    var isHouse: Bool
    var speaksFirst: Bool
    var isHost: Bool

    init(
        id: String = "house-\(UUID().uuidString)",
        name: String,
        manner: String,
        monogram: String,
        seal: SealTint,
        isHouse: Bool = true,
        speaksFirst: Bool = false,
        isHost: Bool = false
    ) {
        self.id = id
        self.name = name
        self.manner = manner
        self.monogram = monogram
        self.seal = seal
        self.isHouse = isHouse
        self.speaksFirst = speaksFirst
        self.isHost = isHost
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        manner = try container.decode(String.self, forKey: .manner)
        monogram = try container.decode(String.self, forKey: .monogram)
        seal = try container.decode(SealTint.self, forKey: .seal)
        isHouse = try container.decodeIfPresent(Bool.self, forKey: .isHouse) ?? false
        speaksFirst = try container.decodeIfPresent(Bool.self, forKey: .speaksFirst) ?? false
        isHost = try container.decodeIfPresent(Bool.self, forKey: .isHost) ?? false
    }

    var firstName: String {
        name.split(separator: " ").first.map(String.init) ?? name
    }

    var initial: String {
        let trimmed = monogram.trimmingCharacters(in: .whitespaces)
        if let first = trimmed.first {
            return String(first).uppercased()
        }
        return name.first.map { String($0).uppercased() } ?? "?"
    }
}
