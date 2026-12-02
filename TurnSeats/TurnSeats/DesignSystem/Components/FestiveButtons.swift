import SwiftUI

struct LanternButtonStyle: ButtonStyle {
    var tint: Color = .candy
    var deep: Color = .berry
    var ink: Color = .cream

    func makeBody(configuration: Configuration) -> some View {
        LanternButtonBody(configuration: configuration, tint: tint, deep: deep, ink: ink)
    }
}

private struct LanternButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let tint: Color
    let deep: Color
    let ink: Color
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        configuration.label
            .font(.face(.textBold, 17, relativeTo: .headline))
            .foregroundStyle(ink)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 22)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background { capsule }
            .overlay(alignment: .top) { shine }
            .shadow(color: tint.opacity(isEnabled ? 0.45 : 0), radius: 16, y: 8)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(isEnabled ? 1 : 0.45)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }

    private var capsule: some View {
        Capsule(style: .continuous)
            .fill(LinearGradient(colors: [tint, deep], startPoint: .top, endPoint: .bottom))
            .overlay {
                Capsule(style: .continuous)
                    .strokeBorder(Color.white.opacity(0.28), lineWidth: 1)
            }
    }

    private var shine: some View {
        Capsule(style: .continuous)
            .fill(LinearGradient(colors: [Color.white.opacity(0.35), Color.white.opacity(0)], startPoint: .top, endPoint: .bottom))
            .frame(height: 18)
            .padding(.horizontal, 18)
            .padding(.top, 3)
            .allowsHitTesting(false)
    }
}

struct FrostButtonStyle: ButtonStyle {
    var tint: Color = .cream
    var compact = false

    func makeBody(configuration: Configuration) -> some View {
        FrostButtonBody(configuration: configuration, tint: tint, compact: compact)
    }
}

private struct FrostButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let tint: Color
    let compact: Bool
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        configuration.label
            .font(.face(.textBold, compact ? 14 : 16, relativeTo: .subheadline))
            .foregroundStyle(tint)
            .multilineTextAlignment(.center)
            .padding(.horizontal, compact ? 14 : 20)
            .padding(.vertical, compact ? 10 : 14)
            .frame(maxWidth: compact ? nil : .infinity)
            .background {
                Capsule(style: .continuous)
                    .fill(Color.plumRaised.opacity(0.75))
                    .overlay {
                        Capsule(style: .continuous)
                            .strokeBorder(tint.opacity(0.35), lineWidth: 1)
                    }
            }
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .opacity(isEnabled ? 1 : 0.4)
            .animation(.spring(response: 0.28, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct OrbButtonStyle: ButtonStyle {
    var tint: Color = .cream
    var size: CGFloat = 42

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: size * 0.4, weight: .semibold, design: .rounded))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background {
                Circle()
                    .fill(Color.plumRaised.opacity(0.85))
                    .overlay { Circle().strokeBorder(Color.cream.opacity(0.16), lineWidth: 1) }
            }
            .shadow(color: Color.nightDeep.opacity(0.5), radius: 8, y: 4)
            .scaleEffect(configuration.isPressed ? 0.88 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.55), value: configuration.isPressed)
    }
}

struct PressableStyle: ButtonStyle {
    var scale: CGFloat = 0.97

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .brightness(configuration.isPressed ? 0.04 : 0)
            .animation(.spring(response: 0.3, dampingFraction: 0.65), value: configuration.isPressed)
    }
}

struct ChipButton: View {
    let title: String
    let isOn: Bool
    var tint: Color = .candy
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.face(.textBold, 14, relativeTo: .subheadline))
                .foregroundStyle(isOn ? tint == .gold || tint == .frost || tint == .spruce ? Color.nightDeep : Color.cream : Color.creamDim)
                .fixedSize()
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background {
                    Capsule(style: .continuous)
                        .fill(isOn ? AnyShapeStyle(tint) : AnyShapeStyle(Color.plumRaised.opacity(0.7)))
                }
                .overlay {
                    Capsule(style: .continuous)
                        .strokeBorder(isOn ? Color.white.opacity(0.3) : Color.cream.opacity(0.1), lineWidth: 1)
                }
                .shadow(color: isOn ? tint.opacity(0.4) : .clear, radius: 10, y: 4)
        }
        .buttonStyle(PressableStyle(scale: 0.94))
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: isOn)
    }
}
