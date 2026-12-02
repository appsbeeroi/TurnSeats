import SwiftUI

struct SlipEditorView: View {
    @State private var viewModel: SlipEditorViewModel
    @Environment(\.dismiss) private var dismiss

    init(slip: PaperSlip?) {
        _viewModel = State(initialValue: SlipEditorViewModel(slip: slip))
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: "Ledger", title: viewModel.title, tint: viewModel.tint.color) {
                dismiss()
            }
            content
            actions
        }
        .festiveAlert($viewModel.alert)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                paper
                tints
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var paper: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("A line for later")
                .eyebrow(viewModel.tint.color)
            TextField("", text: $viewModel.text, prompt: Text("Put Celia on the Head next year").foregroundStyle(Color.plum.opacity(0.45)), axis: .vertical)
                .font(.face(.displayMedium, 19, relativeTo: .body))
                .foregroundStyle(Color.nightDeep)
                .tint(viewModel.tint.color)
                .frame(minHeight: 110, alignment: .topLeading)
        }
        .padding(18)
        .background {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.cream)
        }
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(viewModel.tint.color)
                .frame(width: 5)
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 18, bottomLeadingRadius: 18, style: .continuous))
        }
        .rotationEffect(.degrees(-1))
        .shadow(color: viewModel.tint.color.opacity(0.35), radius: 16, y: 8)
        .padding(.vertical, 6)
    }

    private var tints: some View {
        HStack(spacing: 14) {
            ForEach(SealTint.allCases) { tint in
                Button {
                    viewModel.pick(tint)
                } label: {
                    Circle()
                        .fill(tint.color)
                        .frame(width: 34, height: 34)
                        .overlay {
                            Circle()
                                .strokeBorder(Color.cream, lineWidth: viewModel.tint == tint ? 3 : 0)
                                .padding(-5)
                        }
                }
                .buttonStyle(PressableStyle(scale: 0.88))
            }
        }
    }

    private var actions: some View {
        HStack(spacing: 10) {
            if viewModel.canDelete {
                Button {
                    viewModel.askDelete { dismiss() }
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(OrbButtonStyle(tint: .berry, size: 54))
            }
            Button("Pin the slip in the Ledger") {
                viewModel.save { dismiss() }
            }
            .buttonStyle(LanternButtonStyle(tint: .grape, deep: Color.grape.opacity(0.7)))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}
