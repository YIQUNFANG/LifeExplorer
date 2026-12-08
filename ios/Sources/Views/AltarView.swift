import SwiftUI

struct AltarView: View {
    @Environment(GameStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    private enum Phase { case shuffle, fan, reveal }

    @State private var phase: Phase = .shuffle
    @State private var shuffleOffsets: [CGSize] = Array(repeating: .zero, count: 6)
    @State private var shuffleAngles: [Double] = Array(repeating: 0, count: 6)
    @State private var shuffleDistance: CGFloat = 0
    @State private var shaking = false
    @State private var dealing = false
    @State private var hovered: Int?
    @State private var fanCards: [TarotCard] = []
    @State private var excluded: Set<String> = []
    @State private var picked: TarotCard?
    @State private var flipped = false
    @State private var toast: String?

    private var canRedo: Bool {
        guard let picked else { return false }
        return store.freeRedoLeft > 0
            && store.pool.contains { $0.id != picked.id && !excluded.contains($0.id) }
    }

    var body: some View {
        ZStack {
            ScreenBackground()
            ShakeCatcher { triggerShuffle(byShake: true) }
                .frame(width: 0, height: 0)

            VStack(spacing: 16) {
                Text(tip).font(.footnote).foregroundStyle(Color.dim).padding(.top, 24)
                Spacer(minLength: 0)
                switch phase {
                case .shuffle: shuffleView
                case .fan: fanView
                case .reveal: revealView
                }
                Spacer(minLength: 0)
                if phase != .reveal {
                    Button("返回") { dismiss() }
                        .buttonStyle(GoldButtonStyle(ghost: true))
                        .padding(.bottom, 24)
                }
            }
            .padding(.horizontal, 20)

            if let toast {
                Text(toast)
                    .font(.subheadline.weight(.medium))
                    .padding(.horizontal, 18).padding(.vertical, 10)
                    .background(Color.gold, in: Capsule())
                    .foregroundStyle(Color(hex: 0x2A2112))
                    .frame(maxHeight: .infinity, alignment: .top)
                    .padding(.top, 60)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    private var tip: String {
        switch phase {
        case .shuffle: "滑动或轻点牌堆，洗牌"
        case .fan: "凭直觉，抽一张"
        case .reveal: "这是今天的指引"
        }
    }

    // MARK: Shuffle

    private var shuffleView: some View {
        ZStack {
            ForEach(0..<6, id: \.self) { i in
                CardBackView()
                    .frame(width: 230)
                    .offset(x: shuffleOffsets[i].width + CGFloat(i) * 1.5,
                            y: shuffleOffsets[i].height - CGFloat(i) * 1.5)
                    .rotationEffect(.degrees(shuffleAngles[i]))
            }
        }
        .rotationEffect(.degrees(shaking ? 6 : 0))
        .offset(x: shaking ? 18 : 0)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    if let last = lastDragPoint {
                        shuffleDistance += hypot(value.location.x - last.x, value.location.y - last.y)
                    }
                    lastDragPoint = value.location
                    scatter()
                    if shuffleDistance > 300 { triggerShuffle(byShake: false) }
                }
                .onEnded { value in
                    lastDragPoint = nil
                    if hypot(value.translation.width, value.translation.height) < 10 {
                        shuffleDistance += 120
                        if shuffleDistance > 300 { triggerShuffle(byShake: false) }
                    }
                }
        )
    }

    @State private var lastDragPoint: CGPoint?

    private func scatter() {
        withAnimation(.easeOut(duration: 0.2)) {
            for i in 0..<6 {
                shuffleOffsets[i] = CGSize(width: .random(in: -45...45), height: .random(in: -10...10))
                shuffleAngles[i] = .random(in: -10...10)
            }
        }
    }

    private func triggerShuffle(byShake: Bool) {
        guard phase == .shuffle, !dealing else { return }
        dealing = true
        Haptics.shuffle()
        SoundPlayer.shared.play(byShake ? .shake : .shuffle)
        if byShake {
            showToast("✨ 隐藏手势：摇一摇洗牌")
            withAnimation(.easeInOut(duration: 0.1).repeatCount(6, autoreverses: true)) { shaking = true }
            scatter()
        }
        let delay = byShake ? 0.75 : 0.35
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            shaking = false
            dealFan()
        }
    }

    // MARK: Fan

    private func dealFan() {
        fanCards = store.pool.filter { !excluded.contains($0.id) }.shuffled()
        shuffleDistance = 0
        dealing = false
        withAnimation(.spring(duration: 0.5)) { phase = .fan }
    }

    private var fanView: some View {
        GeometryReader { geo in
            let n = fanCards.count
            let span = min(geo.size.width - 150, CGFloat(n) * 40)
            let centerX = geo.size.width / 2
            let xs: [CGFloat] = (0..<n).map { i in
                let t = n == 1 ? 0.5 : CGFloat(i) / CGFloat(n - 1)
                return centerX + (t - 0.5) * span
            }

            ZStack {
                ForEach(Array(fanCards.enumerated()), id: \.element.id) { i, card in
                    let t = n == 1 ? 0.5 : CGFloat(i) / CGFloat(n - 1)
                    let isHot = hovered == i
                    CardBackView(borderWidth: 1.5)
                        .frame(width: 72)
                        .shadow(color: Color.gold.opacity(isHot ? 0.85 : 0), radius: isHot ? 14 : 0)
                        .scaleEffect(isHot ? 1.12 : 1)
                        .offset(y: isHot ? -34 : 0)
                        .rotationEffect(.degrees(Double(t - 0.5) * Double(min(60, n * 7))), anchor: .bottom)
                        .offset(x: (t - 0.5) * span)
                        .zIndex(isHot ? 100 : Double(i))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: hovered)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in setHover(nearest(to: value.location.x, in: xs)) }
                    .onEnded { value in
                        let index = nearest(to: value.location.x, in: xs)
                        hovered = nil
                        if let index, fanCards.indices.contains(index) { pick(fanCards[index]) }
                    }
            )
            .onContinuousHover { phase in
                switch phase {
                case .active(let location): setHover(nearest(to: location.x, in: xs))
                case .ended: hovered = nil
                }
            }
        }
        .frame(height: 230)
    }

