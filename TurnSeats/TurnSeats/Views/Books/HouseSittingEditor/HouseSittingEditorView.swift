import SwiftUI

struct HouseSittingEditorView: View {
    @State private var viewModel: HouseSittingEditorViewModel
    @Environment(\.dismiss) private var dismiss

    init(sitting: Sitting?) {
        _viewModel = State(initialValue: HouseSittingEditorViewModel(sitting: sitting))
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            content
            saveBar
        }
        .screenBackground(.backgroundSheet)
        .festiveAlert($viewModel.alert)
    }

    private var header: some View {
        SheetHeader(eyebrow: "House Book", title: viewModel.headerTitle, tint: .gold) {
            dismiss()
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                FestiveField(title: "Name of the sitting", prompt: "Grandma's Corner", text: $viewModel.title, tint: .gold)
                chairsBlock
                guestsBlock
                orderBlock
                rulesBlock
                if !viewModel.suggestions.isEmpty {
                    suggestionsBlock
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var chairsBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "Chairs", tint: .gold)
            HStack(spacing: 10) {
                ForEach(viewModel.seatOptions, id: \.self) { count in
                    ChipButton(title: "\(count) chairs", isOn: viewModel.seatCount == count, tint: .gold) {
                        viewModel.setSeatCount(count)
                    }
                }
            }
        }
    }

    private var guestsBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "Guests", detail: viewModel.pickedLine, tint: .candy)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 10)], spacing: 10) {
                ForEach(viewModel.allGuests) { guest in
                    guestTile(guest)
                }
            }
        }
    }

    private func guestTile(_ guest: Guest) -> some View {
        let isOn = viewModel.isSelected(guest)
        return Button {
            viewModel.toggle(guest)
        } label: {
            VStack(spacing: 6) {
                SealMonogram(letter: guest.initial, tint: guest.seal, size: 36, isGhost: !isOn)
                Text(guest.name)
                    .font(.label(12))
                    .foregroundStyle(isOn ? Color.cream : Color.creamDim)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                if guest.isHouse {
                    Text(guest.speaksFirst ? "Speaks first" : "House guest")
                        .font(.copy(10))
                        .foregroundStyle(Color.gold)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 104)
            .padding(8)
            .background {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isOn ? guest.seal.color.opacity(0.2) : Color.plum.opacity(0.6))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(isOn ? guest.seal.color.opacity(0.8) : Color.cream.opacity(0.08), lineWidth: 1)
            }
        }
        .buttonStyle(PressableStyle(scale: 0.94))
    }

    @ViewBuilder
    private var orderBlock: some View {
        if !viewModel.selectedGuests.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionTitle(title: "Order at the door", tint: .frost)
                VStack(spacing: 8) {
                    ForEach(Array(viewModel.selectedGuests.enumerated()), id: \.element.id) { index, guest in
                        HStack(spacing: 12) {
                            Text("\(index + 1)")
                                .font(.face(.display, 16, relativeTo: .subheadline))
                                .foregroundStyle(Color.frost)
                                .frame(width: 24)
                            SealMonogram(letter: guest.initial, tint: guest.seal, size: 30)
                            Text(guest.name)
                                .font(.label(15))
                                .foregroundStyle(Color.cream)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                            Button {
                                viewModel.move(guest.id, by: -1)
                            } label: {
                                Image(systemName: "chevron.up")
                            }
                            .buttonStyle(OrbButtonStyle(size: 32))
                            .disabled(index == 0)
                            .opacity(index == 0 ? 0.35 : 1)
                            Button {
                                viewModel.move(guest.id, by: 1)
                            } label: {
                                Image(systemName: "chevron.down")
                            }
                            .buttonStyle(OrbButtonStyle(size: 32))
                            .disabled(index == viewModel.selectedGuests.count - 1)
                            .opacity(index == viewModel.selectedGuests.count - 1 ? 0.35 : 1)
                        }
                    }
                }
                .padding(14)
                .glassPanel(radius: 22)
            }
        }
    }

    private var rulesBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "Rules", detail: "\(viewModel.rules.count) written", tint: .gold)
            ForEach(viewModel.rules) { rule in
                HStack(alignment: .top, spacing: 10) {
                    Image(.starGold)
                        .resizable()
                        .frame(width: 14, height: 14)
                        .padding(.top, 3)
                    Text(viewModel.phrase(rule))
                        .font(.label(15))
                        .foregroundStyle(Color.cream)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Button {
                        viewModel.removeRule(rule)
                    } label: {
                        Image(systemName: "xmark")
                    }
                    .buttonStyle(OrbButtonStyle(tint: .berry, size: 30))
                }
                .padding(12)
                .glassPanel(radius: 18, tint: .plum)
            }
            composer
        }
    }

    private var composer: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                ForEach(RuleKind.allCases) { kind in
                    ChipButton(title: kind.title, isOn: viewModel.composerKind == kind, tint: .candy) {
                        viewModel.setKind(kind)
                    }
                }
            }
            Text("Who")
                .eyebrow()
            guestStrip(selected: viewModel.composerFirst, action: viewModel.pickFirst)
            if viewModel.composerKind.needsPartner {
                Text(viewModel.composerKind == .beside ? "Next to" : "Away from")
                    .eyebrow()
                guestStrip(selected: viewModel.composerSecond, excluded: viewModel.composerFirst, action: viewModel.pickSecond)
            }
            Text(viewModel.composerPreview)
                .font(.label(15))
                .foregroundStyle(viewModel.canAddRule ? Color.goldSoft : Color.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button("Add rule", action: viewModel.addRule)
                .buttonStyle(FrostButtonStyle(tint: .gold))
                .disabled(!viewModel.canAddRule)
        }
        .padding(16)
        .glassPanel(radius: 24, tint: .plumRaised, glow: .candy)
    }

    private func guestStrip(selected: String?, excluded: String? = nil, action: @escaping (String) -> Void) -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: 10) {
                if viewModel.selectedGuests.isEmpty {
                    Text("Pick guests above first")
                        .font(.copy(14))
                        .foregroundStyle(Color.muted)
                }
                ForEach(viewModel.selectedGuests.filter { $0.id != excluded }) { guest in
                    Button {
                        action(guest.id)
                    } label: {
                        VStack(spacing: 4) {
                            SealMonogram(letter: guest.initial, tint: guest.seal, size: 34, isGhost: selected != guest.id)
                            Text(guest.firstName)
                                .font(.label(11))
                                .foregroundStyle(selected == guest.id ? Color.cream : Color.creamDim)
                                .fixedSize()
                        }
                    }
                    .buttonStyle(PressableStyle(scale: 0.9))
                }
            }
            .padding(.vertical, 2)
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }

    private var suggestionsBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "From your pair remarks", tint: .lilac)
            ForEach(viewModel.suggestions) { remark in
                Button {
                    viewModel.askSuggestion(remark)
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "lightbulb.fill")
                            .foregroundStyle(Color.lilac)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(viewModel.suggestionText(remark))
                                .font(.label(15))
                                .foregroundStyle(Color.cream)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(remark.reason)
                                .font(.copy(13))
                                .foregroundStyle(Color.creamDim)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(Color.lilac)
                    }
                    .padding(14)
                    .glassPanel(radius: 18, tint: .plum, glow: .lilac)
                }
                .buttonStyle(PressableStyle())
            }
        }
    }

    private var saveBar: some View {
        Button(viewModel.isEditing ? "Keep the changes" : "Put it on the shelf") {
            viewModel.save { dismiss() }
        }
        .buttonStyle(LanternButtonStyle(tint: .gold, deep: Color.gold.opacity(0.75), ink: .nightDeep))
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}
