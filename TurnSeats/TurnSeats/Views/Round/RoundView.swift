import SwiftUI

struct RoundView: View {
    @State private var viewModel = RoundViewModel()

    var body: some View {
        VStack(spacing: 0) {
            header
            ribbon
            content
        }
        .overlay { result }
        .onAppear(perform: viewModel.onAppear)
        .onDisappear(perform: viewModel.onDisappear)
        .sheet(item: $viewModel.ruleSheet) { rule in
            RuleCardView(sittingID: viewModel.sittingID, rule: rule)
                .presentationDetents([.medium, .large])
                .festiveSheet()
        }
        .sheet(item: $viewModel.seatSheet) { selection in
            SeatCardView(seat: selection.id, onLift: viewModel.liftFromSheet)
                .presentationDetents([.medium, .large])
                .festiveSheet()
        }
    }

    private var header: some View {
        ScreenHeader(eyebrow: viewModel.eyebrow, title: viewModel.title, subtitle: viewModel.midnightLine, tint: .candy) {
            VStack(alignment: .trailing, spacing: 8) {
                StarRow(filled: viewModel.bestStars, size: 18)
                HStack(spacing: 6) {
                    StatPill(value: "\(viewModel.moves)", caption: "Moves", tint: .gold)
                    StatPill(value: "\(viewModel.attempt)", caption: "Try", tint: .frost)
                }
            }
        }
    }

