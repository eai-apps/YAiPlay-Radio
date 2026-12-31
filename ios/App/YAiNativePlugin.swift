import AVFoundation
import Capacitor
import UIKit

/// Мост между веб-частью и iOS. Имена методов — те же, что в YAiNativePlugin.java, плюс несколько только для iOS.
@objc(YAiNativePlugin)
public class YAiNativePlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "YAiNativePlugin"
    public let jsName = "YAiNative"
    public let pluginMethods: [CAPPluginMethod] = [
        "relayFetch", "getLaunchAction", "updateNowPlaying", "saveLibrary", "setAlarm", "stopAlarm", "openExactAlarmSettings", "share",
        "playerInfo", "playerLoad", "playerPlay", "playerPause", "playerStop", "playerMeta", "playerVolume", "getSystemVolume", "setSystemVolume",
        "playerEq", "playerBuffer", "playerViz", "playerQueue", "playerState", "playerSleep", "shareFile", "speechStart", "speechStop",
    ].map { CAPPluginMethod(name: $0, returnType: CAPPluginReturnPromise) }

    private static weak var instance: YAiNativePlugin?
    private static var pending: String?

    override public func load() {
        YAiNativePlugin.instance = self
        let p = YAiPlayer.shared
        p.onState = { [weak self] s, m in self?.notifyListeners("player", data: ["state": s, "message": m]) }
        p.onTitle = { [weak self] t in self?.notifyListeners("playerTitle", data: ["title": t]) }
        p.onViz = { [weak self] b in self?.notifyListeners("viz", data: ["b": b]) }
        p.onRemote = { [weak self] a in self?.notifyListeners("remote", data: ["action": a]) }
    }

    /// yaiplayradio://open?h=#station=… — открыть станцию; yaiplayradio://play — включить последнюю
    static func open(_ url: URL) {
        guard url.scheme == "yaiplayradio" else { return }
        if url.host == "play" {
            if !YAiPlayer.shared.want { YAiPlayer.shared.resume() }
            return
        }
        guard let h = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first(where: { $0.name == "h" })?.value, !h.isEmpty else { return }
        let action = "open:" + h
        if let i = instance { i.notifyListeners("launchAction", data: ["action": action], retainUntilConsumed: true) } else { pending = action }
    }

    private func main(_ call: CAPPluginCall, _ f: @escaping (YAiPlayer) -> Void) {
        DispatchQueue.main.async {
            f(YAiPlayer.shared)
            call.resolve()
        }
    }

    @objc func relayFetch(_ call: CAPPluginCall) {
        var headers: [String: String] = [:]
        for (k, v) in call.getObject("headers") ?? [:] { headers[k] = v as? String }
        let url = call.getString("url") ?? "", method = call.getString("method") ?? "GET", body = call.getString("body")
        Task {
            do {
                let a = try await YAiRelay.fetch(url: url, method: method, headers: headers, body: body)
                call.resolve(["status": a.status, "body": a.body, "contentType": a.contentType])
            } catch {
                call.reject("relay failed: \(error.localizedDescription)")
            }
        }
    }

    @objc func getLaunchAction(_ call: CAPPluginCall) {
        DispatchQueue.main.async {
            call.resolve(["action": YAiNativePlugin.pending ?? NSNull()])
            YAiNativePlugin.pending = nil
        }
    }

    /// Виджет обновляет сам плеер
    @objc func updateNowPlaying(_ call: CAPPluginCall) { call.resolve() }

    @objc func saveLibrary(_ call: CAPPluginCall) {
        var d: [String: Any] = [:]
        for k in ["fav", "recent", "record"] { d[k] = call.getArray(k) ?? [] }
        DispatchQueue.main.async {
            YAiStore.setJson("library", d)
            NotificationCenter.default.post(name: .yaiLibrary, object: nil)
            call.resolve()
        }
    }

    // MARK: Будильник

    @objc func setAlarm(_ call: CAPPluginCall) {
        let d: [String: Any] = [
            "enabled": call.getBool("enabled") ?? false, "hour": call.getInt("hour") ?? 7, "minute": call.getInt("minute") ?? 30,
            "days": (call.getArray("days") ?? []).compactMap { ($0 as? NSNumber)?.intValue }, "url": call.getString("url") ?? "",
            "id": call.getString("id") ?? "alarm", "name": call.getString("name") ?? "YAiPlay Radio", "fadeSec": call.getInt("fadeSec") ?? 20,
        ]
        Task {
            let ok = await YAiAlarm.set(d)
            call.resolve(["exact": ok, "next": YAiAlarm.next()])
        }
    }

    @objc func stopAlarm(_ call: CAPPluginCall) { call.resolve() }
    @objc func openExactAlarmSettings(_ call: CAPPluginCall) { call.resolve() }

    // MARK: «Поделиться»

    @objc func share(_ call: CAPPluginCall) { present([call.getString("text") ?? ""], call) }

    @objc func shareFile(_ call: CAPPluginCall) {
        let name = (call.getString("name") ?? "YAiPlay.json").replacingOccurrences(of: "/", with: "-")
        let u = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do {
            try (call.getString("content") ?? "").write(to: u, atomically: true, encoding: .utf8)
            present([u], call)
        } catch {
            call.reject("file failed")
        }
    }

    private func present(_ items: [Any], _ call: CAPPluginCall) {
        DispatchQueue.main.async { [weak self] in
            guard let vc = self?.bridge?.viewController else { return call.reject("share failed") }
            let a = UIActivityViewController(activityItems: items, applicationActivities: nil)
            if let p = a.popoverPresentationController { // iPad
                p.sourceView = vc.view
                p.sourceRect = CGRect(x: vc.view.bounds.midX, y: vc.view.bounds.midY, width: 0, height: 0)
                p.permittedArrowDirections = []
            }
            vc.present(a, animated: true)
            call.resolve()
        }
    }

    // MARK: Плеер

    @objc func playerInfo(_ call: CAPPluginCall) { call.resolve(["version": 2, "bands": YAiPlayer.freqs.map { Int($0) }]) }
    @objc func playerLoad(_ call: CAPPluginCall) {
        let u = call.getString("url") ?? ""
        main(call) { $0.load(u) }
    }
    @objc func playerPlay(_ call: CAPPluginCall) { main(call) { $0.play() } }
    @objc func playerPause(_ call: CAPPluginCall) { main(call) { $0.pause() } }
    @objc func playerStop(_ call: CAPPluginCall) { main(call) { $0.stop() } }

    @objc func playerMeta(_ call: CAPPluginCall) {
        let t = call.getString("title") ?? "", a = call.getString("artist") ?? "", art = call.getString("artwork") ?? ""
        main(call) { $0.setMeta(title: t, artist: a, art: art) }
    }

    @objc func playerVolume(_ call: CAPPluginCall) {
        let v = Float(call.getDouble("volume") ?? 1)
        main(call) { $0.setVolume(v) }
    }

    @objc func getSystemVolume(_ call: CAPPluginCall) { call.resolve(["volume": Double(AVAudioSession.sharedInstance().outputVolume)]) }

    /// iOS не разрешает приложениям менять громкость телефона — только боковые кнопки и Пункт управления
    @objc func setSystemVolume(_ call: CAPPluginCall) { call.resolve() }

    @objc func playerEq(_ call: CAPPluginCall) {
        let g = (call.getArray("gains") ?? []).map { ($0 as? NSNumber)?.floatValue ?? 0 }
        let on = call.getBool("enabled") ?? false, bass = Float(call.getDouble("bass") ?? 0)
        main(call) { $0.setEq(enabled: on, gains: g, bass: bass) }
    }

    @objc func playerBuffer(_ call: CAPPluginCall) {
        let ms = call.getInt("ms") ?? 2500
        main(call) { $0.setBuffer(ms) }
    }

    @objc func playerViz(_ call: CAPPluginCall) {
        let on = call.getBool("enabled") ?? false
        main(call) { $0.setViz(on) }
    }

    @objc func playerQueue(_ call: CAPPluginCall) {
        let items = (call.getArray("items") ?? []).compactMap { RadioItem($0 as? [String: Any]) }
        let id = call.getString("currentId") ?? ""
        main(call) { $0.setQueue(items, currentId: id) }
    }

    @objc func playerState(_ call: CAPPluginCall) {
        DispatchQueue.main.async {
            let p = YAiPlayer.shared
            var d = p.current?.dict ?? ["id": "", "name": "", "url": "", "subtitle": ""]
            d["art"] = nil
            d["playing"] = p.want
            d["sleep"] = p.sleepLeft
            call.resolve(d)
        }
    }

    @objc func playerSleep(_ call: CAPPluginCall) {
        let s = call.getDouble("sec") ?? 0
        main(call) { $0.setSleep(s) }
    }

    // MARK: Голосовой поиск

    @objc func speechStart(_ call: CAPPluginCall) {
        let lang = call.getString("lang") ?? "ru-RU"
        Task { @MainActor in
            YAiSpeech.shared.start(lang) { r in
                switch r {
                case .success(let t): call.resolve(["text": t])
                case .failure(let e): call.reject(e.localizedDescription)
                }
            }
        }
    }

    @objc func speechStop(_ call: CAPPluginCall) {
        Task { @MainActor in
            YAiSpeech.shared.finish()
            call.resolve()
        }
    }
}

extension Notification.Name {
    static let yaiLibrary = Notification.Name("YAiLibrary")
}
