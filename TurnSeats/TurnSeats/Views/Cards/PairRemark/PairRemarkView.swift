import SwiftUI

struct PairRemarkView: View {
    @State private var viewModel: PairRemarkViewModel
    @Environment(\.dismiss) private var dismiss

    init(remark: PairRemark?) {
        _viewModel = State(initialValue: PairRemarkViewModel(remark: remark))
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: "Who gets along", title: viewModel.title, tint: .lilac) {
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
                Text(viewModel.preview)
                    .font(.display(24))
                    .foregroundStyle(Color.cream)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .glassPanel(radius: 24, tint: .plumRaised, glow: .lilac)
                strip(title: "First guest", selected: viewModel.first, excluded: nil, action: viewModel.pickFirst)
                HStack(spacing: 10) {
                    ForEach(viewModel.kinds) { kind in
                        ChipButton(title: kind.title, isOn: viewModel.kind == kind, tint: .lilac) {
                            viewModel.setKind(kind)
                        }
                    }
                }
                strip(title: "Second guest", selected: viewModel.second, excluded: viewModel.first, action: viewModel.pickSecond)
                FestiveField(title: "Because", prompt: "They finish each other's toasts", text: $viewModel.reason, multiline: true, tint: .lilac)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private func strip(title: String, selected: String?, excluded: String?, action: @escaping (String) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .eyebrow()
            ScrollView(.horizontal) {
                HStack(spacing: 12) {
                    ForEach(viewModel.guests.filter { $0.id != excluded }) { guest in
                        Button {
                            action(guest.id)
                        } label: {
                            VStack(spacing: 5) {
                                SealMonogram(letter: guest.initial, tint: guest.seal, size: 40, isGhost: selected != guest.id)
                                Text(guest.firstName)
                                    .font(.label(11))
                                    .foregroundStyle(selected == guest.id ? Color.cream : Color.creamDim)
                                    .fixedSize()
                            }
                        }
                        .buttonStyle(PressableStyle(scale: 0.9))
                    }
                }
                .padding(.vertical, 4)
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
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
            Button("Keep the remark") {
                viewModel.save { dismiss() }
            }
            .buttonStyle(LanternButtonStyle(tint: .grape, deep: Color.grape.opacity(0.7)))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}
