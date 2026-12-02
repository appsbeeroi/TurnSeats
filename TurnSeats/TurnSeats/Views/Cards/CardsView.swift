import SwiftUI

struct CardsView: View {
    @State private var viewModel = CardsViewModel()

    var body: some View {
        VStack(spacing: 0) {
            header
            controls
            content
        }
        .sheet(item: $viewModel.guestDraft) { draft in
            CardEditorView(guest: draft.guest)
                .presentationDetents([.large])
                .festiveSheet()
        }
        .sheet(item: $viewModel.remarkDraft) { draft in
            PairRemarkView(remark: draft.remark)
                .presentationDetents([.large])
                .festiveSheet()
        }
    }

    private var header: some View {
        ScreenHeader(eyebrow: "Folded and written", title: "Place cards", subtitle: viewModel.subtitle, tint: .frost) {
            Button(action: viewModel.addGuest) {
                Image(systemName: "plus")
            }
            .buttonStyle(OrbButtonStyle(tint: .frost, size: 44))
        }
    }

    private var controls: some View {
        VStack(spacing: 12) {
            searchField
            HStack(spacing: 10) {
                ForEach(CardsViewModel.Group.allCases) { group in
                    ChipButton(title: "\(group.title) · \(viewModel.count(group))", isOn: viewModel.group == group, tint: .frost) {
                        viewModel.setGroup(group)
                    }
                }
                Spacer(minLength: 0)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.frost)
            TextField("", text: $viewModel.query, prompt: Text("Find a name or a habit").foregroundStyle(Color.muted))
                .font(.copy(16))
                .foregroundStyle(Color.cream)
                .tint(.frost)
                .autocorrectionDisabled()
            if !viewModel.query.isEmpty {
                Button {
                    viewModel.query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.muted)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .background {
            Capsule(style: .continuous).fill(Color.nightDeep.opacity(0.55))
        }
        .overlay {
            Capsule(style: .continuous).strokeBorder(Color.frost.opacity(0.25), lineWidth: 1)
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                if viewModel.guests.isEmpty {
                    EmptyStateView(illustration: .emptyCards, title: viewModel.emptyTitle, message: viewModel.emptyMessage)
                    if viewModel.group == .house && viewModel.query.isEmpty {
                        Button("Write a house guest", action: viewModel.addGuest)
                            .buttonStyle(LanternButtonStyle(tint: .frost, deep: Color.frost.opacity(0.7), ink: .nightDeep))
                    }
                } else {
                    cardsGrid
                }
                remarksBlock
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var cardsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 16) {
            ForEach(viewModel.guests) { guest in
                placeCard(guest)
                    .rotationEffect(.degrees(viewModel.tilt(for: guest)))
                    .transition(.scale(scale: 0.85).combined(with: .opacity))
            }
        }
    }

    private func placeCard(_ guest: Guest) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                guest.seal.color
                    .frame(height: 34)
                    .overlay {
                        LinearGradient(colors: [Color.white.opacity(0.35), .clear], startPoint: .top, endPoint: .bottom)
                    }
                if guest.isHost {
                    Text("Host")
                        .font(.label(10))
                        .foregroundStyle(guest.seal.ink)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color.white.opacity(0.35)))
                        .padding(8)
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                SealMonogram(letter: guest.initial, tint: guest.seal, size: 46)
                    .offset(y: -26)
                    .padding(.bottom, -26)
                Text(guest.name)
                    .font(.face(.display, 18, relativeTo: .headline))
                    .foregroundStyle(Color.nightDeep)
                    .fixedSize(horizontal: false, vertical: true)
                Text(guest.manner)
                    .font(.copy(13))
                    .foregroundStyle(Color.plum.opacity(0.75))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if guest.isHouse {
                    speaksFirstTag(guest)
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 14)
        }
        .frame(maxWidth: .infinity, minHeight: 200, alignment: .topLeading)
        .background(Color.cream)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(Color.white.opacity(0.6), lineWidth: 1)
        }
        .shadow(color: guest.seal.color.opacity(0.3), radius: 14, y: 8)
        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .onTapGesture {
            viewModel.open(guest)
        }
    }

    private func speaksFirstTag(_ guest: Guest) -> some View {
        Button {
            viewModel.toggleSpeaksFirst(guest)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: guest.speaksFirst ? "megaphone.fill" : "megaphone")
                    .font(.system(size: 11, weight: .bold))
                Text("Speaks first")
                    .font(.label(12))
                    .fixedSize()
            }
            .foregroundStyle(guest.speaksFirst ? Color.cream : Color.plum)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background {
                Capsule().fill(guest.speaksFirst ? Color.candy : Color.lilac.opacity(0.35))
            }
        }
        .buttonStyle(PressableStyle(scale: 0.9))
    }

    private var remarksBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionTitle(title: "Pair remarks", detail: "\(viewModel.remarks.count) noted", tint: .lilac)
                Button(action: viewModel.addRemark) {
                    Image(systemName: "plus")
                }
                .buttonStyle(OrbButtonStyle(tint: .lilac, size: 34))
            }
            if viewModel.remarks.isEmpty {
                Text("Note who gets along and who does not. Remarks become suggested rules when you write a House Book sitting.")
                    .font(.copy(14))
                    .foregroundStyle(Color.creamDim)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassPanel(radius: 20, tint: .plum)
            } else {
                ForEach(viewModel.remarks) { remark in
                    remarkRow(remark)
                }
            }
        }
    }

    private func remarkRow(_ remark: PairRemark) -> some View {
        Button {
            viewModel.openRemark(remark)
        } label: {
            HStack(alignment: .top, spacing: 12) {
                HStack(spacing: -10) {
                    if let first = viewModel.guest(remark.first) {
                        SealMonogram(letter: first.initial, tint: first.seal, size: 32)
                    }
                    if let second = viewModel.guest(remark.second) {
                        SealMonogram(letter: second.initial, tint: second.seal, size: 32)
                    }
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.remarkLine(remark))
                        .font(.label(15))
                        .foregroundStyle(Color.cream)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(remark.reason)
                        .font(.copy(13))
                        .foregroundStyle(Color.creamDim)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Text(remark.kind.title)
                    .font(.label(11))
                    .foregroundStyle(remark.kind == .beside ? Color.spruce : Color.candySoft)
                    .fixedSize()
            }
            .padding(14)
            .glassPanel(radius: 20, tint: .plum, glow: .lilac)
        }
        .buttonStyle(PressableStyle())
    }
}
