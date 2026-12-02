import SwiftUI

struct TableSeatItem: Identifiable, Hashable {
    enum Accent: Hashable {
        case none
        case lastSeated
        case broken
        case kept
    }

    let id: Int
    var letter: String?
    var name: String?
    var seal: SealTint?
    var ghostLetter: String?
    var ghostSeal: SealTint?
    var accent: Accent = .none
}

struct TableBoard: View {
    let layout: TableLayout
    let seats: [TableSeatItem]
    var cloth: ClothStyle = .garland
    var scale: CGFloat = 1
    var showsNames = true
    var showsEndLabels = true
    var onTap: ((Int) -> Void)?
    var onLongPress: ((Int) -> Void)?

    @State private var twinkle = false

    private var chair: CGFloat { 50 * scale }
    private var gap: CGFloat { 12 * scale }
    private var nameHeight: CGFloat { showsNames ? 20 * scale : 0 }
    private var rowSpacing: CGFloat { (showsNames ? 78 : 60) * scale }
    private var tableWidth: CGFloat { 124 * scale }
    private var tableHeight: CGFloat { CGFloat(layout.side) * rowSpacing + 20 * scale }
    private var width: CGFloat { tableWidth + 2 * (gap + chair) + 2 * 36 * scale }
    private var height: CGFloat { tableHeight + 2 * (gap + chair + nameHeight) }
    private var tableTop: CGFloat { nameHeight + chair + gap }

