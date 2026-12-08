import SwiftUI

struct TarotCard: Identifiable, Hashable {
    let id: String
    let numeral: String
    let name: String
    let task: String
    let glyph: String
    let colorHex: [UInt32]

    var colors: [Color] { colorHex.map { Color(hex: $0) } }
    var lineImageName: String { "\(id)_line" }
    var colorImageName: String { "\(id)_color" }
    /// 全彩图放进素材库就使用插画，否则显示 emoji 占位。线稿图只在开启黑白转彩时才会用到。
    var hasArt: Bool { UIImage(named: colorImageName) != nil }
    var hasLineArt: Bool { UIImage(named: lineImageName) != nil }

    var shortName: String { name.components(separatedBy: " · ").first ?? name }

    static func find(_ id: String) -> TarotCard? { all.first { $0.id == id } }

    static let all: [TarotCard] = [
        TarotCard(id: "fool", numeral: "0", name: "愚者 · 逆向漫游", task: "下班或周末，坐反方向的公交/地铁到任意没听过的站下车，步行探索 500 米。", glyph: "🚌", colorHex: [0xF6A04D, 0xE8476B]),
        TarotCard(id: "magician", numeral: "I", name: "魔术师 · 左手挑战", task: "今天尝试用非惯用手刷牙、拿水杯或吃一顿早餐。", glyph: "🪄", colorHex: [0x7C5CFF, 0x38B6FF]),
        TarotCard(id: "empress", numeral: "III", name: "女皇 · 味蕾特权", task: "今晚点一份平时舍不得点的贵价外卖，关掉工作群，配一部老电影吃完。", glyph: "🍱", colorHex: [0xFF8FAB, 0xFFB703]),
        TarotCard(id: "lovers", numeral: "VI", name: "恋人 · 久违问候", task: "翻开微信列表最底部，给一个半年没联系的老朋友发一句“突然想起你，最近好吗”。", glyph: "💌", colorHex: [0xFF5D8F, 0xB5179E]),
        TarotCard(id: "chariot", numeral: "VII", name: "战车 · 提前一站", task: "今天回家提前一站下车，走一条从来没走过的小巷子回家。", glyph: "🛤️", colorHex: [0x2EC4B6, 0x3A86FF]),
        TarotCard(id: "hermit", numeral: "IX", name: "隐士 · 数字断联", task: "今晚睡前 1 小时，把手机放在客厅充电，看纸质书或单纯发呆。", glyph: "🏮", colorHex: [0xF4A261, 0x6A4C93]),
        TarotCard(id: "temperance", numeral: "XIV", name: "节制 · 慢食主义", task: "下一顿饭放下手机，专心咀嚼，分辨出食物里至少三种调料的味道。", glyph: "🍵", colorHex: [0x90BE6D, 0x43AA8B]),
        TarotCard(id: "star", numeral: "XVII", name: "星星 · 微小愿望", task: "路过一家一直想进去的小店，今天进去看一看。", glyph: "⭐", colorHex: [0x4CC9F0, 0x4361EE]),
        TarotCard(id: "moon", numeral: "XVIII", name: "月亮 · 夜晚观察者", task: "晚上出门散步 20 分钟，抬头观察今晚的月亮形状，并拍下路边一盏好看的路灯。", glyph: "🌙", colorHex: [0x5E60CE, 0x1B1F5E]),
        TarotCard(id: "sun", numeral: "XIX", name: "太阳 · 追光计划", task: "比平时早起 20 分钟，去阳台或窗边晒 10 分钟太阳，喝一杯温水。", glyph: "☀️", colorHex: [0xFFD166, 0xEF476F]),
    ]
}

enum Mood: String, CaseIterable, Identifiable {
    case healing = "😌", wild = "🤪", charged = "✨", cozy = "☕️", tipsy = "🌙", fresh = "🌱"
    var id: String { rawValue }
    var label: String {
        switch self {
        case .healing: "治愈"
        case .wild: "发疯"
        case .charged: "充电"
        case .cozy: "惬意"
        case .tipsy: "微醺"
        case .fresh: "新鲜"
        }
    }
}
