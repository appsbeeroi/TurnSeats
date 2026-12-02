import SwiftUI

struct SittingBriefView: View {
    @State private var viewModel: SittingBriefViewModel
    let onSeated: () -> Void
    @Environment(\.dismiss) private var dismiss

    init(sittingID: String, onSeated: @escaping () -> Void) {
        _viewModel = State(initialValue: SittingBriefViewModel(sittingID: sittingID))
        self.onSeated = onSeated
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: viewModel.eyebrow, title: viewModel.title, tint: .gold) {
                dismiss()
            }
            content
            seatButton
        }
        .festiveAlert($viewModel.alert)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                tablePreview
                arrivalCard
                rulesCard
                recordCard
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
    }

    private var tablePreview: some View {
        HStack(alignment: .center, spacing: 16) {
            TableBoard(layout: viewModel.layout, seats: viewModel.previewSeats, cloth: .garland, scale: 0.5, showsNames: false, showsEndLabels: false)
            VStack(alignment: .leading, spacing: 6) {
                Text("\(viewModel.layout.seatCount) chairs")
                    .font(.display(26))
                    .foregroundStyle(Color.cream)
                Text("Head and Foot are the two ends. Everyone else sits along the long sides.")
                    .font(.copy(14))
                    .foregroundStyle(Color.creamDim)
                    .fixedSize(horizontal: false, vertical: true)
                StarRow(filled: viewModel.record.stars, size: 20)
                    .padding(.top, 4)
            }
        }
        .padding(16)
        .glassPanel(radius: 26, tint: .plumRaised)
    }

    private var arrivalCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "At the door, in order", tint: .candy)
            VStack(spacing: 8) {
                ForEach(Array(viewModel.arrival.enumerated()), id: \.element.id) { index, guest in
                    HStack(spacing: 12) {
                        Text("\(index + 1)")
                            .font(.face(.display, 15, relativeTo: .subheadline))
                            .foregroundStyle(Color.muted)
                            .frame(width: 22)
                        SealMonogram(letter: guest.initial, tint: guest.seal, size: 30)
                        Text(guest.name)
                            .font(.label(15))
                            .foregroundStyle(Color.cream)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                }
            }
        }
        .padding(16)
        .glassPanel(radius: 24)
    }

    private var rulesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "The book asks", tint: .gold)
            ForEach(viewModel.rules, id: \.self) { rule in
                HStack(alignment: .top, spacing: 10) {
                    Image(.starGold)
                        .resizable()
                        .frame(width: 14, height: 14)
                        .padding(.top, 3)
                    Text(rule)
                        .font(.label(15))
                        .foregroundStyle(Color.cream)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassPanel(radius: 24)
    }

    private var recordCard: some View {
        HStack(spacing: 12) {
            Image(.bell)
                .resizable()
                .scaledToFit()
                .frame(width: 34)
            Text(viewModel.recordLine)
                .font(.copy(14))
                .foregroundStyle(Color.creamDim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassPanel(radius: 22, tint: .plum)
    }

    private var seatButton: some View {
        Button(viewModel.seatTitle) {
            viewModel.requestSeat(onSeated: onSeated)
        }
        .buttonStyle(LanternButtonStyle())
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}