    var body: some View {
        ZStack(alignment: .topLeading) {
            table
                .position(x: width / 2, y: tableTop + tableHeight / 2)
            ForEach(seats) { seat in
                seatView(seat)
                    .position(center(for: seat.id))
            }
        }
        .frame(width: width, height: height)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                twinkle = true
            }
        }
    }

    private var table: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 34 * scale, style: .continuous)
                .fill(Color.nightDeep.opacity(0.55))
                .offset(y: 10 * scale)
                .blur(radius: 14 * scale)
            RoundedRectangle(cornerRadius: 34 * scale, style: .continuous)
                .fill(LinearGradient(colors: [Color.cream, Color.lilac.opacity(0.85)], startPoint: .top, endPoint: .bottom))
            RoundedRectangle(cornerRadius: 34 * scale, style: .continuous)
                .strokeBorder(Color.white.opacity(0.6), lineWidth: 1)
            runner
            if showsEndLabels {
                endLabels
            }
            clothLayer
        }
        .frame(width: tableWidth, height: tableHeight)
    }

    private var runner: some View {
        Capsule(style: .continuous)
            .fill(LinearGradient(colors: [Color.candy, Color.berry], startPoint: .top, endPoint: .bottom))
            .frame(width: 26 * scale)
            .padding(.vertical, 18 * scale)
            .overlay {
                Capsule(style: .continuous)
                    .strokeBorder(Color.goldSoft.opacity(0.7), style: StrokeStyle(lineWidth: 1.2, dash: [3, 3]))
                    .frame(width: 20 * scale)
                    .padding(.vertical, 22 * scale)
            }
    }

    private var endLabels: some View {
        VStack {
            endTag("HEAD")
            Spacer()
            endTag("FOOT")
        }
        .padding(.vertical, 8 * scale)
    }

    private func endTag(_ text: String) -> some View {
        Text(text)
            .font(.face(.textBold, 9 * scale, relativeTo: .caption2))
            .tracking(1.4)
            .foregroundStyle(Color.nightDeep)
            .padding(.horizontal, 7 * scale)
            .padding(.vertical, 3 * scale)
            .background(Capsule().fill(Color.gold))
            .fixedSize()
    }

    @ViewBuilder
    private var clothLayer: some View {
        switch cloth {
        case .garland:
            RoundedRectangle(cornerRadius: 38 * scale, style: .continuous)
                .stroke(
                    AngularGradient(colors: [.gold, .candy, .frost, .lilac, .gold], center: .center),
                    style: StrokeStyle(lineWidth: 4 * scale, lineCap: .round, dash: [0.1, 12 * scale], dashPhase: twinkle ? 12 * scale : 0)
                )
                .padding(-7 * scale)
                .shadow(color: Color.gold.opacity(twinkle ? 0.9 : 0.4), radius: 6 * scale)
        case .candles:
            VStack {
                Image(.candle).resizable().scaledToFit().frame(height: 34 * scale)
                Spacer()
                Image(.candle).resizable().scaledToFit().frame(height: 34 * scale)
            }
            .padding(.vertical, 30 * scale)
            .opacity(layout.side > 1 ? 1 : 0)
            .shadow(color: Color.gold.opacity(twinkle ? 0.8 : 0.3), radius: 10 * scale)
        case .frost:
            ZStack {
                RoundedRectangle(cornerRadius: 38 * scale, style: .continuous)
                    .strokeBorder(Color.frost.opacity(0.85), lineWidth: 2.5 * scale)
                    .padding(-6 * scale)
                    .shadow(color: Color.frost.opacity(twinkle ? 0.8 : 0.3), radius: 8 * scale)
                VStack {
                    HStack { flake; Spacer(); flake }
                    Spacer()
                    HStack { flake; Spacer(); flake }
                }
                .padding(-12 * scale)
            }
        }
    }

    private var flake: some View {
        Image(.snowflake)
            .resizable()
            .scaledToFit()
            .frame(width: 18 * scale, height: 18 * scale)
            .rotationEffect(.degrees(twinkle ? 30 : 0))
    }

    private func center(for seat: Int) -> CGPoint {
        let side = tableWidth / 2 + gap + chair / 2
        let inset = (tableHeight - CGFloat(layout.side) * rowSpacing) / 2
        switch layout.gridPosition(for: seat) {
        case .head:
            return CGPoint(x: width / 2, y: nameHeight + chair / 2)
        case .foot:
            return CGPoint(x: width / 2, y: tableTop + tableHeight + gap + chair / 2)
        case .left(let row):
            return CGPoint(x: width / 2 - side, y: tableTop + inset + rowSpacing * (CGFloat(row) + 0.5) - nameHeight / 2 + 4 * scale)
        case .right(let row):
            return CGPoint(x: width / 2 + side, y: tableTop + inset + rowSpacing * (CGFloat(row) + 0.5) - nameHeight / 2 + 4 * scale)
        }
    }

    private func seatView(_ seat: TableSeatItem) -> some View {
        let isHead = layout.gridPosition(for: seat.id) == .head
        return VStack(spacing: 3 * scale) {
            if isHead { nameLabel(seat) }
            chairView(seat)
            if !isHead { nameLabel(seat) }
        }
        .frame(width: chair + 44 * scale)
        .contentShape(Rectangle())
        .onTapGesture {
            onTap?(seat.id)
        }
        .onLongPressGesture(minimumDuration: 0.35) {
            onLongPress?(seat.id)
        }
    }

    @ViewBuilder
    private func nameLabel(_ seat: TableSeatItem) -> some View {
        if showsNames {
            Text(seat.name ?? layout.label(for: seat.id))
                .font(.face(seat.name == nil ? .textMedium : .textBold, 11 * scale, relativeTo: .caption))
                .foregroundStyle(seat.name == nil ? Color.muted : Color.cream)
                .fixedSize()
                .frame(height: nameHeight - 3 * scale)
        }
    }

    private func chairView(_ seat: TableSeatItem) -> some View {
        ZStack {
            if let letter = seat.letter, let seal = seat.seal {
                SealMonogram(letter: letter, tint: seal, size: chair)
                    .transition(.scale(scale: 0.3).combined(with: .opacity))
            } else if let ghost = seat.ghostLetter, let seal = seat.ghostSeal {
                SealMonogram(letter: ghost, tint: seal, size: chair, isGhost: true)
            } else {
                emptyChair
            }
            accentRing(seat)
        }
        .frame(width: chair, height: chair)
        .overlay(alignment: .topTrailing) {
            if layout.isEdge(seat.id) {
                Image(.starGold)
                    .resizable()
                    .frame(width: 14 * scale, height: 14 * scale)
                    .offset(x: 3 * scale, y: -3 * scale)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.62), value: seat.letter)
    }

    private var emptyChair: some View {
        Circle()
            .fill(Color.plum.opacity(0.85))
            .overlay {
                Circle()
                    .strokeBorder(Color.cream.opacity(0.35), style: StrokeStyle(lineWidth: 1.4, dash: [4, 4]))
            }
            .overlay {
                Circle()
                    .fill(Color.cream.opacity(0.18))
                    .frame(width: chair * 0.22, height: chair * 0.22)
            }
    }

    @ViewBuilder
    private func accentRing(_ seat: TableSeatItem) -> some View {
        switch seat.accent {
        case .none:
            EmptyView()
        case .lastSeated:
            Circle()
                .strokeBorder(Color.gold, lineWidth: 2)
                .padding(-5 * scale)
                .opacity(twinkle ? 1 : 0.35)
        case .broken:
            Circle()
                .strokeBorder(Color.berry, lineWidth: 2.5)
                .padding(-5 * scale)
        case .kept:
            Circle()
                .strokeBorder(Color.spruce, lineWidth: 2)
                .padding(-5 * scale)
        }
    }
}
