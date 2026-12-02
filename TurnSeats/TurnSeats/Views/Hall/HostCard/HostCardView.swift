import SwiftUI

struct HostCardView: View {
    @State private var viewModel = HostCardViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: "Written on the door", title: "Host card", tint: .berry) {
                dismiss()
            }
            content
            saveButton
        }
        .festiveAlert($viewModel.alert)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                preview
                FestiveField(title: "House name", prompt: "The Winter House", text: $viewModel.houseName, tint: .candy)
                FestiveField(title: "Host", prompt: "Who keeps the seating plan", text: $viewModel.hostName, tint: .candy)
                FestiveField(title: "Midnight line", prompt: "Shown under every round title", text: $viewModel.midnightLine, multiline: true, tint: .candy)
                ideas
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var preview: some View {
        VStack(spacing: 10) {
            Image(.waxSeal)
                .resizable()
                .frame(width: 54, height: 54)
            Text(viewModel.previewHouse)
                .font(.display(26))
                .foregroundStyle(Color.nightDeep)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text("Hosted by \(viewModel.previewHost)")
                .font(.label(14))
                .foregroundStyle(Color.berry)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(viewModel.previewLine)
                .font(.face(.displayRegular, 15, relativeTo: .body))
                .italic()
                .foregroundStyle(Color.plum.opacity(0.75))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(LinearGradient(colors: [Color.cream, Color.goldSoft], startPoint: .top, endPoint: .bottom))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(Color.gold, style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                .padding(6)
        }
        .shadow(color: Color.gold.opacity(0.3), radius: 18, y: 8)
    }

    private var ideas: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Lines other hosts like")
                .eyebrow()
            ForEach(viewModel.lineIdeas, id: \.self) { idea in
                Button {
                    viewModel.useIdea(idea)
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "quote.opening")
                            .foregroundStyle(Color.candy)
                        Text(idea)
                            .font(.label(14))
                            .foregroundStyle(Color.cream)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(12)
                    .glassPanel(radius: 16, tint: .plum)
                }
                .buttonStyle(PressableStyle())
            }
        }
    }

    private var saveButton: some View {
        Button("Keep the card") {
            viewModel.save { dismiss() }
        }
        .buttonStyle(LanternButtonStyle())
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}
