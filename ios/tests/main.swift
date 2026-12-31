// Проверка звукового тракта на macOS: swiftc ios/tests/main.swift ios/App/{IcyParser,YAiSpectrum,YAiStream}.swift
import AVFoundation
import Foundation

var failed = 0
func check(_ ok: Bool, _ what: String) {
    print(ok ? "✓" : "✗", what)
    if !ok { failed += 1 }
}

// Название песни, разрезанное между пакетами
var meta = "StreamTitle='Кино - Группа крови';".data(using: .utf8)!
meta.append(Data(count: (16 - meta.count % 16) % 16))
let raw = Data(repeating: 1, count: 10) + Data([UInt8(meta.count / 16)]) + meta + Data(repeating: 2, count: 10) + Data([0]) + Data(repeating: 3, count: 4)
var p = IcyParser(interval: 10)
var audio = Data(), titles: [String] = []
for b in raw {
    let r = p.feed(Data([b]))
    audio += r.audio
    titles += r.titles
}
check(audio == Data(repeating: 1, count: 10) + Data(repeating: 2, count: 10) + Data(repeating: 3, count: 4), "ICY: звук без служебных байтов")
check(titles == ["Кино - Группа крови"], "ICY: название песни")
check(IcyParser.title("StreamTitle='Ленинград';".data(using: .windowsCP1251)!) == "Ленинград", "ICY: Windows-1251")
check(IcyParser.title("StreamTitle='Beyoncé - Déjà Vu';".data(using: .isoLatin1)!) == "Beyoncé - Déjà Vu", "ICY: Latin-1")

check(IcyParser.title("StreamTitle='Working Class Hero~Green Day~~2007~~238~2026-12-31T17:53:41~Virgin Radio';".data(using: .utf8)!) == "Green Day - Working Class Hero", "ICY: служебный формат с «~»")

// Живой поток с тестовой станции
for (path, name) in [("live.mp3", "MP3"), ("live.aac", "AAC")] {
    let s = YAiStream()
    var frames = 0, rate = 0.0, got: [String] = [], error = "", bars = [Double]()
    var sp: YAiSpectrum?
    s.onPCM = { b in
        frames += Int(b.frameLength)
        rate = b.format.sampleRate
        if sp == nil { sp = YAiSpectrum(sampleRate: rate) }
        if let last = sp!.feed((0..<Int(b.format.channelCount)).map { UnsafePointer(b.floatChannelData![$0]) }, frames: Int(b.frameLength)).last { bars = last }
    }
    s.onTitle = { got.append($0) }
    s.onEnd = { error = "\($0)" }
    s.start(URL(string: "http://127.0.0.1:8765/\(path)")!)
    RunLoop.main.run(until: Date().addingTimeInterval(5))
    s.cancel()
    let sec = rate > 0 ? Double(frames) / rate : 0
    check(error.isEmpty && sec > 5 && sec < 14, "\(name): декодировано \(String(format: "%.1f", sec)) с, \(rate) Гц \(error)")
    check(got.first == "YAi Test - Проверка", "\(name): название из потока")
    let peak = bars.indices.max { bars[$0] < bars[$1] } ?? -1
    let f = 40 * pow(400, Double(peak) / 32)
    check(bars.count == 32 && (abs(f - 220) < 60 || abs(f - 2500) < 500), "\(name): спектр видит тестовый тон (пик ~\(Int(f)) Гц)")
}
print(failed == 0 ? "Все проверки пройдены" : "Ошибок: \(failed)")
exit(failed == 0 ? 0 : 1)
