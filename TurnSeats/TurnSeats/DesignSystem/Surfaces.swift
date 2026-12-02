import SwiftUI

struct GlassPanel: ViewModifier {
    var radius: CGFloat = 26
    var tint: Color = .plum
    var glow: Color?

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(tint.opacity(0.8))
            }
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.cream.opacity(0.22), (glow ?? .lilac).opacity(0.18), Color.cream.opacity(0.04)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(color: (glow ?? .nightDeep).opacity(glow == nil ? 0.45 : 0.28), radius: 18, y: 10)
    }
}

extension View {
    func glassPanel(radius: CGFloat = 26, tint: Color = .plum, glow: Color? = nil) -> some View {
        modifier(GlassPanel(radius: radius, tint: tint, glow: glow))
    }

    func screenBackground(_ resource: ImageResource = .backgroundMain) -> some View {
        background {
            Image(resource)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        }
    }

    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    func festiveSheet() -> some View {
        presentationBackground {
            Image(.backgroundSheet)
                .resizable()
                .scaledToFill()
        }
        .presentationCornerRadius(34)
        .presentationDragIndicator(.hidden)
    }
}
