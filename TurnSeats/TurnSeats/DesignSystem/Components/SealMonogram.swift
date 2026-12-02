import SwiftUI

struct SealMonogram: View {
    let letter: String
    let tint: SealTint
    var size: CGFloat = 44
    var isGhost = false

    var body: some View {
        ZStack {
            Circle()
                .fill(tint.color.opacity(isGhost ? 0.18 : 1))
            if !isGhost {
                Circle()
                    .fill(RadialGradient(colors: [Color.white.opacity(0.45), Color.white.opacity(0)], center: .init(x: 0.32, y: 0.28), startRadius: 1, endRadius: size * 0.6))
            }
            Circle()
                .strokeBorder(
                    isGhost ? tint.color.opacity(0.7) : Color.white.opacity(0.35),
                    style: StrokeStyle(lineWidth: isGhost ? 1.5 : 1, dash: isGhost ? [3, 3] : [])
                )
            Text(letter)
                .font(.face(.display, size * 0.44, relativeTo: .headline))
                .foregroundStyle(isGhost ? tint.color : tint.ink)
        }
        .frame(width: size, height: size)
        .shadow(color: isGhost ? .clear : tint.color.opacity(0.45), radius: size * 0.18, y: size * 0.08)
    }
}

struct StarRow: View {
    let filled: Int
    var size: CGFloat = 16
    var spacing: CGFloat = 3

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(0..<3, id: \.self) { index in
                Image(.starGold)
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
                    .saturation(index < filled ? 1 : 0)
                    .opacity(index < filled ? 1 : 0.22)
            }
        }
    }
}

struct EmptyStateView: View {
    let illustration: ImageResource
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 14) {
            Image(illustration)
                .resizable()
                .scaledToFit()
                .frame(height: 150)
            Text(title)
                .font(.face(.display, 21, relativeTo: .headline))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(message)
                .font(.copy(15))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 26)
        .frame(maxWidth: .infinity)
    }
}

struct GarlandRule: View {
    var body: some View {
        Image(.garlandStrip)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity)
            .opacity(0.9)
            .allowsHitTesting(false)
    }
}
