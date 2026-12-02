import SwiftUI

struct FestiveTabBar: View {
    let tabs: [AppTab]
    let selected: AppTab
    let onSelect: (AppTab) -> Void

    @Namespace private var lantern

    var body: some View {
        HStack(spacing: 2) {
            ForEach(tabs) { tab in
                item(tab)
            }
        }
        .padding(.horizontal, 6)
        .padding(.top, 12)
        .padding(.bottom, 6)
        .background { plate }
        .overlay(alignment: .top) { wire }
        .padding(.horizontal, 14)
        .padding(.bottom, 4)
    }

    private var plate: some View {
        RoundedRectangle(cornerRadius: 30, style: .continuous)
            .fill(Color.plum.opacity(0.82))
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .strokeBorder(
                        LinearGradient(colors: [Color.cream.opacity(0.25), selected.tint.opacity(0.35), Color.cream.opacity(0.05)], startPoint: .top, endPoint: .bottom),
                        lineWidth: 1
                    )
            }
            .shadow(color: Color.nightDeep.opacity(0.7), radius: 24, y: 12)
            .shadow(color: selected.tint.opacity(0.18), radius: 30, y: 0)
    }

    private var wire: some View {
        GeometryReader { proxy in
            let width = proxy.size.width - 12
            let step = width / CGFloat(tabs.count)
            ZStack(alignment: .topLeading) {
                Path { path in
                    path.move(to: CGPoint(x: 18, y: 2))
                    for index in 0..<tabs.count {
                        let x = 6 + step * (CGFloat(index) + 0.5)
                        let previous = index == 0 ? 18 : 6 + step * (CGFloat(index) - 0.5)
                        path.addQuadCurve(to: CGPoint(x: x, y: 4), control: CGPoint(x: (previous + x) / 2, y: 10))
                    }
                    path.addQuadCurve(to: CGPoint(x: proxy.size.width - 18, y: 2), control: CGPoint(x: proxy.size.width - 30, y: 9))
                }
                .stroke(Color.goldSoft.opacity(0.35), lineWidth: 1)
                ForEach(Array(tabs.enumerated()), id: \.element) { index, tab in
                    bulb(for: tab)
                        .position(x: 6 + step * (CGFloat(index) + 0.5), y: 6)
                }
            }
        }
        .frame(height: 14)
        .allowsHitTesting(false)
    }

    private func bulb(for tab: AppTab) -> some View {
        let isOn = tab == selected
        return Capsule()
            .fill(isOn ? tab.tint : Color.plumRaised)
            .overlay { Capsule().strokeBorder(Color.cream.opacity(isOn ? 0.5 : 0.15), lineWidth: 0.8) }
            .frame(width: 7, height: 10)
            .shadow(color: isOn ? tab.tint : .clear, radius: 7)
            .shadow(color: isOn ? tab.tint.opacity(0.6) : .clear, radius: 14)
            .animation(.easeInOut(duration: 0.35), value: selected)
    }

    private func item(_ tab: AppTab) -> some View {
        let isOn = tab == selected
        return Button {
            onSelect(tab)
        } label: {
            VStack(spacing: 4) {
                Image(isOn ? tab.activeIcon : tab.icon)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .scaleEffect(isOn ? 1.06 : 1)
                Text(tab.title)
                    .font(.face(isOn ? .textBold : .textMedium, 11, relativeTo: .caption2))
                    .fixedSize()
            }
            .foregroundStyle(isOn ? Color.nightDeep : Color.creamDim)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background {
                if isOn {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(LinearGradient(colors: [tab.tint, tab.tint.opacity(0.78)], startPoint: .top, endPoint: .bottom))
                        .overlay(alignment: .top) {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(LinearGradient(colors: [Color.white.opacity(0.4), .clear], startPoint: .top, endPoint: .center))
                                .padding(2)
                        }
                        .shadow(color: tab.tint.opacity(0.55), radius: 12, y: 4)
                        .matchedGeometryEffect(id: "lantern", in: lantern)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle(scale: 0.9))
        .animation(.spring(response: 0.45, dampingFraction: 0.72), value: selected)
    }
}
