import SwiftUI

struct BellsView: View {
    @State private var viewModel = BellsViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: viewModel.summary, title: "Bells", tint: .gold) {
                dismiss()
            }
            content
        }
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 14) {
                FestiveToggle(
                    title: "Silence the house",
                    detail: "Turns every sound off at once. Your choices below are kept.",
                    isOn: $viewModel.isMuted,
                    tint: .berry
                )
                .padding(16)
                .glassPanel(radius: 22, tint: .plumRaised, glow: .berry)
                VStack(spacing: 0) {
                    ForEach(viewModel.cues) { cue in
                        cueRow(cue)
                        if cue != viewModel.cues.last {
                            Rectangle()
                                .fill(Color.cream.opacity(0.06))
                                .frame(height: 1)
                                .padding(.leading, 62)
                        }
                    }
                }
                .padding(.vertical, 6)
                .glassPanel(radius: 24)
                .opacity(viewModel.isMuted ? 0.45 : 1)
                .allowsHitTesting(!viewModel.isMuted)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
        .scrollIndicators(.hidden)
    }

    private func cueRow(_ cue: SoundCue) -> some View {
        HStack(spacing: 12) {
            Button {
                viewModel.preview(cue)
            } label: {
                Image(systemName: "play.fill")
            }
            .buttonStyle(OrbButtonStyle(tint: .gold, size: 38))
            FestiveToggle(title: cue.title, detail: cue.detail, isOn: viewModel.binding(for: cue), tint: .spruce)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }
}
