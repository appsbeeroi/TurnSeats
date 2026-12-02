import SwiftUI

struct ScreenHeader<Trailing: View>: View {
    let eyebrow: String
    let title: String
    var subtitle: String?
    var tint: Color = .candy
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            texts
            Spacer(minLength: 8)
            trailing()
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 12)
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Circle()
                    .fill(tint)
                    .frame(width: 6, height: 6)
                    .shadow(color: tint, radius: 4)
                Text(eyebrow)
                    .eyebrow(tint)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(title)
                .font(.display(32))
                .foregroundStyle(Color.cream)
                .fixedSize(horizontal: false, vertical: true)
            if let subtitle, !subtitle.isEmpty {
                Text(subtitle)
                    .font(.copy(14))
                    .foregroundStyle(Color.creamDim)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

extension ScreenHeader where Trailing == EmptyView {
    init(eyebrow: String, title: String, subtitle: String? = nil, tint: Color = .candy) {
        self.init(eyebrow: eyebrow, title: title, subtitle: subtitle, tint: tint) { EmptyView() }
    }
}

struct SheetHeader: View {
    let eyebrow: String
    let title: String
    var tint: Color = .candy
    var closeSymbol = "xmark"
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(eyebrow)
                    .eyebrow(tint)
                    .fixedSize(horizontal: false, vertical: true)
                Text(title)
                    .font(.display(26))
                    .foregroundStyle(Color.cream)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            Button(action: onClose) {
                Image(systemName: closeSymbol)
            }
            .buttonStyle(OrbButtonStyle(size: 40))
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 10)
    }
}

struct SectionTitle: View {
    let title: String
    var detail: String?
    var tint: Color = .gold

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(title)
                .font(.face(.display, 19, relativeTo: .headline))
                .foregroundStyle(Color.cream)
                .fixedSize(horizontal: false, vertical: true)
            Capsule()
                .fill(tint.opacity(0.6))
                .frame(width: 18, height: 3)
                .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 4 }
            Spacer(minLength: 4)
            if let detail {
                Text(detail)
                    .font(.label(13))
                    .foregroundStyle(Color.creamDim)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.trailing)
            }
        }
    }
}

struct StatPill: View {
    let value: String
    let caption: String
    var tint: Color = .gold

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.face(.display, 20, relativeTo: .headline))
                .foregroundStyle(tint)
                .monospacedDigit()
                .contentTransition(.numericText())
            Text(caption)
                .eyebrow()
                .fixedSize()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .glassPanel(radius: 18, tint: .plumRaised)
    }
}
