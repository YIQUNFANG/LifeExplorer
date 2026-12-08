import SwiftUI

struct HomeView: View {
    @Environment(GameStore.self) private var store

    @State private var showAltar = false
    @State private var showStamp = false
    @State private var confirmRelease = false

    @State private var celebrating: TarotCard?
    @State private var reveal: CGFloat = 0
    @State private var glow: CGFloat = 0
    @State private var flying = false
    @State private var toast: String?

    var body: some View {
        ZStack {
            ScreenBackground()
            content
            if let toast {
                Text(toast)
                    .font(.subheadline.weight(.medium))
                    .padding(.horizontal, 18).padding(.vertical, 10)
                    .background(Color.gold, in: Capsule())
                    .foregroundStyle(Color(hex: 0x2A2112))
                    .frame(maxHeight: .infinity, alignment: .top)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
            #if DEBUG
            debugBar
            #endif
        }
        .fullScreenCover(isPresented: $showAltar) { AltarView() }
        .sheet(isPresented: $showStamp) {
            StampSheet { stamp in
                guard let card = store.active else { return }
                showStamp = false
                celebrate(card, stamp: stamp)
            }
            .presentationDetents([.medium, .large])
        }
        .confirmationDialog("将这张牌放归宇宙，等待下次相遇？", isPresented: $confirmRelease, titleVisibility: .visible) {
            Button("放生", role: .destructive) {
                SoundPlayer.shared.play(.release)
                store.release()
                showToast("已放归宇宙")
            }
            Button("再想想", role: .cancel) {}
        } message: {
            Text("不会有任何惩罚，明天照常有新的牌。")
        }
    }

    @ViewBuilder
    private var content: some View {
        if let card = celebrating {
            ZStack {
                if !CardStyle.useColorBloom {
                    Circle()
                        .fill(RadialGradient(colors: [Color.gold.opacity(0.85), .clear],
                                             center: .center, startRadius: 0, endRadius: 220))
                        .frame(width: 440, height: 440)
                        .opacity(glow)
                        .scaleEffect(0.7 + 0.5 * glow)
                }
                TarotCardView(card: card, reveal: CardStyle.useColorBloom ? reveal : 1)
                    .frame(width: 240)
                    .shadow(color: Color.gold.opacity(0.9 * glow), radius: 36 * glow)
                    .scaleEffect(1 + 0.05 * glow)
            }
                .scaleEffect(flying ? 0.15 : 1)
                .offset(y: flying ? 320 : 0)
                .opacity(flying ? 0 : 1)
        } else if let card = store.active {
            activeContent(card)
        } else if store.pool.isEmpty {
            VStack(spacing: 12) {
                Text("🎉").font(.system(size: 56))
                Text("牌池里的 \(TarotCard.all.count) 张支线都已领取过了\n去陈列盒看看你的收藏吧")
                    .font(.footnote).foregroundStyle(Color.dim).multilineTextAlignment(.center)
            }
        } else {
            VStack(spacing: 18) {
                CardBackView().frame(width: 180)
                Text(store.canDrawToday ? "今天的牌，还在等你翻开" : "今天已经抽过牌了\n明天 00:00 再来")
                    .font(.footnote).foregroundStyle(Color.dim).multilineTextAlignment(.center)
                Button("去抽牌") { showAltar = true }
                    .buttonStyle(GoldButtonStyle())
                    .disabled(!store.canDrawToday)
            }
        }
    }

    private func activeContent(_ card: TarotCard) -> some View {
        VStack(spacing: 14) {
            HStack {
                Spacer()
                Button { confirmRelease = true } label: {
                    Image(systemName: "ellipsis").font(.title3).foregroundStyle(Color.dim).padding(8)
                }
            }
            .padding(.horizontal)
            TarotCardView(card: card).frame(width: 220)
            TaskCaption(card: card)
            HoldToLightButton {
                Haptics.success()
                SoundPlayer.shared.stop(.lightCharge)
                showStamp = true
            }
            Text("不用赶时间，想做的时候再点亮")
                .font(.caption).foregroundStyle(Color.dim)
            Spacer(minLength: 0)
        }
    }

    private func celebrate(_ card: TarotCard, stamp: Stamp) {
        store.light(card, stamp: stamp)
        SoundPlayer.shared.play(.lightUp)
        reveal = 0
        glow = 0
        flying = false
        celebrating = card

        if CardStyle.useColorBloom {
            withAnimation(.easeOut(duration: 2)) { reveal = 1 }
        } else {
            withAnimation(.easeOut(duration: 0.7)) { glow = 1 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                withAnimation(.easeInOut(duration: 0.6)) { glow = 0.55 }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
                withAnimation(.easeInOut(duration: 0.6)) { glow = 1 }
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.1) {
            SoundPlayer.shared.play(.fly)
            withAnimation(.easeIn(duration: 0.9)) { flying = true }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.1) {
            celebrating = nil
            glow = 0
            showToast("已收进陈列盒 ✦")
        }
    }

    private func showToast(_ text: String) {
        withAnimation { toast = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            withAnimation { toast = nil }
        }
    }

    #if DEBUG
    private var debugBar: some View {
        HStack(spacing: 16) {
            Button("模拟新的一天") { store.debugNextDay(); showToast("已前进到下一天") }
            Button("重置全部数据") { store.debugReset() }
        }
        .font(.caption2)
        .foregroundStyle(Color.dim.opacity(0.7))
        .frame(maxHeight: .infinity, alignment: .bottom)
        .padding(.bottom, 6)
    }
    #endif
}

struct HoldToLightButton: View {
    var onComplete: () -> Void
    @State private var progress: CGFloat = 0

    var body: some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.15), lineWidth: 5)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.gold, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("长按\n点亮此牌")
                .font(.footnote.weight(.semibold))
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.gold)
        }
        .frame(width: 96, height: 96)
        .contentShape(Circle())
        .onLongPressGesture(minimumDuration: 1.5, maximumDistance: 60) {
            onComplete()
        } onPressingChanged: { pressing in
            if pressing {
                Haptics.tap()
                SoundPlayer.shared.play(.lightCharge)
                withAnimation(.linear(duration: 1.5)) { progress = 1 }
            } else {
                SoundPlayer.shared.stop(.lightCharge)
                withAnimation(.easeOut(duration: 0.2)) { progress = 0 }
            }
        }
    }
}

struct GoldButtonStyle: ButtonStyle {
    var ghost = false
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .padding(.horizontal, 30).padding(.vertical, 13)
            .foregroundStyle(ghost ? Color.gold : Color(hex: 0x2A2112))
            .background(ghost ? AnyShapeStyle(Color.clear) : AnyShapeStyle(Color.gold), in: Capsule())
            .overlay(Capsule().stroke(Color.gold, lineWidth: ghost ? 1 : 0))
            .opacity(enabled ? (configuration.isPressed ? 0.8 : 1) : 0.35)
    }
}
