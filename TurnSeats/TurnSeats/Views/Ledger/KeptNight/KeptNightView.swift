import SwiftUI

struct KeptNightView: View {
    @State private var viewModel: KeptNightViewModel
    @Environment(\.dismiss) private var dismiss

    init(nightID: UUID) {
        _viewModel = State(initialValue: KeptNightViewModel(nightID: nightID))
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: viewModel.night?.bookTitle ?? "Ledger", title: viewModel.night?.sittingTitle ?? "Kept night", tint: .lilac) {
                dismiss()
            }
            content
        }
        .overlay { replacement }
        .festiveAlert($viewModel.alert)
        .sheet(item: $viewModel.compareSelection) { selection in
            CompareView(nightID: selection.id)
                .presentationDetents([.large])
                .festiveSheet()
        }
    }

    private var content: some View {
        ScrollView {
            if let night = viewModel.night {
                VStack(alignment: .leading, spacing: 18) {
                    summary(night)
                    TableBoard(layout: viewModel.layout, seats: viewModel.seats, cloth: .garland, scale: 0.82)
                        .frame(maxWidth: .infinity)
                    rules(night)
                    editor
                    tools
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private func summary(_ night: KeptNight) -> some View {
        HStack(alignment: .center, spacing: 14) {
            StarRow(filled: night.stars, size: 26, spacing: 4)
            VStack(alignment: .leading, spacing: 4) {
                Text("\(night.moves) moves · attempt \(night.attempts)")
                    .font(.label(15))
                    .foregroundStyle(Color.cream)
                Text(viewModel.dateLine)
                    .font(.copy(13))
                    .foregroundStyle(Color.creamDim)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .glassPanel(radius: 22, tint: .plumRaised, glow: .gold)
    }

    private func rules(_ night: KeptNight) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title: "Rules kept", tint: .spruce)
            ForEach(night.rules, id: \.self) { rule in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.spruce)
                    Text(rule)
                        .font(.label(14))
                        .foregroundStyle(Color.cream)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassPanel(radius: 22)
    }

    private var editor: some View {
        VStack(alignment: .leading, spacing: 14) {
            FestiveField(title: "Toast", prompt: "To a table with no empty chair", text: $viewModel.toast, multiline: true, tint: .gold)
            FestiveField(title: "Personal note", prompt: "Next time put Hugo at the Foot", text: $viewModel.note, multiline: true, tint: .lilac)
            Button(viewModel.isSaved && !viewModel.hasChanges ? "Written in the Ledger" : "Write it in", action: viewModel.save)
                .buttonStyle(LanternButtonStyle(tint: .grape, deep: Color.grape.opacity(0.7)))
                .disabled(!viewModel.hasChanges)
        }
    }

    private var tools: some View {
        HStack(spacing: 10) {
            Button {
                viewModel.togglePin()
            } label: {
                Label(viewModel.isPinned ? "Unpin" : "Pin to mantel", systemImage: viewModel.isPinned ? "pin.slash" : "pin")
            }
            .buttonStyle(FrostButtonStyle(tint: .gold))
            Button {
                viewModel.compare()
            } label: {
                Label("Compare", systemImage: "rectangle.split.2x1")
            }
            .buttonStyle(FrostButtonStyle(tint: .frost))
            Button {
                viewModel.askDelete { dismiss() }
            } label: {
                Image(systemName: "trash")
            }
            .buttonStyle(OrbButtonStyle(tint: .berry, size: 50))
        }
    }

    @ViewBuilder
    private var replacement: some View {
        if viewModel.isChoosingReplacement {
            ZStack {
                Color.nightDeep.opacity(0.75)
                    .ignoresSafeArea()
                    .onTapGesture(perform: viewModel.cancelReplacement)
                VStack(alignment: .leading, spacing: 14) {
                    Text("The mantel holds three")
                        .font(.face(.display, 22, relativeTo: .title3))
                        .foregroundStyle(Color.cream)
                    Text("Choose the night that steps down to make room.")
                        .font(.copy(15))
                        .foregroundStyle(Color.creamDim)
                        .fixedSize(horizontal: false, vertical: true)
                    ForEach(viewModel.pinned) { night in
                        Button {
                            viewModel.replace(night)
                        } label: {
                            HStack(spacing: 12) {
                                StarRow(filled: night.stars, size: 14)
                                Text(night.sittingTitle)
                                    .font(.label(15))
                                    .foregroundStyle(Color.cream)
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 0)
                                Image(systemName: "arrow.left.arrow.right")
                                    .foregroundStyle(Color.gold)
                            }
                            .padding(14)
                            .glassPanel(radius: 18, tint: .plum)
                        }
                        .buttonStyle(PressableStyle())
                    }
                    Button("Keep the mantel as it is", action: viewModel.cancelReplacement)
                        .buttonStyle(FrostButtonStyle(tint: .creamDim))
                }
                .padding(20)
                .glassPanel(radius: 30, tint: .plumRaised, glow: .gold)
                .padding(.horizontal, 24)
            }
            .transition(.opacity)
        }
    }
}
