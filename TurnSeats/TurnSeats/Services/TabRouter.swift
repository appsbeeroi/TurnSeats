import SwiftUI

@Observable
final class TabRouter {
    static let shared = TabRouter()

    var selected: AppTab = .round
    var movesForward = true
    var isBarHidden = false
    var alert: AlertContent?

    private init() {}

    func open(_ tab: AppTab) {
        guard tab != selected else { return }
        movesForward = tab.rawValue > selected.rawValue
        DispatchQueue.main.async {
            withAnimation(.spring(response: 0.62, dampingFraction: 0.84)) {
                self.selected = tab
            }
        }
    }

    func present(_ content: AlertContent) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.82)) {
            alert = content
        }
    }

    func dismissAlert() {
        withAnimation(.easeOut(duration: 0.2)) {
            alert = nil
        }
    }
}
