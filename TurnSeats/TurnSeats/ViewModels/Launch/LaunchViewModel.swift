import SwiftUI
import AppsFlyerLib

enum ToastLane: Equatable {
    case preparing
    case native
    case page
}

@Observable
final class LaunchViewModel {
    enum Stage: Equatable {
        case intro
        case onboarding
        case main
    }

    private let store = TableStore.shared
    private let router = TabRouter.shared
    @ObservationIgnored private var hasStarted = false
    @ObservationIgnored private var introDone = false
    @ObservationIgnored private var arrival: ToastArrival = .none

    let glass = ToastGlass()

    var stage: Stage = .intro
    private(set) var lane: ToastLane = .preparing
    private(set) var holding = false
    private(set) var progress: Double = 0
    var seatedCount = 0
    var litBulbs = 0
    var isTitleShown = false
    var isLineShown = false

    let layout = TableLayout(seatCount: 8)
    let bulbCount = 9

    var greeting: String {
        let name = store.house.houseName
        return name.isEmpty ? NapkinTuning.tagline : "\(name) is setting the table"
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

    init() {
        glass.onClose = { [weak self] in
            self?.closePage()
        }
        if let kept = ToastKeep.kept {
            arrival = .page(kept)
            glass.open(kept)
            lane = .page
        }
    }

    func begin() async {
        guard !hasStarted else { return }
        hasStarted = true
        if case .page = lane {
            await wakeOnly()
            return
        }
        holding = true
        start()
        Task { await depart() }
        Task { await runMeter() }
    }

    private func start() {
        SoundBoard.shared.play(.launch)
        withAnimation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.15)) {
            isTitleShown = true
        }
        Task { @MainActor in
            for index in 0..<max(layout.seatCount, bulbCount) {
                try? await Task.sleep(for: .milliseconds(230))
                guard stage == .intro, !introDone else { return }
                withAnimation(.spring(response: 0.45, dampingFraction: 0.6)) {
                    if index < layout.seatCount { seatedCount = index + 1 }
                    litBulbs = min(bulbCount, index + 1)
                }
                if index == 2 {
                    withAnimation(.easeOut(duration: 0.5)) { isLineShown = true }
                }
            }
            try? await Task.sleep(for: .milliseconds(650))
            introDone = true
        }
    }

    func skip() {
        guard !introDone else { return }
        introDone = true
        withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
            seatedCount = layout.seatCount
            litBulbs = bulbCount
            isLineShown = true
        }
    }

    func finishOnboarding() {
        withAnimation(.easeInOut(duration: 0.7)) {
            stage = .main
        }
    }

    private func depart() async {
        let mark = await ToastConsent.mark()
        ring()
        if let kept = ToastKeep.kept {
            accept(kept)
            return
        }
        let watch = Task { [weak self] in
            try? await Task.sleep(for: .seconds(20))
            guard !Task.isCancelled else { return }
            self?.giveUp()
        }
        let found = await ToastSounding.listen(mark)
        watch.cancel()
        if let found {
            accept(found)
        } else {
            giveUp()
        }
    }

    private func wakeOnly() async {
        _ = await ToastConsent.mark()
        ring()
    }

    private func ring() {
        let guest = AppsFlyerLib.shared().getAppsFlyerUID()
        ToastBell.bind(guest)
        ToastBell.ask()
    }

    private func accept(_ page: URL) {
        guard case .none = arrival else { return }
        arrival = .page(page)
        ToastKeep.keep(page)
        glass.open(page)
        lane = .page
    }

    private func giveUp() {
        guard case .none = arrival else { return }
        arrival = .native
    }

    private func runMeter() async {
        let began = Date()
        var lastTick = began
        while true {
            try? await Task.sleep(for: .milliseconds(33))
            if Task.isCancelled { return }
            let now = Date()
            let step = now.timeIntervalSince(lastTick)
            lastTick = now
            if destinationReady && introDone {
                progress += (1 - progress) * min(1, step / 0.45)
                if progress >= 0.997 {
                    progress = 1
                    reveal()
                    return
                }
            } else {
                let elapsed = now.timeIntervalSince(began)
                let aimed = 0.92 * (1 - exp(-elapsed / 7))
                if aimed > progress { progress = aimed }
            }
        }
    }

    private var destinationReady: Bool {
        switch arrival {
        case .none: false
        case .native: true
        case .page: glass.settled || glass.failed
        }
    }

    private func reveal() {
        if case .page = arrival {
            withAnimation(.easeInOut(duration: 0.5)) {
                holding = false
            }
            return
        }
        openNative()
    }

    private func closePage() {
        ToastKeep.release()
        openNative()
    }

    private func openNative() {
        if store.openCourse != nil {
            router.selected = .round
        }
        withAnimation(.easeInOut(duration: 0.75)) {
            stage = store.house.isOnboarded ? .main : .onboarding
            lane = .native
            holding = false
        }
    }
}

private enum ToastArrival: Equatable {
    case none
    case native
    case page(URL)
}
