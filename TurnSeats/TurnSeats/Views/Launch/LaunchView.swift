import SwiftUI

struct LaunchView: View {
    @State private var viewModel = LaunchViewModel()

    @State private var tight = false

    var body: some View {
        ZStack {
            switch viewModel.lane {
            case .page:
                ToastReader(glass: viewModel.glass)
            case .preparing:
                Color.clear
            case .native:
                native
            }
            if viewModel.holding || viewModel.lane == .preparing {
                intro
                    .transition(.asymmetric(insertion: .opacity, removal: .opacity.combined(with: .scale(scale: 1.12))))
            }
        }
        .background(Color.nightDeep.ignoresSafeArea())
        .onGeometryChange(for: Bool.self) { proxy in
            proxy.size.height < 740
        } action: { value in
            tight = value
        }
        .task {
            await viewModel.begin()
        }
    }

    @ViewBuilder
    private var native: some View {
        switch viewModel.stage {
        case .intro, .onboarding:
            OnboardingView(onFinish: viewModel.finishOnboarding)
                .transition(.asymmetric(insertion: .opacity.combined(with: .scale(scale: 0.94)), removal: .opacity))
        case .main:
            MainTabView()
                .transition(.opacity.combined(with: .scale(scale: 0.94)))
        }
    }

    private var intro: some View {
        VStack(spacing: 0) {
            brand
            Spacer(minLength: 12)
            table
            Spacer(minLength: 12)
            footer
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .screenBackground(.backgroundLaunch)
        .contentShape(Rectangle())
        .onTapGesture(perform: viewModel.skip)
    }

    private var brand: some View {
        VStack(spacing: 10) {
            Text("TurnSeats")
                .font(.display(tight ? 42 : 52))
                .foregroundStyle(
                    LinearGradient(colors: [Color.cream, Color.goldSoft, Color.candySoft], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .shadow(color: Color.candy.opacity(0.55), radius: 22)
                .scaleEffect(viewModel.isTitleShown ? 1 : 0.8)
                .opacity(viewModel.isTitleShown ? 1 : 0)
            Text(viewModel.greeting)
                .font(.face(.displayMedium, 17, relativeTo: .headline))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .opacity(viewModel.isLineShown ? 1 : 0)
                .offset(y: viewModel.isLineShown ? 0 : 8)
        }
        .padding(.top, tight ? 36 : 76)
    }

    private var table: some View {
        TableBoard(
            layout: viewModel.layout,
            seats: viewModel.seatItems,
            cloth: .garland,
            scale: tight ? 0.74 : 0.92,
            showsNames: false
        )
        .scaleEffect(viewModel.isTitleShown ? 1 : 0.85)
        .opacity(viewModel.isTitleShown ? 1 : 0)
        .allowsHitTesting(false)
    }

    private var footer: some View {
        VStack(spacing: 16) {
            if let line = viewModel.openCourseLine {
                openCourse(line)
            }
            bulbs
            Capsule()
                .fill(Color.plumRaised)
                .frame(width: 170, height: 4)
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(LinearGradient(colors: [.gold, .candy], startPoint: .leading, endPoint: .trailing))
                        .frame(width: 170 * viewModel.progress, height: 4)
                }
            Text("Tap anywhere to take your seat")
                .font(.copy(13))
                .foregroundStyle(Color.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.bottom, tight ? 40 : 104)
    }

    private func openCourse(_ line: String) -> some View {
        HStack(spacing: 12) {
            Image(.candle)
                .resizable()
                .scaledToFit()
                .frame(width: 18, height: 34)
            Text(line)
                .font(.label(14))
                .foregroundStyle(Color.cream)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .glassPanel(radius: 20, tint: .plumRaised, glow: .gold)
        .opacity(viewModel.isLineShown ? 1 : 0)
    }

    private var bulbs: some View {
        HStack(spacing: 14) {
            ForEach(0..<viewModel.bulbCount, id: \.self) { index in
                let lit = index < viewModel.litBulbs
                let tint = [Color.gold, .candy, .frost][index % 3]
                Capsule()
                    .fill(lit ? tint : Color.plumRaised)
                    .frame(width: 10, height: 15)
                    .shadow(color: lit ? tint : .clear, radius: 8)
                    .offset(y: index % 2 == 0 ? 0 : 5)
            }
        }
    }
}
