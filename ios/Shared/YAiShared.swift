import Foundation

/// Станция, как её передаёт веб-часть (nativeBridge.ts → LibItem)
struct RadioItem: Equatable {
    var id: String
    var name: String
    var url: String
    var subtitle: String = ""
    var art: String = ""

    init(id: String, name: String, url: String, subtitle: String = "", art: String = "") {
        self.id = id
        self.name = name
        self.url = url
        self.subtitle = subtitle
        self.art = art
    }

    init?(_ d: [String: Any]?) {
        guard let d = d, let url = d["url"] as? String, !url.isEmpty else { return nil }
        self.init(id: d["id"] as? String ?? url, name: d["name"] as? String ?? "Радио", url: url,
                  subtitle: d["subtitle"] as? String ?? "", art: d["art"] as? String ?? "")
    }

    var dict: [String: Any] { ["id": id, "name": name, "url": url, "subtitle": subtitle, "art": art] }
}

/// Общая память приложения и виджета (App Group)
enum YAiStore {
    static let group = Bundle.main.object(forInfoDictionaryKey: "YAiAppGroup") as? String ?? ""
    static let defaults: UserDefaults = UserDefaults(suiteName: group) ?? .standard

    static var title: String { defaults.string(forKey: "np_title") ?? "YAiPlay Radio" }
    static var subtitle: String { defaults.string(forKey: "np_subtitle") ?? "" }
    static var playing: Bool { defaults.bool(forKey: "np_playing") }

    static func json(_ key: String) -> [String: Any] {
        guard let s = defaults.string(forKey: key), let d = s.data(using: .utf8) else { return [:] }
        return (try? JSONSerialization.jsonObject(with: d)) as? [String: Any] ?? [:]
    }

    static func setJson(_ key: String, _ value: [String: Any]) {
        guard JSONSerialization.isValidJSONObject(value), let d = try? JSONSerialization.data(withJSONObject: value) else { return }
        defaults.set(String(data: d, encoding: .utf8), forKey: key)
    }

    /// Избранное («fav»), недавние («recent»), Radio Record («record»)
    static func library(_ folder: String) -> [RadioItem] {
        (json("library")[folder] as? [[String: Any]] ?? []).compactMap { RadioItem($0) }
    }

    static var last: RadioItem? { RadioItem(json("last")) ?? library("recent").first ?? library("fav").first }
}
