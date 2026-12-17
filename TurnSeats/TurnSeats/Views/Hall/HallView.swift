import SwiftUI
import StoreKit

struct HallView: View {
    @State private var viewModel = HallViewModel()
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        VStack(spacing: 0) {
            header
            content
        }
        .sheet(item: $viewModel.room) { room in
            roomSheet(room)
                .presentationDetents([.large])
                .festiveSheet()
        }
        .fullScreenCover(isPresented: $viewModel.isPrivacyOpen) {
            PrivacyView()
        }
    }

    private var header: some View {
        ScreenHeader(eyebrow: viewModel.hostLine, title: viewModel.houseName, subtitle: viewModel.midnightLine, tint: .spruce) {
            Image(.bell)
                .resizable()
                .scaledToFit()
                .frame(width: 44)
                .rotationEffect(.degrees(12))
                .shadow(color: Color.gold.opacity(0.5), radius: 10)
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                stats
                season
                tonight
                rooms
                privacy
                rate
                footer
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
    }

    private var stats: some View {
        HStack(spacing: 10) {
            statTile(value: "\(viewModel.totalStars)", caption: "Stars", tint: .gold)
            statTile(value: "\(viewModel.nights)", caption: "Nights kept", tint: .lilac)
            statTile(value: "\(viewModel.openBooks)", caption: "Books open", tint: .frost)
        }
    }

    private func statTile(value: String, caption: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.display(28))
                .foregroundStyle(tint)
                .monospacedDigit()
            Text(caption)
                .eyebrow()
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassPanel(radius: 20, tint: .plum)
    }

    private var tonight: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle(title: "Tonight's book", detail: viewModel.tonightLine, tint: .candy)
            ChipFlow {
                ForEach(viewModel.books) { book in
                    ChipButton(title: book.title, isOn: viewModel.tonight?.id == book.id, tint: book.ribbon.color) {
                        viewModel.selectTonight(book)
                    }
                }
            }
            Button("Continue tonight's book", action: viewModel.continueTonight)
                .buttonStyle(LanternButtonStyle())
        }
        .padding(16)
        .glassPanel(radius: 26, tint: .plumRaised, glow: .candy)
    }

    private var rooms: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
            ForEach(HallViewModel.Room.allCases) { room in
                roomTile(room)
            }
        }
    }

    private func roomTile(_ room: HallViewModel.Room) -> some View {
        Button {
            viewModel.open(room)
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                Image(room.image)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 46)
                    .shadow(color: room.tint.opacity(0.6), radius: 10)
                Spacer(minLength: 0)
                Text(room.title)
                    .font(.face(.display, 19, relativeTo: .headline))
                    .foregroundStyle(Color.cream)
                Text(viewModel.line(for: room))
                    .font(.copy(13))
                    .foregroundStyle(Color.creamDim)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 160, alignment: .topLeading)
            .glassPanel(radius: 24, tint: .plum, glow: room.tint)
        }
        .buttonStyle(PressableStyle(scale: 0.95))
    }

    private var privacy: some View {
        Button(action: viewModel.openPrivacy) {
            HStack(spacing: 14) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Color.spruce)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(Color.spruce.opacity(0.15)))
                VStack(alignment: .leading, spacing: 3) {
                    Text("Privacy Policy")
                        .font(.label(17))
                        .foregroundStyle(Color.cream)
                    Text("How TurnSeats treats your data")
                        .font(.copy(13))
                        .foregroundStyle(Color.creamDim)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color.spruce)
            }
            .padding(16)
            .glassPanel(radius: 24, tint: .plum, glow: .spruce)
        }
        .buttonStyle(PressableStyle())
    }

    private var season: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "Season of stars", detail: viewModel.seasonHint, tint: .gold)
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.plumRaised)
                    Capsule()
                        .fill(LinearGradient(colors: [.gold, .candy], startPoint: .leading, endPoint: .trailing))
                        .frame(width: proxy.size.width * viewModel.seasonProgress)
                        .shadow(color: Color.gold.opacity(0.6), radius: 6)
                }
            }
            .frame(height: 10)
            Text(viewModel.seasonLine)
                .font(.label(16))
                .foregroundStyle(Color.cream)
                .monospacedDigit()
            if !viewModel.recentNights.isEmpty {
                Text("Last kept: " + viewModel.recentNights.joined(separator: " · "))
                    .font(.copy(13))
                    .foregroundStyle(Color.creamDim)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .glassPanel(radius: 26, tint: .plumRaised, glow: .gold)
    }

    private var rate: some View {
        Button {
            viewModel.noteRate()
            requestReview()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "star.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Color.gold)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(Color.gold.opacity(0.15)))
                VStack(alignment: .leading, spacing: 3) {
                    Text("Rate TurnSeats")
                        .font(.label(17))
                        .foregroundStyle(Color.cream)
                    Text("Tell other hosts how the table felt")
                        .font(.copy(13))
                        .foregroundStyle(Color.creamDim)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color.gold)
            }
            .padding(16)
            .glassPanel(radius: 24, tint: .plum, glow: .gold)
        }
        .buttonStyle(PressableStyle())
    }

    private var footer: some View {
        VStack(spacing: 4) {
            Text(viewModel.versionText)
                .eyebrow()
            Text(viewModel.footerNote)
                .font(.copy(12))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
    }

    @ViewBuilder
    private func roomSheet(_ room: HallViewModel.Room) -> some View {
        switch room {
        case .bells:
            BellsView()
        case .cloth:
            ClothView()
        case .host:
            HostCardView()
        case .toy:
            RuleToyView()
        }
    }
}
