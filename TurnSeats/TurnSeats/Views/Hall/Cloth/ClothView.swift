import SwiftUI

struct ClothView: View {
    @State private var viewModel = ClothViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: "Dress the table", title: "Cloth", tint: .candy) {
                dismiss()
            }
            content
        }
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 18) {
                TableBoard(layout: viewModel.layout, seats: viewModel.previewSeats, cloth: viewModel.selected, scale: 0.85, showsNames: false)
                    .frame(maxWidth: .infinity)
                    .id(viewModel.selected)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                ForEach(viewModel.styles) { style in
                    option(style)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
        .scrollIndicators(.hidden)
    }

    private func option(_ style: ClothStyle) -> some View {
        let isOn = viewModel.selected == style
        return Button {
            viewModel.select(style)
        } label: {
            HStack(spacing: 14) {
                Image(image(for: style))
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                VStack(alignment: .leading, spacing: 4) {
                    Text(style.title)
                        .font(.label(17))
                        .foregroundStyle(Color.cream)
                    Text(style.detail)
                        .font(.copy(13))
                        .foregroundStyle(Color.creamDim)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(isOn ? Color.candy : Color.muted)
            }
            .padding(16)
            .glassPanel(radius: 22, tint: isOn ? .plumRaised : .plum, glow: isOn ? .candy : nil)
        }
        .buttonStyle(PressableStyle())
    }

    private func image(for style: ClothStyle) -> ImageResource {
        switch style {
        case .garland: .bauble
        case .candles: .candle
        case .frost: .snowflake
        }
    }
}