    private func nearest(to x: CGFloat, in xs: [CGFloat]) -> Int? {
        xs.indices.min { abs(xs[$0] - x) < abs(xs[$1] - x) }
    }

    private func setHover(_ index: Int?) {
        guard index != hovered else { return }
        hovered = index
        if index != nil {
            Haptics.tap()
            SoundPlayer.shared.play(.hover)
        }
    }

    private func pick(_ card: TarotCard) {
        Haptics.tap()
        SoundPlayer.shared.play(.flip)
        picked = card
        flipped = false
        withAnimation(.easeInOut(duration: 0.3)) { phase = .reveal }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.easeInOut(duration: 0.6)) { flipped = true }
        }
    }

    // MARK: Reveal

    @ViewBuilder
    private var revealView: some View {
        if let picked {
            VStack(spacing: 20) {
                ZStack {
                    TarotCardView(card: picked)
                        .opacity(flipped ? 1 : 0)
                    CardBackView()
                        .opacity(flipped ? 0 : 1)
                }
                .frame(width: 220)
                .rotation3DEffect(.degrees(flipped ? 0 : 180), axis: (0, 1, 0))

                TaskCaption(card: picked)
                    .opacity(flipped ? 1 : 0)

                VStack(spacing: 10) {
                    Button("接受指引") {
                        SoundPlayer.shared.play(.accept)
                        store.accept(picked)
                        dismiss()
                    }
                    .buttonStyle(GoldButtonStyle())

                    Button(canRedo ? "换一张（新手礼，仅此一次）" : "放弃，明天再抽") {
                        if canRedo {
                            store.useFreeRedo()
                            excluded.insert(picked.id)
                            self.picked = nil
                            dealFan()
                            showToast("已放回，再抽一张")
                        } else {
                            SoundPlayer.shared.play(.giveUp)
                            store.giveUpToday()
                            dismiss()
                        }
                    }
                    .buttonStyle(GoldButtonStyle(ghost: true))
                }
                .opacity(flipped ? 1 : 0)
            }
        }
    }

    private func showToast(_ text: String) {
        withAnimation { toast = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            withAnimation { toast = nil }
        }
    }
}
