import SwiftUI

enum GoldBorder {
    static let gradient = LinearGradient(
        colors: [Color(hex: 0xF7E7A8), Color(hex: 0xD9B86C), Color(hex: 0x8F6B2A), Color(hex: 0xE9CC7E), Color(hex: 0xB78B3A)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}

struct ChamferShape: Shape {
    var cut: CGFloat = 14

    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + cut, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - cut, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.maxX - cut, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX + cut, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        p.closeSubpath()
        return p
    }
}

/// 卡面底部的铭牌：六边形描边框 + 两颗小星星夹住牌名。
struct Nameplate: View {
    let title: String

    var body: some View {
        HStack(spacing: 12) {
            Text("✦").font(.system(size: 9))
            Text(title)
                .font(.system(size: 16, weight: .bold, design: .serif))
                .tracking(2)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text("✦").font(.system(size: 9))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 22).padding(.vertical, 10)
        .background(ChamferShape().fill(Color.black.opacity(0.7)))
        .overlay(ChamferShape().stroke(Color.white.opacity(0.85), lineWidth: 1))
    }
}

/// 任务文字，放在卡片下方而不是卡片里面。
struct TaskCaption: View {
    let card: TarotCard

    var body: some View {
        Text(card.task)
            .font(.callout)
            .foregroundStyle(.white.opacity(0.88))
            .multilineTextAlignment(.center)
            .lineSpacing(3)
            .padding(.horizontal, 28)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct CardFace: View {
    let card: TarotCard
    let colored: Bool

    var body: some View {
        if card.hasArt {
            artBody
        } else {
            placeholderBody
        }
    }

    private var artBody: some View {
        let useLine = !colored && card.hasLineArt
        let name = useLine ? card.lineImageName : card.colorImageName
        return Color.clear
            .overlay {
                Image(name).resizable().scaledToFill()
            }
            .overlay(alignment: .bottom) {
                Nameplate(title: card.name)
                    .padding(.horizontal, 12)
                    .padding(.bottom, 20)
            }
            .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var placeholderBody: some View {
        let ink: Color = colored ? .white : .ink
        return ZStack {
            RoundedRectangle(cornerRadius: 14)
                .fill(colored
                      ? AnyShapeStyle(LinearGradient(colors: card.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                      : AnyShapeStyle(Color.paper))
            VStack(spacing: 8) {
                Text(card.numeral).font(.caption).tracking(4)
                ZStack {
                    RoundedRectangle(cornerRadius: 8).strokeBorder(ink, lineWidth: 1.5)
                    Text(card.glyph)
                        .font(.system(size: 84))
                        .saturation(colored ? 1 : 0)
                        .contrast(colored ? 1 : 1.4)
                        .brightness(colored ? 0 : -0.3)
                }
                .frame(maxHeight: .infinity)
                Nameplate(title: card.name)
            }
            .foregroundStyle(ink)
            .padding(14)
        }
    }
}

enum CardStyle {
    /// 暂时关闭“黑白线稿 → 全彩”的晕染逻辑：为 false 时卡牌始终显示全彩，点亮时改用发光动效。
    /// 想恢复黑白转彩，把它改回 true 即可（此时还需要放入 xxx_line 线稿图）。
    static let useColorBloom = false
}

/// `reveal` 0 = 黑白线稿，1 = 全彩；中间值是从中心向四周的色彩晕染（仅在 useColorBloom 为 true 时生效）。
struct TarotCardView: View {
    let card: TarotCard
    var reveal: CGFloat = CardStyle.useColorBloom ? 0 : 1

    var body: some View {
        ZStack {
            if CardStyle.useColorBloom {
                CardFace(card: card, colored: false)
                CardFace(card: card, colored: true)
                    .mask {
                        Circle().frame(width: 720 * reveal, height: 720 * reveal)
                    }
            } else {
                CardFace(card: card, colored: true)
            }
        }
        .aspectRatio(2 / 3, contentMode: .fit)
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(GoldBorder.gradient, lineWidth: 3))
        .shadow(color: .black.opacity(0.5), radius: 14, y: 8)
    }
}

struct CardBackView: View {
    var borderWidth: CGFloat = 3

    var body: some View {
        Group {
            if UIImage(named: "card_back") != nil {
                Image("card_back")
                    .resizable()
                    .aspectRatio(2 / 3, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                placeholder
            }
        }
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(GoldBorder.gradient, lineWidth: borderWidth))
        .shadow(color: .black.opacity(0.5), radius: 8, y: 4)
    }

    private var placeholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient(colors: [Color(hex: 0x2A2A2E), Color(hex: 0x161618)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
            Text("✦").font(.system(size: 36)).foregroundStyle(Color.gold)
        }
        .aspectRatio(2 / 3, contentMode: .fit)
    }
}
