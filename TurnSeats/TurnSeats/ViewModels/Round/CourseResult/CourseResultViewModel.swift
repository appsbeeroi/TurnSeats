import SwiftUI

@Observable
final class CourseResultViewModel {
    let outcome: CourseOutcome
    let sittingTitle: String
    let moves: Int
    let attempt: Int
    let brokenPhrases: [String]
    let hasNext: Bool

    var toast = ""
    var revealedStars = 0

    init(outcome: CourseOutcome, sittingTitle: String, moves: Int, attempt: Int, brokenPhrases: [String], hasNext: Bool) {
        self.outcome = outcome
        self.sittingTitle = sittingTitle
        self.moves = moves
        self.attempt = attempt
        self.brokenPhrases = brokenPhrases
        self.hasNext = hasNext
    }

    var isWin: Bool {
        if case .won = outcome { return true }
        return false
    }

    var stars: Int {
        if case .won(let stars, _, _) = outcome { return stars }
        return 0
    }

    var isNewBest: Bool {
        if case .won(let stars, let previous, _) = outcome { return stars > previous }
        return false
    }

    var unlockedBook: String? {
        if case .won(_, _, let book) = outcome { return book }
        return nil
    }

    var title: String {
        isWin ? "Everyone is seated" : "A rule slipped"
    }

    var message: String {
        if isWin {
            let tries = attempt == 1 ? "first attempt" : "attempt \(attempt)"
            return "\(sittingTitle) won on the \(tries) in \(moves) moves."
        }
        let count = brokenPhrases.count
        return count == 1 ? "One rule was not kept at this table." : "\(count) rules were not kept at this table."
    }

    var starHint: String {
        switch stars {
        case 3: "Three stars: first attempt, no guest lifted."
        case 2: "Two stars. Win on the first attempt without lifting anyone for three."
        default: "One star. Fewer attempts bring brighter stars."
        }
    }

    func reveal() {
        guard isWin else { return }
        Task { @MainActor in
            for index in 0..<stars {
                try? await Task.sleep(for: .milliseconds(260))
                withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                    revealedStars = index + 1
                }
                Haptics.tap()
            }
        }
    }
}
