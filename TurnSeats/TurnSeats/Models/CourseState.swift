import Foundation

struct CourseState: Codable, Hashable {
    var sittingID: String
    var seats: [String?]
    var queueIndex: Int
    var moves: Int
    var attempt: Int
    var liftsThisAttempt: Int
    var placementOrder: [Int]
    var marks: [String: String]
    var isFinished: Bool

    init(sitting: Sitting) {
        sittingID = sitting.id
        seats = Array(repeating: nil, count: sitting.seatCount)
        queueIndex = 0
        moves = 0
        attempt = 1
        liftsThisAttempt = 0
        placementOrder = []
        marks = [:]
        isFinished = false
    }

    var seatedCount: Int {
        seats.compactMap { $0 }.count
    }

    var isOpen: Bool {
        !isFinished && (seatedCount > 0 || attempt > 1)
    }

    func mark(at seat: Int) -> String? {
        marks[String(seat)]
    }
}

enum CourseOutcome: Equatable {
    case won(stars: Int, previousStars: Int, unlockedBook: String?)
    case broken(ruleIDs: [String])
}

struct LevelRecord: Codable, Hashable {
    var stars: Int = 0
    var bestMoves: Int = 0
    var bestAttempts: Int = 0
    var wins: Int = 0
}

struct ProgressState: Codable {
    var records: [String: LevelRecord] = [:]
    var ruleNotes: [String: String] = [:]
    var course: CourseState?
    var currentSittingID: String?
}
