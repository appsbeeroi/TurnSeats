import SwiftUI

struct BooksView: View {
    @State private var viewModel = BooksViewModel()

    var body: some View {
        VStack(spacing: 0) {
            header
            content
        }
        .fullScreenCover(item: $viewModel.openedBook) { book in
            BookPlateView(bookID: book.id)
        }
        .fullScreenCover(isPresented: $viewModel.isHouseOpen) {
            HouseBookView()
        }
    }

    private var header: some View {
        ScreenHeader(eyebrow: "The shelf", title: "Books", subtitle: viewModel.subtitle, tint: .gold) {
            Image(.waxSeal)
                .resizable()
                .frame(width: 46, height: 46)
                .rotationEffect(.degrees(-10))
                .shadow(color: Color.candy.opacity(0.5), radius: 10)
        }
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 16) {
                housePlate
                ForEach(viewModel.shelf) { book in
                    bookPlate(book)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
            .padding(.bottom, 28)
            .animation(.spring(response: 0.5, dampingFraction: 0.82), value: viewModel.shelf.map(\.id))
        }
        .scrollIndicators(.hidden)
    }

    private var housePlate: some View {
        Button(action: viewModel.openHouse) {
            HStack(alignment: .top, spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(LinearGradient(colors: [Color.goldSoft, Color.gold], startPoint: .top, endPoint: .bottom))
                    Image(.tabRoundFill)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(Color.nightDeep)
                        .padding(12)
                }
                .frame(width: 58, height: 72)
                VStack(alignment: .leading, spacing: 6) {
                    Text("Your own sittings")
                        .eyebrow(.gold)
                    Text("House Book")
                        .font(.display(24))
                        .foregroundStyle(Color.cream)
                    Text("Tables you write yourself with your house guests and your own rules.")
                        .font(.copy(14))
                        .foregroundStyle(Color.creamDim)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 8) {
                        tag("\(viewModel.houseCount) on the shelf", tint: .gold)
                        if viewModel.foldedCount > 0 {
                            tag("\(viewModel.foldedCount) folded", tint: .lilac)
                        }
                        tag("\(viewModel.houseGuestsCount) house guests", tint: .frost)
                    }
                    .padding(.top, 4)
                }
                Spacer(minLength: 0)
            }
            .padding(18)
            .background {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color.plum.opacity(0.8))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(Color.gold.opacity(0.7), style: StrokeStyle(lineWidth: 1.4, dash: [6, 5]))
            }
            .shadow(color: Color.gold.opacity(0.18), radius: 18, y: 8)
        }
        .buttonStyle(PressableStyle())
    }

    private func tag(_ text: String, tint: Color) -> some View {
        Text(text)
            .font(.label(12))
            .foregroundStyle(tint)
            .fixedSize()
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(tint.opacity(0.14)))
    }

    private func bookPlate(_ book: Book) -> some View {
        let locked = viewModel.isLocked(book)
        return Button {
            viewModel.open(book)
        } label: {
            HStack(alignment: .top, spacing: 0) {
                spine(book, locked: locked)
                VStack(alignment: .leading, spacing: 10) {
                    plateTop(book, locked: locked)
                    Text(book.subtitle)
                        .font(.copy(14))
                        .foregroundStyle(Color.creamDim)
                        .fixedSize(horizontal: false, vertical: true)
                    if locked {
                        Text("Sealed with wax until the book before it shines")
                            .font(.label(13))
                            .foregroundStyle(Color.candySoft)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        sittingDots(book)
                        progressBar(book)
                    }
                }
                .padding(16)
            }
            .background {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color.plum.opacity(locked ? 0.55 : 0.85))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(book.ribbon.color.opacity(viewModel.isCurrent(book) ? 0.8 : 0.22), lineWidth: viewModel.isCurrent(book) ? 1.5 : 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .shadow(color: Color.nightDeep.opacity(0.5), radius: 14, y: 8)
            .saturation(locked ? 0.35 : 1)
        }
        .buttonStyle(PressableStyle())
        .overlay(alignment: .topTrailing) {
            if !locked {
                Button {
                    viewModel.togglePin(book)
                } label: {
                    Image(systemName: viewModel.isPinned(book) ? "pin.fill" : "pin")
                }
                .buttonStyle(OrbButtonStyle(tint: viewModel.isPinned(book) ? .gold : .creamDim, size: 36))
                .padding(14)
            }
        }
    }

    private func spine(_ book: Book, locked: Bool) -> some View {
        ZStack(alignment: .top) {
            LinearGradient(colors: [book.ribbon.color, book.ribbon.color.opacity(0.55)], startPoint: .top, endPoint: .bottom)
            VStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { _ in
                    Capsule().fill(Color.white.opacity(0.35)).frame(width: 18, height: 2)
                }
            }
            .padding(.top, 18)
            if locked {
                Image(.waxSeal)
                    .resizable()
                    .frame(width: 40, height: 40)
                    .padding(.top, 44)
            }
        }
        .frame(width: 44)
    }

    private func plateTop(_ book: Book, locked: Bool) -> some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(viewModel.seatRange(book))
                        .eyebrow(book.ribbon.color)
                    if viewModel.isPinned(book) {
                        Text("Pinned")
                            .eyebrow(.gold)
                    }
                }
                Text(book.title)
                    .font(.display(23))
                    .foregroundStyle(Color.cream)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: locked ? 4 : 44)
        }
    }

    private func sittingDots(_ book: Book) -> some View {
        HStack(spacing: 6) {
            ForEach(book.sittings) { sitting in
                let stars = viewModel.starsFor(sitting)
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(stars == 0 ? Color.plumRaised : stars == 3 ? Color.gold : book.ribbon.color.opacity(0.4 + Double(stars) * 0.2))
                    .frame(height: 8)
            }
        }
    }

    private func progressBar(_ book: Book) -> some View {
        HStack(spacing: 8) {
            Image(.starGold)
                .resizable()
                .frame(width: 16, height: 16)
            Text("\(viewModel.stars(book)) of \(viewModel.maxStars(book)) stars")
                .font(.label(13))
                .foregroundStyle(Color.goldSoft)
                .monospacedDigit()
            Spacer()
            Text("\(book.sittings.count) sittings")
                .font(.label(13))
                .foregroundStyle(Color.creamDim)
        }
    }
}
