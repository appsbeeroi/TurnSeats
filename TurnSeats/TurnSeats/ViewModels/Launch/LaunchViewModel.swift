import SwiftUI

@Observable
final class LaunchViewModel {
    enum Stage: Equatable {
        case intro
        case onboarding
        case main
    }

    private let store = TableStore.shared
    private let router = TabRouter.shared
    private var hasStarted = false

    var stage: Stage = .intro
    var seatedCount = 0
    var litBulbs = 0
    var isTitleShown = false
    var isLineShown = false

    let layout = TableLayout(seatCount: 8)
    let bulbCount = 9

    var greeting: String {
        let name = store.house.houseName
        return name.isEmpty ? "A table for the last night of the year" : "\(name) is setting the table"
    }

    var openCourseLine: String? {
        guard let course = store.openCourse, let sitting = store.sitting(course.sittingID) else { return nil }
        let seated = course.seatedCount
        return "A course is still open: \(sitting.title), \(seated) of \(sitting.seatCount) seated, attempt \(course.attempt)"
    }

    var seatItems: [TableSeatItem] {
        let guests = Array(store.catalog.guests.prefix(layout.seatCount))
        return (0..<layout.seatCount).map { index in
            guard index < seatedCount, index < guests.count else {
                return TableSeatItem(id: index)
            }
            let guest = guests[index]
            return TableSeatItem(id: index, letter: guest.initial, name: nil, seal: guest.seal)
        }
    }

    func start() {
        guard !hasStarted else { return }
        hasStarted = true
        SoundBoard.shared.play(.launch)
        withAnimation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.15)) {
            isTitleShown = true
        }
        Task { @MainActor in
            for index in 0..<max(layout.seatCount, bulbCount) {
                try? await Task.sleep(for: .milliseconds(230))
                guard stage == .intro else { return }
                withAnimation(.spring(response: 0.45, dampingFraction: 0.6)) {
                    if index < layout.seatCount { seatedCount = index + 1 }
                    litBulbs = min(bulbCount, index + 1)
                }
                if index == 2 {
                    withAnimation(.easeOut(duration: 0.5)) { isLineShown = true }
                }
            }
            try? await Task.sleep(for: .milliseconds(650))
            finish()
        }
    }

    func skip() {
        finish()
    }

    func finishOnboarding() {
        withAnimation(.easeInOut(duration: 0.7)) {
            stage = .main
        }
    }

    private func finish() {
        guard stage == .intro else { return }
        if store.openCourse != nil {
            router.selected = .round
        }
        withAnimation(.easeInOut(duration: 0.75)) {
            stage = store.house.isOnboarded ? .main : .onboarding
        }
    }
}
