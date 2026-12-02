import SwiftUI

struct PlaceCardTurn: ViewModifier {
    let progress: Double
    let angle: Double
    let anchor: UnitPoint
    let lift: CGFloat

    func body(content: Content) -> some View {
        content
            .rotation3DEffect(.degrees(angle * progress), axis: (x: 0.15, y: 1, z: 0), anchor: anchor, perspective: 0.55)
            .scaleEffect(1 - 0.07 * progress, anchor: anchor)
            .offset(y: lift * progress)
            .blur(radius: 6 * progress)
            .opacity(1 - progress)
    }

    static func transition(forward: Bool) -> AnyTransition {
        let insertion = AnyTransition.modifier(
            active: PlaceCardTurn(progress: 1, angle: forward ? 38 : -38, anchor: forward ? .trailing : .leading, lift: 24),
            identity: PlaceCardTurn(progress: 0, angle: forward ? 38 : -38, anchor: forward ? .trailing : .leading, lift: 24)
        )
        let removal = AnyTransition.modifier(
            active: PlaceCardTurn(progress: 1, angle: forward ? -32 : 32, anchor: forward ? .leading : .trailing, lift: -14),
            identity: PlaceCardTurn(progress: 0, angle: forward ? -32 : 32, anchor: forward ? .leading : .trailing, lift: -14)
        )
        return .asymmetric(insertion: insertion, removal: removal)
    }
}
