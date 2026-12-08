import SwiftUI

struct CollectionView: View {
    @Environment(GameStore.self) private var store
    @State private var selected: TarotCard?

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)

    var body: some View {
        ZStack {
            ScreenBackground()
            ScrollView {
                VStack(spacing: 12) {
                    Text("已点亮 \(store.state.lit.count) / \(TarotCard.all.count)")
                        .font(.footnote).foregroundStyle(Color.dim)
                        .padding(.top, 16)
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(TarotCard.all) { card in
                            if store.record(for: card.id) != nil {
                                Button { selected = card } label: { litTile(card) }
                                    .buttonStyle(.plain)
                            } else {
                                lockedTile
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .fullScreenCover(item: $selected) { card in
            if let record = store.record(for: card.id) {
                CardDetailView(card: card, record: record)
            }
        }
    }

    private func litTile(_ card: TarotCard) -> some View {
        Group {
            if card.hasArt {
                Color.clear
                    .overlay { Image(card.colorImageName).resizable().scaledToFill() }
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(GoldBorder.gradient, lineWidth: 1.5))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(LinearGradient(colors: card.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                    RoundedRectangle(cornerRadius: 8).strokeBorder(GoldBorder.gradient, lineWidth: 1.5)
                    VStack(spacing: 4) {
                        Text(card.glyph).font(.system(size: 32))
                        Text(card.shortName).font(.caption2).foregroundStyle(.white)
                    }
                }
            }
        }
        .aspectRatio(2 / 3, contentMode: .fit)
    }

    private var lockedTile: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0x1B1B1E))
            RoundedRectangle(cornerRadius: 8).strokeBorder(Color(hex: 0x3A3A40), lineWidth: 1)
            VStack(spacing: 4) {
                Text("？").font(.system(size: 30))
                Text("未解锁").font(.caption2)
            }
            .foregroundStyle(Color(hex: 0x55555C))
        }
        .aspectRatio(2 / 3, contentMode: .fit)
    }
}

struct CardDetailView: View {
    let card: TarotCard
    let record: LitRecord
    @Environment(GameStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var showBack = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.92).ignoresSafeArea()
            ZStack {
                TarotCardView(card: card, reveal: 1)
                    .opacity(showBack ? 0 : 1)
                archive
                    .opacity(showBack ? 1 : 0)
                    .rotation3DEffect(.degrees(180), axis: (0, 1, 0))
            }
            .frame(width: 270)
            .rotation3DEffect(.degrees(showBack ? 180 : 0), axis: (0, 1, 0))
            .onTapGesture {
                Haptics.tap()
                SoundPlayer.shared.play(.cardOpen)
                withAnimation(.easeInOut(duration: 0.5)) { showBack.toggle() }
            }

            VStack {
                HStack {
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill").font(.title).foregroundStyle(Color.dim)
                    }
                }
                Spacer()
                Text("点击卡片翻面").font(.caption).foregroundStyle(Color.dim)
            }
            .padding(20)
        }
    }

    private var archive: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 14).fill(Color.paper)
            RoundedRectangle(cornerRadius: 14).strokeBorder(Color.ink, lineWidth: 2)
            VStack(alignment: .leading, spacing: 8) {
                Text("支线档案").font(.headline)
                Text(card.name).font(.subheadline)
                Text("点亮日期：\(record.litDay)").font(.footnote)
                if let mood = record.mood { Text("心情：\(mood)").font(.footnote) }
                if let note = record.note { Text("碎碎念：\(note)").font(.footnote) }
                if let url = store.photoURL(for: record), let image = UIImage(contentsOfFile: url.path) {
                    Image(uiImage: image)
                        .resizable().scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                Spacer(minLength: 0)
            }
            .foregroundStyle(Color.ink)
            .padding(18)
        }
        .aspectRatio(2 / 3, contentMode: .fit)
    }
}
