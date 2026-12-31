import Foundation

/// Разделяет поток Icecast/Shoutcast на звук и название песни (StreamTitle).
struct IcyParser {
    private let interval: Int
    private var untilMeta: Int
    private var metaLeft = -1 // −1 — ждём байт длины
    private var meta = Data()

    /// interval — заголовок icy-metaint; 0 — в потоке только звук
    init(interval: Int) {
        self.interval = interval
        untilMeta = interval
    }

    mutating func feed(_ data: Data) -> (audio: Data, titles: [String]) {
        guard interval > 0 else { return (data, []) }
        var audio = Data(capacity: data.count)
        var titles: [String] = []
        var i = data.startIndex
        while i < data.endIndex {
            if untilMeta > 0 {
                let n = min(untilMeta, data.endIndex - i)
                audio.append(data[i..<(i + n)])
                untilMeta -= n
                i += n
            } else if metaLeft < 0 {
                metaLeft = Int(data[i]) * 16
                i += 1
                if metaLeft == 0 { reset() }
            } else {
                let n = min(metaLeft, data.endIndex - i)
                meta.append(data[i..<(i + n)])
                metaLeft -= n
                i += n
                if metaLeft == 0 {
                    if let t = IcyParser.title(meta) { titles.append(t) }
                    reset()
                }
            }
        }
        return (audio, titles)
    }

    private mutating func reset() {
        metaLeft = -1
        meta = Data()
        untilMeta = interval
    }

    static func title(_ meta: Data) -> String? {
        let text = decode(meta).trimmingCharacters(in: CharacterSet(charactersIn: "\0"))
        guard let from = text.range(of: "StreamTitle='") else { return nil }
        let rest = text[from.upperBound...]
        guard let to = rest.range(of: "';") ?? rest.range(of: "'", options: .backwards) else { return nil }
        let t = rest[..<to.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? nil : tidy(t)
    }

    /// Служебный формат части станций (Virgin Radio и др.): «Песня~Артист~~2007~~238~…» → «Артист - Песня»
    static func tidy(_ t: String) -> String {
        let f = t.components(separatedBy: "~").map { $0.trimmingCharacters(in: .whitespaces) }
        guard f.count >= 4, !f[0].isEmpty else { return t }
        return f[1].isEmpty ? f[0] : "\(f[1]) - \(f[0])"
    }

    /// UTF-8; иначе Windows-1251 (русские станции), если почти все «не латинские» байты похожи на кириллицу; иначе Latin-1
    static func decode(_ d: Data) -> String {
        if let s = String(data: d, encoding: .utf8) { return s }
        let high = d.filter { $0 >= 0x80 }
        let cyr = high.filter { $0 >= 0xC0 || $0 == 0xA8 || $0 == 0xB8 }
        let run = zip(d, d.dropFirst()).contains { $0 >= 0xC0 && $1 >= 0xC0 } // подряд идущие буквы — не «é» в латинском слове
        if run, cyr.count * 10 >= high.count * 9, let s = String(data: d, encoding: .windowsCP1251) { return s }
        return String(data: d, encoding: .isoLatin1) ?? ""
    }
}
