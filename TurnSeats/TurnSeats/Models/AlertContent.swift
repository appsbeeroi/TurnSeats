import Foundation

struct AlertAction {
    enum Role {
        case primary
        case destructive
        case quiet
    }

    var title: String
    var role: Role
    var handler: () -> Void

    static func primary(_ title: String, handler: @escaping () -> Void = {}) -> AlertAction {
        AlertAction(title: title, role: .primary, handler: handler)
    }

    static func destructive(_ title: String, handler: @escaping () -> Void = {}) -> AlertAction {
        AlertAction(title: title, role: .destructive, handler: handler)
    }

    static func quiet(_ title: String, handler: @escaping () -> Void = {}) -> AlertAction {
        AlertAction(title: title, role: .quiet, handler: handler)
    }
}

struct AlertContent: Identifiable {
    enum Mood {
        case festive
        case warning
        case sealed
    }

    let id = UUID()
    var title: String
    var message: String
    var mood: Mood = .festive
    var actions: [AlertAction]
}
