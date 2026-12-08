import AVFoundation

/// 应用里所有音效的位置。文件名就是 rawValue，放进 Sources/Resources/Sounds/ 即可生效；
/// 文件不存在时静默跳过，不会报错。
enum SoundEffect: String, CaseIterable {
    case shuffle      // 滑动或轻点洗牌
    case shake        // 摇一摇洗牌
    case hover        // 手指划过扇形牌，牌抬起
    case flip         // 抽出一张并翻开
    case accept       // 接受指引
    case giveUp       // 放弃，明天再抽
    case lightCharge  // 长按点亮，蓄力开始
    case lightUp      // 点亮成功，发光
    case fly          // 卡片飞入陈列盒
    case release      // 放生
    case cardOpen     // 陈列盒里翻面
}

final class SoundPlayer {
    static let shared = SoundPlayer()
    static let enabledKey = "soundEnabled"

    private static let extensions = ["caf", "wav", "m4a", "mp3", "aif"]
    private var players: [SoundEffect: AVAudioPlayer] = [:]
    private var missing: Set<SoundEffect> = []

    private init() {
        UserDefaults.standard.register(defaults: [Self.enabledKey: true])
        // .ambient：跟随静音开关，也不会打断用户正在播放的音乐
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    var isEnabled: Bool { UserDefaults.standard.bool(forKey: Self.enabledKey) }

    func play(_ effect: SoundEffect) {
        guard isEnabled, !missing.contains(effect) else { return }
        guard let player = player(for: effect) else {
            missing.insert(effect)
            return
        }
        player.currentTime = 0
        player.play()
    }

    func stop(_ effect: SoundEffect) {
        players[effect]?.stop()
    }

    private func player(for effect: SoundEffect) -> AVAudioPlayer? {
        if let cached = players[effect] { return cached }
        for ext in Self.extensions {
            if let url = Bundle.main.url(forResource: effect.rawValue, withExtension: ext),
               let player = try? AVAudioPlayer(contentsOf: url) {
                player.prepareToPlay()
                players[effect] = player
                return player
            }
        }
        return nil
    }
}
