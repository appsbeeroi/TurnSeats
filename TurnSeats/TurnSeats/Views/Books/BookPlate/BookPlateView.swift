import SwiftUI

struct BookPlateView: View {
    @State private var viewModel: BookPlateViewModel
    @Environment(\.dismiss) private var dismiss

    init(bookID: String) {
        _viewModel = State(initialValue: BookPlateViewModel(bookID: bookID))
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            content
        }
        .screenBackground(.backgroundMain)
        .sheet(item: $viewModel.brief) { sitting in
            SittingBriefView(sittingID: sitting.id) {
                viewModel.brief = nil
                dismiss()
                viewModel.goToRound()
            }
            .presentationDetents([.large])
            .festiveSheet()
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.down")
            }
            .buttonStyle(OrbButtonStyle(size: 42))
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.starsLine)
                    .eyebrow(viewModel.tint)
                Text(viewModel.title)
                    .font(.display(30))
                    .foregroundStyle(Color.cream)
                    .fixedSize(horizontal: false, vertical: true)
                Text(viewModel.subtitle)
                    .font(.copy(14))
                    .foregroundStyle(Color.creamDim)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 12)
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 18) {
                if let next = viewModel.nextUp {
                    nextCard(next)
                }
                grid
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
        .scrollIndicators(.hidden)
    }

    private func nextCard(_ sitting: Sitting) -> some View {
        Button {
            viewModel.openBrief(sitting)
        } label: {
            HStack(spacing: 14) {
                Image(.candle)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 44)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Seat the next one")
                        .eyebrow(.gold)
                    Text(sitting.title)
                        .font(.face(.display, 20, relativeTo: .headline))
                        .foregroundStyle(Color.cream)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "arrow.right")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.nightDeep)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color.gold))
            }
            .padding(16)
            .glassPanel(radius: 24, tint: .plumRaised, glow: .gold)
        }
        .buttonStyle(PressableStyle())
    }

    private var grid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
            ForEach(viewModel.sittings) { sitting in
                ticket(sitting)
            }
        }
    }

    private func ticket(_ sitting: Sitting) -> some View {
        let record = viewModel.record(sitting)
        return Button {
            viewModel.openBrief(sitting)
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(String(format: "%02d", viewModel.number(sitting)))
                        .font(.display(26))
                        .foregroundStyle(viewModel.tint)
                    Spacer()
                    if viewModel.isCurrent(sitting) {
                        Circle()
                            .fill(Color.candy)
                            .frame(width: 8, height: 8)
                            .shadow(color: Color.candy, radius: 4)
                    }
                }
                Text(sitting.title)
                    .font(.label(16))
                    .foregroundStyle(Color.cream)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Spacer(minLength: 0)
                ticketPerforation
                HStack {
                    Text("\(sitting.seatCount) chairs · \(sitting.rules.count) rules")
                        .font(.copy(12))
                        .foregroundStyle(Color.creamDim)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 2)
                }
                StarRow(filled: record.stars, size: 15)
            }
            .padding(14)
            .frame(minHeight: 176, alignment: .topLeading)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.plum.opacity(0.85))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(record.stars == 3 ? Color.gold.opacity(0.6) : Color.cream.opacity(0.1), lineWidth: 1)
            }
        }
        .buttonStyle(PressableStyle(scale: 0.95))
    }

    private var ticketPerforation: some View {
        Line()
            .stroke(Color.cream.opacity(0.2), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            .frame(height: 1)
    }
}

private struct Line: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}
