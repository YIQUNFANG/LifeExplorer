import Foundation

enum AppInfo {
    /// 上架前请改成你自己的联系邮箱。
    static let supportEmail = "peizhengze@gmail.com"

    static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "-"
    }

    static var build: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "-"
    }

    static var feedbackURL: URL? {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = supportEmail
        components.queryItems = [
            URLQueryItem(name: "subject", value: "人生支线塔罗 反馈 (v\(version))"),
        ]
        return components.url
    }
}

enum LegalDocument: String, Identifiable {
    case privacy, terms
    var id: String { rawValue }

    var title: String {
        switch self {
        case .privacy: "隐私政策"
        case .terms: "使用条款"
        }
    }

    /// 文本放在 Resources/Legal 里，同一份文件也可以直接发布成网页，用作 App Store 要求的隐私政策链接。
    var text: String {
        let language = Locale.preferredLanguages.first?.hasPrefix("zh") == true ? "zh" : "en"
        let name = "\(rawValue)_\(language)"
        guard let url = Bundle.main.url(forResource: name, withExtension: "md"),
              let raw = try? String(contentsOf: url, encoding: .utf8) else { return "" }
        return raw.replacingOccurrences(of: "{{EMAIL}}", with: AppInfo.supportEmail)
    }
}
