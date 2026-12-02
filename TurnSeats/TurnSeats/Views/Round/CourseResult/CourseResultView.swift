import SwiftUI

struct CourseResultView: View {
    @State private var viewModel: CourseResultViewModel
    let onWin: (String, RoundViewModel.WinAction) -> Void
    let onRetry: () -> Void

    init(
        outcome: CourseOutcome,
        sittingTitle: String,
        moves: Int,
        attempt: Int,
        brokenPhrases: [String],
        hasNext: Bool,
        onWin: @escaping (String, RoundViewModel.WinAction) -> Void,
        onRetry: @escaping () -> Void
    ) {
        _viewModel = State(initialValue: CourseResultViewModel(
            outcome: outcome,
            sittingTitle: sittingTitle,
            moves: moves,
            attempt: attempt,
            brokenPhrases: brokenPhrases,
            hasNext: hasNext
        ))
        self.onWin = onWin
        self.onRetry = onRetry
    }

    var body: some View {
        ZStack {
            Color.nightDeep.opacity(0.78)
                .background(.ultraThinMaterial.opacity(0.5))
                .ignoresSafeArea()
            ScrollView {
                card
                    .padding(.horizontal, 22)
                    .padding(.vertical, 40)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .onAppear(perform: viewModel.reveal)
    }

    private var card: some View {
        VStack(spacing: 18) {
            crest
            texts
            if viewModel.isWin {
                winBody
            } else {
                brokenBody
            }
        }
        .padding(22)
        .background {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .fill(LinearGradient(colors: [Color.plumRaised, Color.plum], startPoint: .top, endPoint: .bottom))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .strokeBorder(LinearGradient(colors: [accent.opacity(0.8), Color.cream.opacity(0.05)], startPoint: .top, endPoint: .bottom), lineWidth: 1.2)
        }
        .overlay(alignment: .top) {
            GarlandRule()
                .frame(height: 50)
                .offset(y: -26)
                .opacity(viewModel.isWin ? 1 : 0)
        }
        .shadow(color: accent.opacity(0.35), radius: 34, y: 14)
    }

    private var accent: Color {
        viewModel.isWin ? .gold : .berry
    }

    @ViewBuilder
    private var crest: some View {
        if viewModel.isWin {
            HStack(spacing: 10) {
                ForEach(0..<3, id: \.self) { index in
                    Image(.starGold)
                        .resizable()
                        .scaledToFit()
                        .frame(width: index == 1 ? 64 : 48)
                        .saturation(index < viewModel.revealedStars ? 1 : 0)
                        .opacity(index < viewModel.revealedStars ? 1 : 0.2)
                        .scaleEffect(index < viewModel.revealedStars ? 1 : 0.7)
                        .offset(y: index == 1 ? -8 : 0)
                }
            }
            .padding(.top, 20)
        } else {
            Image(.bauble)
                .resizable()
                .scaledToFit()
                .frame(height: 76)
                .rotationEffect(.degrees(-8))
                .padding(.top, 8)
        }
    }

    private var texts: some View {
        VStack(spacing: 8) {
            if viewModel.isNewBest {
                Text("New best")
                    .eyebrow(.gold)
            }
            Text(viewModel.title)
                .font(.display(30))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(viewModel.message)
                .font(.copy(16))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if viewModel.isWin {
                Text(viewModel.starHint)
                    .font(.label(13))
                    .foregroundStyle(Color.goldSoft)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var winBody: some View {
        VStack(spacing: 14) {
            if let book = viewModel.unlockedBook {
                unlocked(book)
            }
            FestiveField(title: "Raise a toast", prompt: "To the cousins who finally sat apart", text: $viewModel.toast, multiline: true, tint: .gold)
            Button(viewModel.hasNext ? "Next sitting" : "Seat them again") {
                onWin(viewModel.toast, viewModel.hasNext ? .next : .again)
            }
            .buttonStyle(LanternButtonStyle())
            HStack(spacing: 10) {
                if viewModel.hasNext {
                    Button("Seat them again") {
                        onWin(viewModel.toast, .again)
                    }
                    .buttonStyle(FrostButtonStyle(tint: .cream))
                }
                Button("Back to the book") {
                    onWin(viewModel.toast, .book)
                }
                .buttonStyle(FrostButtonStyle(tint: .goldSoft))
            }
        }
    }

    private func unlocked(_ book: String) -> some View {
        HStack(spacing: 12) {
            Image(.waxSeal)
                .resizable()
                .frame(width: 40, height: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text("Seal broken")
                    .eyebrow(.candy)
                Text("\(book) is open on the shelf")
                    .font(.label(15))
                    .foregroundStyle(Color.cream)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .glassPanel(radius: 20, tint: .plum, glow: .candy)
    }

    private var brokenBody: some View {
        VStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(viewModel.brokenPhrases, id: \.self) { phrase in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color.berry)
                        Text(phrase)
                            .font(.label(15))
                            .foregroundStyle(Color.cream)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                }
            }
            .padding(16)
            .glassPanel(radius: 20, tint: .plum, glow: .berry)
            Text("The guests stand up and the next attempt begins. Stars for this sitting can still be earned.")
                .font(.copy(14))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button("Seat them again", action: onRetry)
                .buttonStyle(LanternButtonStyle())
        }
    }
}
