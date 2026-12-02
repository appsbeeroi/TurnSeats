import SwiftUI

struct CompareView: View {
    @State private var viewModel: CompareViewModel
    @Environment(\.dismiss) private var dismiss

    init(nightID: UUID) {
        _viewModel = State(initialValue: CompareViewModel(nightID: nightID))
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: "Side by side", title: "Compare nights", tint: .frost) {
                dismiss()
            }
            content
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                picker
                if let night = viewModel.night, let other = viewModel.other {
                    HStack(alignment: .top, spacing: 12) {
                        column(night)
                        column(other)
                    }
                    verdict(night, other)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
        .scrollIndicators(.hidden)
    }

    private var picker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Set beside")
                .eyebrow(.frost)
            ChipFlow {
                ForEach(viewModel.candidates) { night in
                    ChipButton(title: night.sittingTitle, isOn: viewModel.otherID == night.id, tint: .frost) {
                        viewModel.select(night)
                    }
                }
            }
        }
    }

    private func column(_ night: KeptNight) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(night.sittingTitle)
                .font(.face(.display, 17, relativeTo: .headline))
                .foregroundStyle(Color.cream)
                .fixedSize(horizontal: false, vertical: true)
            StarRow(filled: night.stars, size: 15)
            TableBoard(layout: TableLayout(seatCount: night.seatCount), seats: viewModel.seats(for: night), cloth: .frost, scale: 0.42, showsNames: false, showsEndLabels: false)
                .frame(maxWidth: .infinity)
            Text("\(night.moves) moves")
                .font(.label(13))
                .foregroundStyle(Color.goldSoft)
            Text("Attempt \(night.attempts)")
                .font(.label(13))
                .foregroundStyle(Color.creamDim)
            Button(night.isPinned ? "On the mantel" : "Remember this one") {
                viewModel.remember(night)
            }
            .buttonStyle(FrostButtonStyle(tint: night.isPinned ? .gold : .frost, compact: true))
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .glassPanel(radius: 22, tint: .plum)
    }

    private func verdict(_ night: KeptNight, _ other: KeptNight) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.verdict)
                .font(.label(16))
                .foregroundStyle(Color.cream)
                .fixedSize(horizontal: false, vertical: true)
            Text("\(viewModel.sameSeats(night, other)) of \(night.seatCount) chairs hold the same guest in both nights.")
                .font(.copy(14))
                .foregroundStyle(Color.creamDim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassPanel(radius: 22, tint: .plumRaised, glow: .frost)
    }
}
