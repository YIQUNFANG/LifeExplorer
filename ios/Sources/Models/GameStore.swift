import Foundation
import Observation

struct LitRecord: Codable, Identifiable, Hashable {
    var id = UUID()
    let cardID: String
    let litDay: String
    var mood: String?
    var note: String?
    var photoFile: String?
}

struct GameState: Codable {
    var claimed: [String] = []
    var activeID: String?
    var lit: [LitRecord] = []
    var lastDrawDay: String?
    var freeRedo = 1
    var dayOffset = 0
}

struct Stamp {
    var mood: Mood?
    var note: String = ""
    var photoData: Data?

    var isValid: Bool {
        mood != nil || !note.trimmingCharacters(in: .whitespaces).isEmpty || photoData != nil
    }
}

@Observable
final class GameStore {
    private(set) var state: GameState
    private let fileURL: URL
    private let photoDir: URL

    init() {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let dir = base.appendingPathComponent("LifeExplorer", isDirectory: true)
        photoDir = dir.appendingPathComponent("photos", isDirectory: true)
        try? FileManager.default.createDirectory(at: photoDir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("state.json")
        if let data = try? Data(contentsOf: fileURL),
           let decoded = try? JSONDecoder().decode(GameState.self, from: data) {
            state = decoded
        } else {
            state = GameState()
        }
    }

    // MARK: Derived

    var today: String {
        let date = Calendar.current.date(byAdding: .day, value: state.dayOffset, to: Date()) ?? Date()
        return Self.dayFormatter.string(from: date)
    }

    var pool: [TarotCard] { TarotCard.all.filter { !state.claimed.contains($0.id) } }
    var active: TarotCard? { state.activeID.flatMap(TarotCard.find) }
    var hasDrawnToday: Bool { state.lastDrawDay == today }
    var canDrawToday: Bool { active == nil && !hasDrawnToday && !pool.isEmpty }
    var freeRedoLeft: Int { state.freeRedo }

    func record(for cardID: String) -> LitRecord? { state.lit.first { $0.cardID == cardID } }

    func photoURL(for record: LitRecord) -> URL? {
        record.photoFile.map { photoDir.appendingPathComponent($0) }
    }

    // MARK: Actions

    func accept(_ card: TarotCard) {
        state.activeID = card.id
        state.claimed.append(card.id)
        state.lastDrawDay = today
        save()
    }

    func useFreeRedo() {
        guard state.freeRedo > 0 else { return }
        state.freeRedo -= 1
        save()
    }

    func giveUpToday() {
        state.lastDrawDay = today
        save()
    }

    func release() {
        state.activeID = nil
        save()
    }

    func light(_ card: TarotCard, stamp: Stamp) {
        var photoFile: String?
        if let data = stamp.photoData {
            let name = UUID().uuidString + ".jpg"
            try? data.write(to: photoDir.appendingPathComponent(name))
            photoFile = name
        }
        let note = stamp.note.trimmingCharacters(in: .whitespaces)
        state.lit.insert(
            LitRecord(cardID: card.id, litDay: today, mood: stamp.mood?.rawValue,
                      note: note.isEmpty ? nil : note, photoFile: photoFile),
            at: 0
        )
        state.activeID = nil
        save()
    }

    /// 清除全部记录和照片（设置页的“清除所有数据”）。
    func eraseAllData() {
        try? FileManager.default.removeItem(at: photoDir)
        try? FileManager.default.createDirectory(at: photoDir, withIntermediateDirectories: true)
        state = GameState()
        save()
    }

    // MARK: Debug

    func debugNextDay() {
        state.dayOffset += 1
        save()
    }

    func debugReset() { eraseAllData() }

    // MARK: Persistence

    private func save() {
        guard let data = try? JSONEncoder().encode(state) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    private static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()
}