    private var ribbon: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 10) {
                ForEach(viewModel.rules) { rule in
                    ruleChip(rule)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 6)
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
        .padding(.bottom, 4)
    }

    private func ruleChip(_ rule: SeatRule) -> some View {
        let status = viewModel.status(of: rule)
        let tint: Color = status == .kept ? .spruce : status == .broken ? .berry : .goldSoft
        return Button {
            SoundBoard.shared.play(.tap)
            viewModel.ruleSheet = rule
        } label: {
            HStack(spacing: 10) {
                ZStack {
                    Circle().fill(tint.opacity(0.18))
                    Image(systemName: symbol(for: status))
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(tint)
                }
                .frame(width: 26, height: 26)
                Text(viewModel.phrase(for: rule))
                    .font(.label(14))
                    .foregroundStyle(Color.cream)
                    .fixedSize()
                if viewModel.hasNote(rule) {
                    Image(systemName: "pencil.line")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.lilac)
                }
            }
            .padding(.leading, 8)
            .padding(.trailing, 14)
            .padding(.vertical, 8)
            .background {
                Capsule(style: .continuous).fill(Color.plumRaised.opacity(0.8))
            }
            .overlay {
                Capsule(style: .continuous).strokeBorder(tint.opacity(0.45), lineWidth: 1)
            }
        }
        .buttonStyle(PressableStyle(scale: 0.95))
        .animation(.easeInOut(duration: 0.3), value: status)
    }

    private func symbol(for status: RuleStatus) -> String {
        switch status {
        case .pending: "hourglass"
        case .kept: "checkmark"
        case .broken: "xmark"
        }
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 18) {
                table
                if let hint = viewModel.markHint {
                    markHint(hint)
                }
                arrival
                actions
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
    }

    private var table: some View {
        TableBoard(
            layout: viewModel.layout,
            seats: viewModel.seatItems,
            cloth: viewModel.cloth,
            onTap: viewModel.tapSeat,
            onLongPress: viewModel.longPressSeat
        )
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    private func markHint(_ text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "hand.point.up.left.fill")
                .foregroundStyle(Color.lilac)
            Text(text)
                .font(.label(13))
                .foregroundStyle(Color.cream)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .glassPanel(radius: 16, tint: .plumRaised, glow: .lilac)
        .transition(.scale(scale: 0.9).combined(with: .opacity))
    }

    private var arrival: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(viewModel.arrivalCaption)
                    .eyebrow(.candy)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
                Text("Hold a chair to leave a napkin mark")
                    .font(.copy(11))
                    .foregroundStyle(Color.muted)
                    .multilineTextAlignment(.trailing)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ZStack(alignment: .topLeading) {
                ForEach(Array(viewModel.upcomingGuests.enumerated().reversed()), id: \.element.id) { offset, guest in
                    upcomingCard(guest)
                        .offset(x: CGFloat(offset + 1) * 14, y: CGFloat(offset + 1) * -8)
                        .rotationEffect(.degrees(Double(offset + 1) * 2.5), anchor: .bottomLeading)
                        .opacity(0.75 - Double(offset) * 0.2)
                }
                if let guest = viewModel.currentGuest {
                    doorCard(guest)
                        .id(guest.id)
                        .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .scale(scale: 0.4, anchor: .top).combined(with: .opacity)))
                } else {
                    fullTableCard
                }
            }
            .padding(.top, 10)
            .animation(.spring(response: 0.45, dampingFraction: 0.75), value: viewModel.currentGuest?.id)
        }
    }

    private func doorCard(_ guest: Guest) -> some View {
        HStack(alignment: .top, spacing: 14) {
            SealMonogram(letter: guest.initial, tint: guest.seal, size: 56)
            VStack(alignment: .leading, spacing: 4) {
                Text(guest.name)
                    .font(.face(.display, 21, relativeTo: .headline))
                    .foregroundStyle(Color.cream)
                    .fixedSize(horizontal: false, vertical: true)
                Text(guest.manner)
                    .font(.copy(14))
                    .foregroundStyle(Color.creamDim)
                    .fixedSize(horizontal: false, vertical: true)
                let notes = viewModel.rulesFor(guest)
                if !notes.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(notes, id: \.self) { note in
                            HStack(alignment: .top, spacing: 6) {
                                Circle().fill(Color.gold).frame(width: 5, height: 5).padding(.top, 6)
                                Text(note)
                                    .font(.label(13))
                                    .foregroundStyle(Color.goldSoft)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .padding(.top, 4)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassPanel(radius: 24, tint: .plumRaised, glow: guest.seal.color)
    }

    private func upcomingCard(_ guest: Guest) -> some View {
        HStack(spacing: 10) {
            SealMonogram(letter: guest.initial, tint: guest.seal, size: 30)
            Text(guest.name)
                .font(.label(14))
                .foregroundStyle(Color.creamDim)
                .fixedSize()
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 80, alignment: .topLeading)
        .glassPanel(radius: 24, tint: .plum)
    }

    private var fullTableCard: some View {
        HStack(spacing: 12) {
            Image(.bell).resizable().scaledToFit().frame(width: 40)
            Text("Every guest has a chair. The rules are being read out.")
                .font(.label(15))
                .foregroundStyle(Color.cream)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassPanel(radius: 24, tint: .plumRaised, glow: .gold)
    }

    private var actions: some View {
        HStack(spacing: 10) {
            Button {
                viewModel.lift()
            } label: {
                Label("Lift last", systemImage: "arrow.uturn.up")
            }
            .buttonStyle(FrostButtonStyle(tint: .goldSoft))
            .disabled(!viewModel.canLift)
            Button {
                viewModel.askClear()
            } label: {
                Label("Clear", systemImage: "sparkles")
            }
            .buttonStyle(FrostButtonStyle(tint: .candySoft))
            .disabled(!viewModel.canClear)
        }
    }

    @ViewBuilder
    private var result: some View {
        if let outcome = viewModel.outcome {
            CourseResultView(
                outcome: outcome,
                sittingTitle: viewModel.title,
                moves: viewModel.moves,
                attempt: viewModel.attempt,
                brokenPhrases: viewModel.brokenPhrases(),
                hasNext: viewModel.nextSitting != nil,
                onWin: viewModel.finishWin,
                onRetry: viewModel.tryAgain
            )
            .transition(.opacity.combined(with: .scale(scale: 1.05)))
        }
    }
}
