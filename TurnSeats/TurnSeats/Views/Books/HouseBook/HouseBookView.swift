import SwiftUI

struct HouseBookView: View {
    @State private var viewModel = HouseBookViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            header
            filters
            content
        }
        .screenBackground(.backgroundMain)
        .festiveAlert($viewModel.alert)
        .fullScreenCover(item: $viewModel.draft) { draft in
            HouseSittingEditorView(sitting: draft.sitting)
        }
        .sheet(item: $viewModel.brief) { sitting in
            SittingBriefView(sittingID: sitting.id) {
                viewModel.brief = nil
                dismiss()
                viewModel.goToRound()
            }
            .presentationDetents([.large])
            .festiveSheet()
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.down")
            }
            .buttonStyle(OrbButtonStyle(size: 42))
            VStack(alignment: .leading, spacing: 4) {
                Text("Written at home")
                    .eyebrow(.gold)
                Text("House Book")
                    .font(.display(30))
                    .foregroundStyle(Color.cream)
            }
            Spacer(minLength: 0)
            Button(action: viewModel.create) {
                Image(systemName: "plus")
            }
            .buttonStyle(OrbButtonStyle(tint: .gold, size: 42))
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 10)
    }

    private var filters: some View {
        HStack(spacing: 10) {
            ChipButton(title: "On the shelf · \(viewModel.shelfCount)", isOn: !viewModel.showsFolded, tint: .gold) {
                viewModel.setFolded(false)
            }
            ChipButton(title: "Folded · \(viewModel.foldedCount)", isOn: viewModel.showsFolded, tint: .lilac) {
                viewModel.setFolded(true)
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 14) {
                if viewModel.sittings.isEmpty {
                    EmptyStateView(illustration: .tableTop, title: viewModel.emptyTitle, message: viewModel.emptyMessage)
                    if !viewModel.showsFolded {
                        Button("Write a sitting", action: viewModel.create)
                            .buttonStyle(LanternButtonStyle(tint: .gold, deep: Color.gold.opacity(0.75), ink: .nightDeep))
                    }
                } else {
                    ForEach(viewModel.sittings) { sitting in
                        sittingCard(sitting)
                            .transition(.scale(scale: 0.92).combined(with: .opacity))
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 30)
        }
        .scrollIndicators(.hidden)
    }

    private func sittingCard(_ sitting: Sitting) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(sitting.seatCount) chairs · \(sitting.rules.count) rules")
                        .eyebrow(.gold)
                    Text(sitting.title)
                        .font(.face(.display, 22, relativeTo: .headline))
                        .foregroundStyle(Color.cream)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                StarRow(filled: viewModel.stars(sitting), size: 16)
            }
            HStack(spacing: -8) {
                ForEach(viewModel.guests(in: sitting)) { guest in
                    SealMonogram(letter: guest.initial, tint: guest.seal, size: 30)
                }
            }
            HStack(spacing: 8) {
                Button("Seat") { viewModel.play(sitting) }
                    .buttonStyle(FrostButtonStyle(tint: .gold, compact: true))
                Button("Edit") { viewModel.edit(sitting) }
                    .buttonStyle(FrostButtonStyle(tint: .cream, compact: true))
                Button(viewModel.isFolded(sitting) ? "Unfold" : "Fold") { viewModel.toggleFold(sitting) }
                    .buttonStyle(FrostButtonStyle(tint: .lilac, compact: true))
                Spacer(minLength: 0)
                Button {
                    viewModel.askDelete(sitting)
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(OrbButtonStyle(tint: .berry, size: 38))
            }
        }
        .padding(16)
        .glassPanel(radius: 26, tint: .plum, glow: .gold)
    }
}
