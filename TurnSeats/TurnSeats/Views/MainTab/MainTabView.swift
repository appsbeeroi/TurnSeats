import SwiftUI

struct MainTabView: View {
    @State private var viewModel = MainTabViewModel()

    var body: some View {
        ZStack {
            screen
                .id(viewModel.selected)
                .transition(PlaceCardTurn.transition(forward: viewModel.movesForward))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !viewModel.isBarHidden {
                FestiveTabBar(tabs: viewModel.tabs, selected: viewModel.selected, onSelect: viewModel.select)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: viewModel.isBarHidden)
        .screenBackground(.backgroundMain)
        .overlay {
            if let alert = viewModel.alert {
                FestiveAlertCard(content: alert, onDismiss: viewModel.dismissAlert)
                    .id(alert.id)
                    .transition(.opacity)
            }
        }
    }

    @ViewBuilder
    private var screen: some View {
        switch viewModel.selected {
        case .round:
            RoundView()
        case .books:
            BooksView()
        case .cards:
            CardsView()
        case .ledger:
            LedgerView()
        case .hall:
            HallView()
        }
    }
}
