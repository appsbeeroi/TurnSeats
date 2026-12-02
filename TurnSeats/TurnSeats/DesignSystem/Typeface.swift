import SwiftUI

enum Typeface {
    case display
    case displayMedium
    case displayRegular
    case text
    case textMedium
    case textBold

    var name: String {
        switch self {
        case .display: "BricolageGrotesque-ExtraBold"
        case .displayMedium: "BricolageGrotesque-Medium"
        case .displayRegular: "BricolageGrotesque-Regular"
        case .text: "Figtree-Regular"
        case .textMedium: "Figtree-Medium"
        case .textBold: "Figtree-SemiBold"
        }
    }
}

extension Font {
    static func face(_ face: Typeface, _ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom(face.name, size: size, relativeTo: style)
    }

    static func display(_ size: CGFloat) -> Font {
        .face(.display, size, relativeTo: .title)
    }

    static func label(_ size: CGFloat) -> Font {
        .face(.textBold, size, relativeTo: .subheadline)
    }

    static func copy(_ size: CGFloat) -> Font {
        .face(.text, size, relativeTo: .body)
    }
}

extension View {
    func eyebrow(_ color: Color = .creamDim) -> some View {
        font(.face(.textBold, 11, relativeTo: .caption))
            .tracking(1.6)
            .textCase(.uppercase)
            .foregroundStyle(color)
    }
}
