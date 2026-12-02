import SwiftUI

struct OnboardingView: View {
    let onFinish: () -> Void
    @State private var viewModel = OnboardingViewModel()

    var body: some View {
        VStack(spacing: 0) {
            header
            pages
            controls
        }
        .screenBackground(.backgroundMain)
        .festiveAlert($viewModel.alert)
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("TurnSeats")
                    .font(.display(24))
                    .foregroundStyle(Color.cream)
                Text(viewModel.stepLabel)
                    .eyebrow(viewModel.page.tint)
                    .contentTransition(.numericText())
            }
            Spacer()
            if !viewModel.isLast {
                Button("Skip to names", action: viewModel.jumpToNames)
                    .buttonStyle(FrostButtonStyle(tint: .creamDim, compact: true))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    private var pages: some View {
        TabView(selection: $viewModel.index) {
            pageScroll { seatingPage }.tag(0)
            pageScroll { rulesPage }.tag(1)
            pageScroll { namesPage }.tag(2)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .onChange(of: viewModel.index) { _, _ in
            viewModel.pageChanged()
        }
    }

    private func pageScroll<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        ScrollView {
            content()
                .padding(.horizontal, 22)
                .padding(.vertical, 12)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private func pageTexts(_ page: OnboardingViewModel.Page) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(page.eyebrow)
                .eyebrow(page.tint)
            Text(page.title)
                .font(.display(34))
                .foregroundStyle(Color.cream)
                .fixedSize(horizontal: false, vertical: true)
            Text(page.message)
                .font(.copy(17))
                .foregroundStyle(Color.creamDim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var seatingPage: some View {
        VStack(spacing: 22) {
            VStack(spacing: 14) {
                if let guest = viewModel.arrivingGuest {
                    arrivingCard(guest)
                        .id(guest.id)
                        .transition(.move(edge: .leading).combined(with: .opacity))
                }
                TableBoard(layout: TableLayout(seatCount: 6), seats: viewModel.tableSeats, cloth: .candles, scale: 0.8)
                    .frame(maxWidth: .infinity)
            }
            pageTexts(viewModel.pages[0])
        }
    }

    private func arrivingCard(_ guest: Guest) -> some View {
        HStack(spacing: 12) {
            SealMonogram(letter: guest.initial, tint: guest.seal, size: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text("At the door")
                    .eyebrow(.candy)
                Text(guest.firstName)
                    .font(.label(15))
                    .foregroundStyle(Color.cream)
            }
            Image(systemName: "arrow.right")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color.candy)
        }
        .padding(.vertical, 10)
        .padding(.leading, 10)
        .padding(.trailing, 16)
        .glassPanel(radius: 22, tint: .plumRaised, glow: .candy)
    }

    private var rulesPage: some View {
        VStack(spacing: 26) {
            VStack(spacing: 12) {
                ForEach(Array(viewModel.ruleExamples.enumerated()), id: \.offset) { offset, example in
                    ruleExample(kind: example.kind, first: example.first, second: example.second)
                        .rotationEffect(.degrees(offset == 1 ? 1.5 : -1.2))
                }
            }
            .padding(.top, 20)
            pageTexts(viewModel.pages[1])
        }
    }

    private func ruleExample(kind: RuleKind, first: Guest, second: Guest?) -> some View {
        HStack(spacing: 14) {
            ruleGlyph(kind: kind, first: first, second: second)
            VStack(alignment: .leading, spacing: 4) {
                Text(kind.title)
                    .eyebrow(kind == .apart ? .frost : kind == .edge ? .gold : .candy)
                Text(viewModel.ruleText(kind: kind, first: first, second: second))
                    .font(.label(16))
                    .foregroundStyle(Color.cream)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .glassPanel(radius: 22, tint: .plumRaised)
    }

    @ViewBuilder
    private func ruleGlyph(kind: RuleKind, first: Guest, second: Guest?) -> some View {
        switch kind {
        case .beside:
            HStack(spacing: -10) {
                SealMonogram(letter: first.initial, tint: first.seal, size: 38)
                if let second { SealMonogram(letter: second.initial, tint: second.seal, size: 38) }
            }
            .frame(width: 70)
        case .apart:
            HStack(spacing: 2) {
                SealMonogram(letter: first.initial, tint: first.seal, size: 30)
                Image(.snowflake).resizable().frame(width: 12, height: 12)
                if let second { SealMonogram(letter: second.initial, tint: second.seal, size: 30) }
            }
            .frame(width: 70)
        case .edge:
            ZStack(alignment: .topTrailing) {
                SealMonogram(letter: first.initial, tint: first.seal, size: 38)
                Image(.starGold).resizable().frame(width: 18, height: 18).offset(x: 6, y: -6)
            }
            .frame(width: 70)
        }
    }

    private var namesPage: some View {
        VStack(spacing: 24) {
            HStack(spacing: 18) {
                StarRow(filled: 3, size: 34, spacing: 8)
                Image(.bell)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 52)
            }
            .padding(.top, 18)
            pageTexts(viewModel.pages[2])
            VStack(spacing: 16) {
                FestiveField(title: "House name", prompt: "The Winter House", text: $viewModel.houseName, tint: .frost)
                FestiveField(title: "Host", prompt: "Who keeps the seating plan", text: $viewModel.hostName, tint: .frost)
            }
            .padding(18)
            .glassPanel(radius: 26, tint: .plum, glow: .frost)
        }
    }

    private var controls: some View {
        VStack(spacing: 18) {
            indicator
            HStack(spacing: 12) {
                if viewModel.index > 0 {
                    Button(action: viewModel.goBack) {
                        Image(systemName: "chevron.left")
                    }
                    .buttonStyle(OrbButtonStyle(size: 54))
                    .transition(.scale.combined(with: .opacity))
                }
                Button(viewModel.primaryTitle) {
                    viewModel.advance(onFinish: onFinish)
                }
                .buttonStyle(LanternButtonStyle())
            }
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 14)
        .padding(.top, 8)
    }

    private var indicator: some View {
        HStack(spacing: 18) {
            ForEach(viewModel.pages) { page in
                let isOn = page.id == viewModel.index
                VStack(spacing: 0) {
                    Capsule().fill(Color.muted).frame(width: 4, height: 6)
                    Capsule()
                        .fill(isOn ? page.tint : Color.plumRaised)
                        .frame(width: isOn ? 14 : 10, height: isOn ? 22 : 15)
                        .shadow(color: isOn ? page.tint : .clear, radius: 10)
                }
                .animation(.spring(response: 0.4, dampingFraction: 0.6), value: viewModel.index)
            }
        }
        .padding(.horizontal, 26)
        .padding(.top, 6)
        .background(alignment: .top) {
            Capsule().fill(Color.muted.opacity(0.5)).frame(height: 1.5).padding(.top, 6)
        }
    }
}
