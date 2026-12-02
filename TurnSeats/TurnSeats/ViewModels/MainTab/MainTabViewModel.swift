import SwiftUI

@Observable
final class MainTabViewModel {
    private let router = TabRouter.shared

    let tabs = AppTab.allCases

    var selected: AppTab {
        router.selected
    }

    var movesForward: Bool {
        router.movesForward
    }

    var isBarHidden: Bool {
        router.isBarHidden
    }

    var alert: AlertContent? {
        router.alert
    }

    func select(_ tab: AppTab) {
        guard tab != router.selected else { return }
        SoundBoard.shared.play(.tab)
        Haptics.select()
        router.open(tab)
    }

    func dismissAlert() {
        router.dismissAlert()
    }
}
