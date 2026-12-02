import SwiftUI

struct RuleToyView: View {
    @State private var viewModel = RuleToyViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: "Practice table · no score", title: "Rule toy", tint: .frost) {
                dismiss()
            }
            content
        }
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 18) {
                tokens
                TableBoard(layout: viewModel.layout, seats: viewModel.seats, cloth: .frost, onTap: viewModel.tap)
                    .frame(maxWidth: .infinity)
                reading
                Button("Clear the toy table", action: viewModel.reset)
                    .buttonStyle(FrostButtonStyle(tint: .frost))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
        .scrollIndicators(.hidden)
    }

    private var tokens: some View {
        HStack(spacing: 14) {
            Text("Next chip")
                .eyebrow()
            ForEach(RuleToyViewModel.Token.allCases) { token in
                Button {
                    viewModel.choose(token)
                } label: {
                    SealMonogram(letter: token.rawValue, tint: token.seal, size: 42, isGhost: viewModel.active != token)
                        .scaleEffect(viewModel.active == token ? 1.08 : 1)
                }
                .buttonStyle(PressableStyle(scale: 0.9))
            }
            Spacer()
        }
        .padding(14)
        .glassPanel(radius: 22, tint: .plum)
    }

    private var reading: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(viewModel.lines.enumerated()), id: \.offset) { _, line in
                HStack(spacing: 10) {
                    Circle().fill(line.1).frame(width: 8, height: 8)
                    Text(line.0)
                        .font(.face(.display, 18, relativeTo: .headline))
                        .foregroundStyle(line.1)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Text("Head touches the first chair on each long side, so corners count as beside.")
                .font(.copy(13))
                .foregroundStyle(Color.creamDim)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassPanel(radius: 22, tint: .plumRaised, glow: .frost)
        .animation(.easeInOut(duration: 0.25), value: viewModel.lines.map(\.0))
    }
}
