import SwiftUI

struct CardEditorView: View {
    @State private var viewModel: CardEditorViewModel
    @Environment(\.dismiss) private var dismiss

    init(guest: Guest?) {
        _viewModel = State(initialValue: CardEditorViewModel(guest: guest))
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: viewModel.eyebrow, title: viewModel.title, tint: .frost) {
                dismiss()
            }
            content
            actions
        }
        .festiveAlert($viewModel.alert)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                preview
                FestiveField(title: "Name", prompt: "Rosa Lindqvist", text: $viewModel.name, tint: .frost)
                FestiveField(title: "Manner", prompt: "Saves a seat for the cat", text: $viewModel.manner, multiline: true, tint: .frost)
                FestiveField(title: "Monogram letter", prompt: "R", text: $viewModel.monogram, tint: .frost)
                    .onChange(of: viewModel.monogram) { _, _ in
                        viewModel.limitMonogram()
                    }
                sealPicker
                if viewModel.isHouse {
                    FestiveToggle(
                        title: "Speaks first",
                        detail: "Placed at the front of the door queue when you add this guest to a House Book sitting.",
                        isOn: $viewModel.speaksFirst,
                        tint: .candy
                    )
                    .padding(16)
                    .glassPanel(radius: 20, tint: .plum)
                }
                if viewModel.canRestore {
                    Button("Restore the printed card", action: viewModel.restore)
                        .buttonStyle(FrostButtonStyle(tint: .goldSoft))
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var preview: some View {
        HStack {
            Spacer()
            VStack(spacing: 10) {
                SealMonogram(letter: viewModel.previewLetter, tint: viewModel.seal, size: 64)
                Text(viewModel.previewName)
                    .font(.face(.display, 22, relativeTo: .headline))
                    .foregroundStyle(Color.nightDeep)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Text(viewModel.previewManner)
                    .font(.copy(14))
                    .foregroundStyle(Color.plum.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(20)
            .frame(width: 250)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.cream)
            }
            .overlay(alignment: .top) {
                UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous)
                    .fill(viewModel.seal.color)
                    .frame(height: 10)
            }
            .rotationEffect(.degrees(-2))
            .shadow(color: viewModel.seal.color.opacity(0.4), radius: 18, y: 10)
            Spacer()
        }
        .padding(.vertical, 8)
    }

    private var sealPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Wax seal")
                .eyebrow()
            HStack(spacing: 14) {
                ForEach(SealTint.allCases) { tint in
                    Button {
                        viewModel.pick(tint)
                    } label: {
                        Circle()
                            .fill(tint.color)
                            .frame(width: 40, height: 40)
                            .overlay {
                                Circle()
                                    .strokeBorder(Color.cream, lineWidth: viewModel.seal == tint ? 3 : 0)
                                    .padding(-5)
                            }
                            .shadow(color: tint.color.opacity(0.5), radius: viewModel.seal == tint ? 10 : 0)
                    }
                    .buttonStyle(PressableStyle(scale: 0.88))
                }
            }
            Text(viewModel.seal.title)
                .font(.label(13))
                .foregroundStyle(viewModel.seal.color)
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
            Button(viewModel.isNew ? "Set the card down" : "Keep the card") {
                viewModel.save { dismiss() }
            }
            .buttonStyle(LanternButtonStyle(tint: .frost, deep: Color.frost.opacity(0.7), ink: .nightDeep))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}
