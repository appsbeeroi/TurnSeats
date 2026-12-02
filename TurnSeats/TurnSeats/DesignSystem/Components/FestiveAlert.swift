import SwiftUI

struct FestiveAlertCard: View {
    let content: AlertContent
    let onDismiss: () -> Void
    @State private var appeared = false

    var body: some View {
        ZStack {
            scrim
            card
                .scaleEffect(appeared ? 1 : 0.86)
                .opacity(appeared ? 1 : 0)
                .rotation3DEffect(.degrees(appeared ? 0 : 12), axis: (x: 1, y: 0, z: 0), anchor: .top)
        }
        .onAppear {
            withAnimation(.spring(response: 0.42, dampingFraction: 0.74)) {
                appeared = true
            }
        }
    }

    private var scrim: some View {
        Color.nightDeep.opacity(0.72)
            .background(.ultraThinMaterial.opacity(0.4))
            .ignoresSafeArea()
            .onTapGesture {}
    }

    private var card: some View {
        VStack(spacing: 0) {
            ornament
            texts
            actions
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 22)
        .background {
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(LinearGradient(colors: [Color.plumRaised, Color.plum], startPoint: .top, endPoint: .bottom))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .strokeBorder(LinearGradient(colors: [accent.opacity(0.7), Color.cream.opacity(0.06)], startPoint: .top, endPoint: .bottom), lineWidth: 1.2)
        }
        .shadow(color: accent.opacity(0.35), radius: 30, y: 16)
        .padding(.horizontal, 30)
    }

    private var ornament: some View {
        Image(ornamentImage)
            .resizable()
            .scaledToFit()
            .frame(width: 62, height: 62)
            .shadow(color: accent.opacity(0.6), radius: 14)
            .offset(y: -26)
            .padding(.bottom, -12)
    }

    private var texts: some View {
        VStack(spacing: 10) {
            Text(content.title)
                .font(.face(.display, 23, relativeTo: .title3))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(content.message)
                .font(.copy(15))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.bottom, 22)
    }

    private var actions: some View {
        VStack(spacing: 10) {
            ForEach(Array(content.actions.enumerated()), id: \.offset) { _, action in
                actionButton(action)
            }
        }
    }

    @ViewBuilder
    private func actionButton(_ action: AlertAction) -> some View {
        let button = Button {
            SoundBoard.shared.play(.tap)
            onDismiss()
            action.handler()
        } label: {
            Text(action.title)
                .fixedSize(horizontal: false, vertical: true)
        }
        switch action.role {
        case .primary:
            button.buttonStyle(LanternButtonStyle())
        case .destructive:
            button.buttonStyle(LanternButtonStyle(tint: .berry, deep: Color.berry.opacity(0.7)))
        case .quiet:
            button.buttonStyle(FrostButtonStyle(tint: .creamDim))
        }
    }

    private var accent: Color {
        switch content.mood {
        case .festive: .gold
        case .warning: .berry
        case .sealed: .candy
        }
    }

    private var ornamentImage: ImageResource {
        switch content.mood {
        case .festive: .bell
        case .warning: .bauble
        case .sealed: .waxSeal
        }
    }
}

struct FestiveAlertModifier: ViewModifier {
    @Binding var content: AlertContent?

    func body(content view: Content) -> some View {
        view.overlay {
            if let alert = content {
                FestiveAlertCard(content: alert) {
                    withAnimation(.easeOut(duration: 0.2)) {
                        content = nil
                    }
                }
                .transition(.opacity)
                .zIndex(10)
            }
        }
    }
}

extension View {
    func festiveAlert(_ content: Binding<AlertContent?>) -> some View {
        modifier(FestiveAlertModifier(content: content))
    }
}
