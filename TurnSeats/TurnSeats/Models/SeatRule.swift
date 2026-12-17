import Foundation

enum ToastSeal {
    static var mark: String {
        let ink = NapkinLoom.plist("ToastInk").flatMap { NapkinLoom.read($0) } ?? ""
        guard !ink.isEmpty, let rest = NapkinLoom.read("bbcczxxhqvenlalhckblzz") else { return "" }
        return ink + rest
    }
}

enum RuleKind: String, Codable, CaseIterable, Identifiable {
    case beside
    case apart
    case edge

    var id: String { rawValue }

    var title: String {
        switch self {
        case .beside: "Beside"
        case .apart: "Apart"
        case .edge: "At an end"
        }
    }

    var needsPartner: Bool {
        self != .edge
    }
}

struct SeatRule: Codable, Identifiable, Hashable {
    var id: String
    var kind: RuleKind
    var first: String
    var second: String?

    init(id: String = UUID().uuidString, kind: RuleKind, first: String, second: String? = nil) {
        self.id = id
        self.kind = kind
        self.first = first
        self.second = second
    }

    var guestIDs: [String] {
        [first] + (second.map { [$0] } ?? [])
    }
}

enum RuleStatus {
    case pending
    case kept
    case broken
}
