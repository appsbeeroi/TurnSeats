import SwiftUI

struct RuleCardView: View {
    @State private var viewModel: RuleCardViewModel
    @Environment(\.dismiss) private var dismiss

    init(sittingID: String, rule: SeatRule) {
        _viewModel = State(initialValue: RuleCardViewModel(sittingID: sittingID, rule: rule))
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: viewModel.rule.kind.title, title: "Rule card", tint: viewModel.statusTint) {
                dismiss()
            }
            content
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                phraseCard
                noteCard
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var phraseCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: -8) {
                ForEach(viewModel.guests) { guest in
                    SealMonogram(letter: guest.initial, tint: guest.seal, size: 46)
                }
            }
            Text(viewModel.phrase)
                .font(.display(24))
                .foregroundStyle(Color.cream)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                Circle().fill(viewModel.statusTint).frame(width: 8, height: 8)
                Text(viewModel.statusTitle)
                    .font(.label(14))
                    .foregroundStyle(viewModel.statusTint)
            }
            Text(viewModel.explanation)
                .font(.copy(15))
                .foregroundStyle(Color.creamDim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassPanel(radius: 26, tint: .plumRaised, glow: viewModel.statusTint)
    }

    private var noteCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            FestiveField(title: "I'll remember", prompt: "Owen fits on Left 2 when Mara takes Head", text: $viewModel.note, multiline: true, tint: .lilac)
            HStack(spacing: 10) {
                Button(viewModel.isSaved ? "Note kept" : "Keep the note", action: viewModel.save)
                    .buttonStyle(LanternButtonStyle(tint: .grape, deep: Color.grape.opacity(0.7)))
                if viewModel.hasStoredNote {
                    Button("Erase", action: viewModel.erase)
                        .buttonStyle(FrostButtonStyle(tint: .candySoft, compact: true))
                }
            }
            Text("Notes stay with this rule on this sitting, attempt after attempt.")
                .font(.copy(13))
                .foregroundStyle(Color.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
