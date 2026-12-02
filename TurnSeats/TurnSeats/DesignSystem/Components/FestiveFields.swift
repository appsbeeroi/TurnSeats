import SwiftUI

struct FestiveField: View {
    let title: String
    let prompt: String
    @Binding var text: String
    var multiline = false
    var tint: Color = .candy
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .eyebrow(isFocused ? tint : .creamDim)
            field
                .font(.copy(17))
                .foregroundStyle(Color.cream)
                .tint(tint)
                .focused($isFocused)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.nightDeep.opacity(0.55))
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(isFocused ? tint.opacity(0.8) : Color.cream.opacity(0.12), lineWidth: isFocused ? 1.5 : 1)
                }
                .animation(.easeOut(duration: 0.2), value: isFocused)
        }
    }

    @ViewBuilder
    private var field: some View {
        if multiline {
            TextField("", text: $text, prompt: promptText, axis: .vertical)
                .frame(minHeight: 72, alignment: .topLeading)
        } else {
            TextField("", text: $text, prompt: promptText)
        }
    }

    private var promptText: Text {
        Text(prompt).foregroundStyle(Color.muted)
    }
}

struct FestiveToggle: View {
    let title: String
    var detail: String?
    @Binding var isOn: Bool
    var tint: Color = .spruce

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                isOn.toggle()
            }
        } label: {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.label(16))
                        .foregroundStyle(Color.cream)
                        .fixedSize(horizontal: false, vertical: true)
                    if let detail {
                        Text(detail)
                            .font(.copy(13))
                            .foregroundStyle(Color.creamDim)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                knob
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
    }

    private var knob: some View {
        ZStack(alignment: isOn ? .trailing : .leading) {
            Capsule()
                .fill(isOn ? tint : Color.nightDeep.opacity(0.7))
                .overlay { Capsule().strokeBorder(Color.cream.opacity(0.15), lineWidth: 1) }
                .frame(width: 54, height: 32)
            Circle()
                .fill(Color.cream)
                .overlay {
                    Image(systemName: isOn ? "bell.fill" : "bell.slash.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(isOn ? tint : Color.muted)
                }
                .frame(width: 26, height: 26)
                .padding(3)
                .shadow(color: Color.nightDeep.opacity(0.4), radius: 3, y: 2)
        }
    }
}
