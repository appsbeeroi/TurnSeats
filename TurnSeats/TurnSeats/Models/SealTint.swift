import SwiftUI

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
