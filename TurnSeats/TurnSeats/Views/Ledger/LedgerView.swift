import SwiftUI

struct LedgerView: View {
    @State private var viewModel = LedgerViewModel()

    var body: some View {
        VStack(spacing: 0) {
            header
            content
        }
        .sheet(item: $viewModel.nightSelection) { selection in
            KeptNightView(nightID: selection.id)
                .presentationDetents([.large])
                .festiveSheet()
        }
        .sheet(item: $viewModel.slipDraft) { draft in
            SlipEditorView(slip: draft.slip)
                .presentationDetents([.medium, .large])
                .festiveSheet()
        }
    }

    private var header: some View {
        ScreenHeader(eyebrow: "Nights to remember", title: "Ledger", subtitle: viewModel.subtitle, tint: .lilac) {
            Button(action: viewModel.addSlip) {
                Image(systemName: "square.and.pencil")
            }
            .buttonStyle(OrbButtonStyle(tint: .lilac, size: 44))
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                mantel
                filters
                entries
            }
            .padding(.top, 4)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
    }

    @ViewBuilder
    private var mantel: some View {
        if !viewModel.pinned.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionTitle(title: "On the mantel", detail: "\(viewModel.pinned.count) of \(TableStore.pinLimit)", tint: .gold)
                    .padding(.horizontal, 20)
                ScrollView(.horizontal) {
                    HStack(spacing: 14) {
                        ForEach(viewModel.pinned) { night in
                            mantelCard(night)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 6)
                }
                .scrollIndicators(.hidden)
                .scrollClipDisabled()
            }
        }
    }

    private func mantelCard(_ night: KeptNight) -> some View {
        Button {
            viewModel.open(night)
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    StarRow(filled: night.stars, size: 18)
                    Spacer()
                    Image(systemName: "pin.fill")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color.gold)
                }
                Text(night.sittingTitle)
                    .font(.face(.display, 20, relativeTo: .headline))
                    .foregroundStyle(Color.cream)
                    .fixedSize(horizontal: false, vertical: true)
                if !night.toast.isEmpty {
                    Text("“\(night.toast)”")
                        .font(.face(.displayRegular, 15, relativeTo: .body))
                        .italic()
                        .foregroundStyle(Color.goldSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Text(viewModel.dateLine(night.date))
                    .font(.copy(12))
                    .foregroundStyle(Color.creamDim)
            }
            .padding(16)
            .frame(width: 230, alignment: .topLeading)
            .frame(minHeight: 170, alignment: .topLeading)
            .glassPanel(radius: 26, tint: .plumRaised, glow: .gold)
        }
        .buttonStyle(PressableStyle())
    }

    private var filters: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ForEach(LedgerViewModel.Filter.allCases) { filter in
                    ChipButton(title: filter.title, isOn: viewModel.filter == filter, tint: .lilac) {
                        viewModel.setFilter(filter)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 4)
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }

    @ViewBuilder
    private var entries: some View {
        if viewModel.entries.isEmpty {
            VStack(spacing: 12) {
                EmptyStateView(illustration: .emptyLedger, title: viewModel.emptyTitle, message: viewModel.emptyMessage)
                if viewModel.filter == .all {
                    Button("Write a paper slip", action: viewModel.addSlip)
                        .buttonStyle(FrostButtonStyle(tint: .lilac))
                        .padding(.horizontal, 20)
                }
            }
        } else {
            VStack(spacing: 12) {
                ForEach(viewModel.entries) { entry in
                    switch entry {
                    case .night(let night):
                        nightRow(night)
                    case .slip(let slip):
                        slipRow(slip)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private func nightRow(_ night: KeptNight) -> some View {
        Button {
            viewModel.open(night)
        } label: {
            HStack(spacing: 0) {
                VStack(spacing: 6) {
                    Text("\(night.stars)")
                        .font(.display(30))
                        .foregroundStyle(Color.gold)
                    Image(.starGold)
                        .resizable()
                        .frame(width: 18, height: 18)
                }
                .frame(width: 70)
                .frame(maxHeight: .infinity)
                .background(Color.gold.opacity(0.1))
                notches
                VStack(alignment: .leading, spacing: 6) {
                    Text(night.bookTitle)
                        .eyebrow(night.isHouse ? .gold : .lilac)
                    Text(night.sittingTitle)
                        .font(.face(.display, 19, relativeTo: .headline))
                        .foregroundStyle(Color.cream)
                        .fixedSize(horizontal: false, vertical: true)
                    if !night.toast.isEmpty {
                        Text("“\(night.toast)”")
                            .font(.copy(14))
                            .italic()
                            .foregroundStyle(Color.goldSoft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text("\(night.moves) moves · attempt \(night.attempts) · \(viewModel.dateLine(night.date))")
                        .font(.copy(12))
                        .foregroundStyle(Color.creamDim)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(14)
                Spacer(minLength: 0)
            }
            .fixedSize(horizontal: false, vertical: true)
            .background(Color.plum.opacity(0.85))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(night.isPinned ? Color.gold.opacity(0.6) : Color.cream.opacity(0.1), lineWidth: 1)
            }
        }
        .buttonStyle(PressableStyle())
    }

    private var notches: some View {
        VStack(spacing: 5) {
            ForEach(0..<9, id: \.self) { _ in
                Circle()
                    .fill(Color.nightDeep.opacity(0.7))
                    .frame(width: 6, height: 6)
            }
        }
        .frame(width: 10)
        .frame(maxHeight: .infinity)
        .clipped()
    }

    private func slipRow(_ slip: PaperSlip) -> some View {
        Button {
            viewModel.open(slip)
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Rectangle()
                    .fill(slip.tint.color)
                    .frame(width: 4)
                VStack(alignment: .leading, spacing: 6) {
                    Text("Paper slip")
                        .eyebrow(slip.tint.color)
                    Text(slip.text)
                        .font(.face(.displayMedium, 16, relativeTo: .body))
                        .foregroundStyle(Color.nightDeep)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(viewModel.dateLine(slip.date))
                        .font(.copy(12))
                        .foregroundStyle(Color.plum.opacity(0.6))
                }
                .padding(.vertical, 14)
                Spacer(minLength: 0)
            }
            .padding(.trailing, 14)
            .background(Color.cream.opacity(0.95))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .rotationEffect(.degrees(-0.8))
            .shadow(color: Color.nightDeep.opacity(0.4), radius: 10, y: 6)
        }
        .buttonStyle(PressableStyle())
    }
}
