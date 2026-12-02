import SwiftUI

struct SeatCardView: View {
    @State private var viewModel: SeatCardViewModel
    let onLift: () -> Void
    @Environment(\.dismiss) private var dismiss

    init(seat: Int, onLift: @escaping () -> Void) {
        _viewModel = State(initialValue: SeatCardViewModel(seat: seat))
        self.onLift = onLift
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: viewModel.isEnd ? "\(viewModel.seatLabel) · end of the table" : viewModel.seatLabel, title: "Seat card", tint: .gold) {
                dismiss()
            }
            content
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if let guest = viewModel.guest {
                    guestCard(guest)
                    neighborsCard
                    rulesCard
                    if viewModel.canLift {
                        Button(action: onLift) {
                            Label("Lift \(guest.firstName) back to the door", systemImage: "arrow.uturn.up")
                        }
                        .buttonStyle(LanternButtonStyle(tint: .gold, deep: Color.gold.opacity(0.75), ink: .nightDeep))
                    }
                } else {
                    EmptyStateView(illustration: .tableTop, title: "This chair is free", message: "The guest has already stood up.")
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
        .scrollIndicators(.hidden)
    }

    private func guestCard(_ guest: Guest) -> some View {
        HStack(alignment: .top, spacing: 16) {
            SealMonogram(letter: guest.initial, tint: guest.seal, size: 64)
            VStack(alignment: .leading, spacing: 6) {
                Text(guest.name)
                    .font(.display(24))
                    .foregroundStyle(Color.cream)
                    .fixedSize(horizontal: false, vertical: true)
                Text(guest.manner)
                    .font(.copy(15))
                    .foregroundStyle(Color.creamDim)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(18)
        .glassPanel(radius: 26, tint: .plumRaised, glow: guest.seal.color)
    }

    private var neighborsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "Neighbours", detail: viewModel.emptyNeighbors > 0 ? "\(viewModel.emptyNeighbors) chair free" : nil, tint: .frost)
            if viewModel.neighbors.isEmpty {
                Text("Nobody sits next to this chair yet.")
                    .font(.copy(15))
                    .foregroundStyle(Color.creamDim)
            } else {
                ForEach(viewModel.neighbors) { neighbor in
                    HStack(spacing: 12) {
                        SealMonogram(letter: neighbor.initial, tint: neighbor.seal, size: 32)
                        Text(neighbor.name)
                            .font(.label(16))
                            .foregroundStyle(Color.cream)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassPanel(radius: 24)
    }

    @ViewBuilder
    private var rulesCard: some View {
        if !viewModel.ruleLines.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionTitle(title: "Rules for this guest", tint: .gold)
                ForEach(Array(viewModel.ruleLines.enumerated()), id: \.offset) { _, line in
                    HStack(alignment: .top, spacing: 10) {
                        Circle()
                            .fill(line.1 == .kept ? Color.spruce : line.1 == .broken ? Color.berry : Color.goldSoft)
                            .frame(width: 8, height: 8)
                            .padding(.top, 6)
                        Text(line.0)
                            .font(.label(15))
                            .foregroundStyle(Color.cream)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassPanel(radius: 24)
        }
    }
}
