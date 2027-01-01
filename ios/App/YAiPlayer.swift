import AVFoundation
import MediaPlayer
import UIKit
import WidgetKit

/// Нативный плеер радио для iPhone / iPad — то же, что YAiPlayer.java + YAiPlaybackService.java на Android.
/// MP3 и AAC играет собственный тракт (YAiStream → AVAudioEngine): эквалайзер, спектр, запас эфира.
/// HLS и редкие форматы играет AVPlayer (без эквалайзера и спектра: iOS не даёт доступ к звуку HLS).
/// Всё состояние — в главном потоке.
final class YAiPlayer: NSObject {
    static let shared = YAiPlayer()
    static let freqs: [Float] = [31, 62, 125, 250, 500, 1000, 2000, 4000, 8000, 16000]

    // События для веб-части
    var onState: ((String, String) -> Void)?
    var onTitle: ((String) -> Void)?
    var onViz: (([Double]) -> Void)?
    var onRemote: ((String) -> Void)?

    // Что играем
    private(set) var current: RadioItem?
    private var queue: [RadioItem] = []
    private var url = ""
    private(set) var want = false
    private(set) var playing = false
    private var startedOnce = false
    private var retries = 0
    /// Идёт восстановление после обрыва: движок не останавливаем, иначе iOS усыпит приложение в фоне
    private var rescue = false
    private var lostSince = Date()
    private var bgTask = UIBackgroundTaskIdentifier.invalid
    private var lastState = ""
    private var pausedAt: Date?
    private var epoch = 0
    private var skips = 0
    /// Станцию включила сама нативная часть (экран блокировки, виджет, CarPlay, будильник)
    private var nativeDriven = false

    // Собственный тракт
    private let engine = AVAudioEngine()
    private let node = AVAudioPlayerNode()
    private let eq = AVAudioUnitEQ(numberOfBands: 11)
    private var format: AVAudioFormat?
    private var stream: YAiStream?
    private var queued: Int64 = 0 // сколько кадров ждёт воспроизведения
    private var held = false
    private var streamSince = Date()
    private var engineMode = false

    // Системный плеер
    private var av: AVPlayer?
    private var avObservers: [NSKeyValueObservation] = []
    private var avOutput: AVPlayerItemMetadataOutput?

    // Настройки
    private var bufferMs = 2500
    private var volume: Float = 1
    private var gainFactor: Float = 1 // затухание таймера сна и нарастание будильника
    private var vizOn = false
    private var tapOn = false

    // Таймер сна
    private var sleepAt: Date?
    private var sleepTimer: Timer?
    private var fadeTimer: Timer?

    // Карточка
    private var lastTitle = ""
    private var metaTitle = "YAiPlay Radio"
    private var metaArtist = ""
    private var metaArt = ""
    private var artwork: MPMediaItemArtwork?
    private var artLoaded = ""

    private override init() {
        super.init()
        engine.attach(node)
        engine.attach(eq)
        for (i, f) in YAiPlayer.freqs.enumerated() {
            let b = eq.bands[i]
            b.filterType = .parametric
            b.frequency = f
            b.bandwidth = 1 // октава — то же, что Q = 1,41 на Android
            b.gain = 0
            b.bypass = true
        }
        let low = eq.bands[10]
        low.filterType = .lowShelf
        low.frequency = 80
        low.gain = 0
        low.bypass = true
        eq.bypass = true
        let nc = NotificationCenter.default
        nc.addObserver(self, selector: #selector(interruption(_:)), name: AVAudioSession.interruptionNotification, object: nil)
        nc.addObserver(self, selector: #selector(routeChange(_:)), name: AVAudioSession.routeChangeNotification, object: nil)
        nc.addObserver(self, selector: #selector(mediaReset), name: AVAudioSession.mediaServicesWereResetNotification, object: nil)
        nc.addObserver(self, selector: #selector(engineChanged), name: .AVAudioEngineConfigurationChange, object: engine)
    }

    /// Вызывается при запуске приложения: кнопки экрана блокировки, наушников, Пункта управления, машины
    func setup() {
        let c = MPRemoteCommandCenter.shared()
        c.playCommand.addTarget { [weak self] _ in self?.resume(); return .success }
        c.pauseCommand.addTarget { [weak self] _ in self?.pause(); return .success }
        c.stopCommand.addTarget { [weak self] _ in self?.pause(); return .success }
        c.togglePlayPauseCommand.addTarget { [weak self] _ in
            guard let s = self else { return .commandFailed }
            if s.want { s.pause() } else { s.resume() }
            return .success
        }
        c.nextTrackCommand.addTarget { [weak self] _ in self?.step(1); return .success }
        c.previousTrackCommand.addTarget { [weak self] _ in self?.step(-1); return .success }
        c.changePlaybackPositionCommand.isEnabled = false
        YAiStore.defaults.set(false, forKey: "np_playing")
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: - Команды веб-части

    func load(_ u: String) {
        // Страница при зависании дольше 12 с сама включает ту же станцию заново. Это продолжение
        // восстановления, а не новый запуск: иначе первый же отказ считался бы «станция не работает».
        let again = want && startedOnce && u == url && !u.isEmpty
        let tries = retries
        want = false
        nativeDriven = false
        rescue = again && engineMode
        prepare(u)
        if again {
            startedOnce = true
            retries = tries
        } else {
            endRescue()
        }
    }

    private func beginRescue() {
        rescue = engineMode
        guard bgTask == .invalid else { return }
        bgTask = UIApplication.shared.beginBackgroundTask(withName: "yai.reconnect") { [weak self] in self?.endBgTask() }
    }

    private func endRescue() {
        rescue = false
        endBgTask()
    }

    private func endBgTask() {
        guard bgTask != .invalid else { return }
        UIApplication.shared.endBackgroundTask(bgTask)
        bgTask = .invalid
    }

    private func prepare(_ u: String) {
        teardown()
        url = u
        retries = 0
        startedOnce = false
        lastState = ""
        lastTitle = ""
        pausedAt = nil
        if u.isEmpty { setPlaying(false) }
    }

    func play() {
        guard !url.isEmpty else { return }
        want = true
        let stale = pausedAt.map { Date().timeIntervalSince($0) > 3 } ?? false
        pausedAt = nil
        guard activateSession() else {
            want = false
            return emit("error", "audio session")
        }
        // Пауза дольше 3 с — подключаемся заново, чтобы играло «сейчас», а не старый кусок
        if stale || (stream == nil && av == nil) { return open() }
        if let av = av { av.play() } else { startIfReady() }
    }

    func pause() {
        want = false
        endRescue()
        pausedAt = Date()
        fadeTimer?.invalidate()
        if engineMode {
            node.pause()
            engine.pause()
        }
        av?.pause()
        setPlaying(false)
        emit("paused", "")
        let e = epoch
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) { [weak self] in
            guard let s = self, !s.want, s.epoch == e else { return }
            s.teardown() // на паузе эфир не качаем
        }
    }

    func stop() {
        want = false
        endRescue()
        teardown()
        setPlaying(false)
    }

    /// Кнопка ▶ вне приложения
    func resume() {
        if url.isEmpty, let last = YAiStore.last { return playItem(last) }
        play()
        onRemote?("adopt")
    }

    func setVolume(_ v: Float) {
        volume = max(0, min(1, v))
        applyVolume()
    }

    private func applyVolume() {
        engine.mainMixerNode.outputVolume = volume * gainFactor
        av?.volume = volume * gainFactor
    }

    func setEq(enabled: Bool, gains: [Float], bass: Float) {
        let rate = Float(format?.sampleRate ?? 44100)
        let b = max(0, min(12, bass))
        var boost = b
        for (i, f) in YAiPlayer.freqs.enumerated() {
            let g = max(-12, min(12, i < gains.count ? gains[i] : 0))
            boost = max(boost, g)
            eq.bands[i].gain = g
            eq.bands[i].bypass = abs(g) < 0.05 || f >= rate * 0.45
        }
        eq.bands[10].gain = b
        eq.bands[10].bypass = b < 0.05
        eq.globalGain = -boost * 0.8 // запас по громкости, чтобы усиление не «хрипело»
        eq.bypass = !enabled
    }

    func setBuffer(_ ms: Int) {
        bufferMs = max(500, min(15000, ms))
        av?.currentItem?.preferredForwardBufferDuration = Double(bufferMs) / 1000
    }

    func setViz(_ on: Bool) {
        vizOn = on
        updateTap()
    }

    func setQueue(_ items: [RadioItem], currentId: String) {
        queue = items
        if let it = items.first(where: { $0.id == currentId }) {
            current = it
            remember(it)
        }
    }

    // MARK: - Станции без участия веб-части

    func playItem(_ it: RadioItem, in list: [RadioItem]? = nil, fade: Double = 0) {
        if let l = list { queue = l }
        current = it
        remember(it)
        endRescue()
        prepare(it.url)
        nativeDriven = true
        setMeta(title: it.name, artist: it.subtitle.isEmpty ? "YAiPlay Radio" : it.subtitle, art: it.art)
        fadeIn(fade)
        play()
        onRemote?("adopt")
    }

    /// «Дальше / назад». Приложение на экране — решает оно (как на Android), иначе — сами.
    func step(_ d: Int) {
        if UIApplication.shared.applicationState == .active, let r = onRemote { return r(d > 0 ? "next" : "prev") }
        guard queue.count > 1 else { return }
        let i = queue.firstIndex { $0.id == current?.id } ?? 0
        playItem(queue[(i + d + queue.count) % queue.count])
    }

    @MainActor func toggleFromWidget() async {
        if want { return pause() }
        resume()
        for _ in 0..<40 where want && !playing { try? await Task.sleep(nanoseconds: 250_000_000) }
    }

    private func remember(_ it: RadioItem) {
        YAiStore.setJson("last", it.dict)
        YAiStore.defaults.set(it.name, forKey: "np_title")
        YAiStore.defaults.set(it.subtitle, forKey: "np_subtitle")
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: - Подключение

    private func open() {
        teardown()
        emit("buffering", "")
        let path = url.lowercased()
        if path.range(of: "\\.m3u8(\\?|#|$)", options: .regularExpression) != nil { openSystem() } else { openStream(keep: false) }
    }

    private func openStream(keep: Bool) {
        guard let u = URL(string: url) ?? url.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed).flatMap({ URL(string: $0) }) else { return fail("bad url") }
        if !keep { epoch += 1 }
        engineMode = true
        held = false
        streamSince = Date()
        let s = YAiStream()
        stream = s
        s.onPCM = { [weak self, weak s] b in if let self = self, self.stream === s { self.enqueue(b) } }
        s.onTitle = { [weak self, weak s] t in if let self = self, self.stream === s { self.title(t) } }
        s.onEnd = { [weak self, weak s] e in
            guard let self = self, self.stream === s else { return }
            self.stream = nil
            switch e {
            case .unsupported(let why):
                NSLog("[YAi] system player: %@", why)
                if self.startedOnce { self.reconnect(why) } else if self.want { self.openSystem() }
            case .failed(let why): self.reconnect(why)
            }
        }
        NSLog("[YAi] connect: %@", u.host ?? "")
        s.start(u)
    }

    private func enqueue(_ b: AVAudioPCMBuffer) {
        if format != b.format {
            rebuild(b.format)
            guard format != nil else { return }
        }
        if retries > 0, Date().timeIntervalSince(streamSince) > 15 { retries = 0 } // связь снова устойчива
        let n = Int64(b.frameLength)
        queued += n
        let e = epoch
        node.scheduleBuffer(b, completionCallbackType: .dataPlayedBack) { [weak self] _ in
            DispatchQueue.main.async {
                guard let s = self, s.epoch == e else { return }
                s.queued -= n
                s.checkBuffer()
            }
        }
        let sec = Double(queued) / b.format.sampleRate
        if sec > 60 && !held {
            held = true
            stream?.hold(true)
        }
        startIfReady()
    }

    private func checkBuffer() {
        guard let f = format else { return }
        if held && Double(queued) / f.sampleRate < 30 {
            held = false
            stream?.hold(false)
        }
        if queued <= 0 && want && playing { // запас кончился — копим заново
            node.pause()
            setPlaying(false)
            emit("buffering", "underrun")
        }
    }

    private func startIfReady() {
        guard want, engineMode, !playing, let f = format, Double(queued) / f.sampleRate * 1000 >= Double(bufferMs) else { return }
        do {
            if !engine.isRunning { try engine.start() }
        } catch {
            NSLog("[YAi] engine: %@", "\(error)")
            return openSystem()
        }
        node.play()
        started()
    }

    private func rebuild(_ f: AVAudioFormat) {
        removeTap()
        epoch += 1
        queued = 0
        node.stop()
        engine.stop()
        engine.disconnectNodeOutput(node)
        engine.disconnectNodeOutput(eq)
        engine.connect(node, to: eq, format: f)
        engine.connect(eq, to: engine.mainMixerNode, format: f)
        format = f
        applyVolume()
        engine.prepare()
        if playing { setPlaying(false) }
        updateTap()
    }

    private func openSystem() {
        teardown()
        guard want, let u = URL(string: url) else { return fail("bad url") }
        engineMode = false
        let item = AVPlayerItem(url: u)
        item.preferredForwardBufferDuration = Double(bufferMs) / 1000
        let out = AVPlayerItemMetadataOutput(identifiers: nil)
        out.setDelegate(self, queue: .main)
        item.add(out)
        avOutput = out
        let p = AVPlayer(playerItem: item)
        p.volume = volume * gainFactor
        av = p
        let e = epoch
        avObservers = [
            item.observe(\.status) { [weak self] it, _ in
                guard it.status == .failed else { return }
                let why = it.error?.localizedDescription ?? "failed"
                DispatchQueue.main.async { if self?.epoch == e { self?.reconnect(why) } }
            },
            p.observe(\.timeControlStatus) { [weak self] pl, _ in
                let st = pl.timeControlStatus
                DispatchQueue.main.async {
                    guard let s = self, s.epoch == e, s.want else { return }
                    if st == .playing { s.started() } else if st == .waitingToPlayAtSpecifiedRate {
                        s.setPlaying(false)
                        s.emit("buffering", "")
                    }
                }
            },
        ]
        NotificationCenter.default.addObserver(self, selector: #selector(avEnded(_:)), name: .AVPlayerItemFailedToPlayToEndTime, object: item)
        NotificationCenter.default.addObserver(self, selector: #selector(avEnded(_:)), name: .AVPlayerItemDidPlayToEndTime, object: item)
        p.play()
    }

    @objc private func avEnded(_ n: Notification) {
        DispatchQueue.main.async { [weak self] in
            guard let s = self, let item = n.object as? AVPlayerItem, item === s.av?.currentItem else { return }
            s.reconnect("ended")
        }
    }

    private func started() {
        startedOnce = true
        skips = 0
        endRescue()
        let e = epoch
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) { [weak self] in
            if let s = self, s.epoch == e, s.playing { s.retries = 0 }
        }
        setPlaying(true)
        NSLog("[YAi] playing via %@", engineMode ? "engine" : "system")
        emit("playing", "")
    }

    /// Уже играло и оборвалось — тихо переподключаемся: на экране 2 минуты, в фоне около 5 минут (тоннель, лифт). Не стартовало — ошибка: веб-часть проверит станцию.
    private func reconnect(_ why: String) {
        guard want else { return }
        NSLog("[YAi] lost: %@", why)
        if retries == 0 { lostSince = Date() }
        let limit: TimeInterval = UIApplication.shared.applicationState == .active ? 120 : 300
        guard startedOnce, Date().timeIntervalSince(lostSince) < limit else { return fail(why) }
        retries += 1
        beginRescue()
        if !playing { emit("buffering", "reconnect:" + why) }
        let e = epoch, system = !engineMode
        DispatchQueue.main.asyncAfter(deadline: .now() + min(8, 1.5 * Double(retries))) { [weak self] in
            guard let s = self, s.want, s.epoch == e else { return }
            if system { s.openSystem() } else { s.openStream(keep: true) } // запас в буфере продолжает играть
        }
    }

    private func fail(_ why: String) {
        endRescue()
        teardown()
        setPlaying(false)
        if nativeDriven, UIApplication.shared.applicationState != .active, skips < 5, queue.count > 1 {
            skips += 1
            return step(1)
        }
        want = false
        emit("error", why)
    }

    private func teardown() {
        epoch += 1
        stream?.cancel()
        stream = nil
        removeTap()
        node.stop()
        queued = 0
        held = false
        if engine.isRunning && !rescue { engine.pause() }
        avObservers.forEach { $0.invalidate() }
        avObservers = []
        if let item = av?.currentItem {
            NotificationCenter.default.removeObserver(self, name: .AVPlayerItemFailedToPlayToEndTime, object: item)
            NotificationCenter.default.removeObserver(self, name: .AVPlayerItemDidPlayToEndTime, object: item)
        }
        av?.pause()
        av = nil
        avOutput = nil
        playing = false
        format = nil
    }

    // MARK: - Состояние и карточка

    private func setPlaying(_ on: Bool) {
        playing = on
        if YAiStore.playing != want && (on || !want) {
            YAiStore.defaults.set(want, forKey: "np_playing")
            WidgetCenter.shared.reloadAllTimelines()
        }
        updateTap()
        updateCard()
    }

    private func emit(_ st: String, _ msg: String) {
        if st == lastState && msg.isEmpty { return }
        lastState = st
        onState?(st, msg)
    }

    private func title(_ t: String) {
        guard t != lastTitle else { return } // станции повторяют название каждые несколько секунд
        lastTitle = t
        NSLog("[YAi] title: %@", t)
        onTitle?(t)
        // Песня на экране блокировки меняется сама, даже если страница «спит»
        setMeta(title: t, artist: current?.name ?? metaArtist, art: metaArt)
    }

    func setMeta(title: String, artist: String, art: String) {
        metaTitle = title.isEmpty ? "YAiPlay Radio" : title
        metaArtist = artist
        metaArt = art
        updateCard()
        loadArt(art)
    }

    private func updateCard() {
        let info = MPNowPlayingInfoCenter.default()
        guard !url.isEmpty else {
            info.nowPlayingInfo = nil
            return
        }
        var d: [String: Any] = [
            MPMediaItemPropertyTitle: metaTitle,
            MPMediaItemPropertyArtist: metaArtist,
            MPMediaItemPropertyAlbumTitle: "YAiPlay Radio",
            MPNowPlayingInfoPropertyIsLiveStream: true,
            MPNowPlayingInfoPropertyPlaybackRate: want ? 1.0 : 0.0,
            MPNowPlayingInfoPropertyMediaType: MPNowPlayingInfoMediaType.audio.rawValue,
        ]
        if let a = artwork { d[MPMediaItemPropertyArtwork] = a }
        info.nowPlayingInfo = d
        info.playbackState = want ? .playing : .paused
    }

    private func loadArt(_ s: String) {
        guard s != artLoaded || artwork == nil else { return }
        artLoaded = s
        let use: (UIImage?) -> Void = { [weak self] img in
            guard let self = self, self.artLoaded == s, let img = img ?? UIImage(named: "Logo") else { return }
            self.artwork = MPMediaItemArtwork(boundsSize: img.size) { _ in img }
            self.updateCard()
        }
        if s.hasPrefix("data:"), let comma = s.firstIndex(of: ",") {
            return use(Data(base64Encoded: String(s[s.index(after: comma)...])).flatMap { UIImage(data: $0) })
        }
        guard s.hasPrefix("http"), let u = URL(string: s) else { return use(nil) }
        URLSession.shared.dataTask(with: URLRequest(url: u, timeoutInterval: 10)) { d, _, _ in
            let img = d.flatMap { UIImage(data: $0) }
            DispatchQueue.main.async { use(img) }
        }.resume()
    }

    // MARK: - Спектр

    private func updateTap() {
        if vizOn && engineMode && playing && !tapOn, let f = format {
            tapOn = true
            let sp = YAiSpectrum(sampleRate: f.sampleRate)
            eq.installTap(onBus: 0, bufferSize: 2048, format: nil) { [weak self] b, _ in
                guard let ch = b.floatChannelData else { return }
                let chans = (0..<Int(b.format.channelCount)).map { UnsafePointer(ch[$0]) }
                let frames = sp.feed(chans, frames: Int(b.frameLength))
                for (i, bars) in frames.enumerated() { // iOS отдаёт звук кусками по ~0,1 с — раскладываем кадры по времени
                    DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) / 30) { self?.onViz?(bars) }
                }
            }
        } else if tapOn && !(vizOn && engineMode && playing) {
            removeTap()
        }
    }

    private func removeTap() {
        guard tapOn else { return }
        tapOn = false
        eq.removeTap(onBus: 0)
    }

    // MARK: - Таймер сна и плавное нарастание

    var sleepLeft: Double { sleepAt.map { max(0, $0.timeIntervalSinceNow) } ?? -1 }

    func setSleep(_ sec: Double) {
        sleepTimer?.invalidate()
        sleepTimer = nil
        if gainFactor != 1 && fadeTimer == nil {
            gainFactor = 1
            applyVolume()
        }
        guard sec > 0 else {
            sleepAt = nil
            return
        }
        sleepAt = Date().addingTimeInterval(sec)
        let t = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in self?.sleepTick() }
        RunLoop.main.add(t, forMode: .common)
        sleepTimer = t
    }

    private func sleepTick() {
        let left = sleepLeft
        if left <= 0 {
            sleepTimer?.invalidate()
            sleepTimer = nil
            sleepAt = nil
            if want { pause() }
            gainFactor = 1
            applyVolume()
            onRemote?("adopt")
        } else if left <= 20 {
            gainFactor = max(0.02, Float(left / 20))
            applyVolume()
        }
    }

    private func fadeIn(_ sec: Double) {
        fadeTimer?.invalidate()
        fadeTimer = nil
        gainFactor = sec > 0 ? 0.05 : 1
        applyVolume()
        guard sec > 0 else { return }
        var since: Date?
        let t = Timer(timeInterval: 0.25, repeats: true) { [weak self] t in
            guard let s = self else { return t.invalidate() }
            guard s.playing else { return }
            let from = since ?? Date()
            since = from
            let k = min(1, Date().timeIntervalSince(from) / sec)
            s.gainFactor = Float(0.05 + 0.95 * k)
            s.applyVolume()
            if k >= 1 {
                t.invalidate()
                s.fadeTimer = nil
            }
        }
        RunLoop.main.add(t, forMode: .common)
        fadeTimer = t
    }

    // MARK: - Звуковая система iOS

    @discardableResult
    func activateSession() -> Bool {
        let s = AVAudioSession.sharedInstance()
        do {
            try s.setCategory(.playback, mode: .default)
            try s.setActive(true)
            return true
        } catch {
            NSLog("[YAi] session: %@", "\(error)")
            return false
        }
    }

    private var interrupted = false

    @objc private func interruption(_ n: Notification) {
        guard let raw = n.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt, let type = AVAudioSession.InterruptionType(rawValue: raw) else { return }
        let opts = AVAudioSession.InterruptionOptions(rawValue: n.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0)
        DispatchQueue.main.async { [self] in
            if type == .began { // звонок, будильник, другое приложение
                interrupted = want
                if want { pause() }
            } else if interrupted {
                interrupted = false
                if opts.contains(.shouldResume) { resume() }
            }
        }
    }

    @objc private func routeChange(_ n: Notification) {
        guard let raw = n.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt, AVAudioSession.RouteChangeReason(rawValue: raw) == .oldDeviceUnavailable else { return }
        DispatchQueue.main.async { [self] in if want { pause() } } // выдернули наушники — пауза
    }

    /// Сменился выход звука (наушники, AirPlay, машина): iOS останавливает движок — запускаем снова
    @objc private func engineChanged() {
        DispatchQueue.main.async { [self] in
            guard engineMode, want, format != nil, !engine.isRunning else { return }
            open()
        }
    }

    @objc private func mediaReset() {
        DispatchQueue.main.async { [self] in if want { open() } }
    }
}

extension YAiPlayer: AVPlayerItemMetadataOutputPushDelegate {
    func metadataOutput(_ output: AVPlayerItemMetadataOutput, didOutputTimedMetadataGroups groups: [AVTimedMetadataGroup], from track: AVPlayerItemTrack?) {
        for item in groups.flatMap({ $0.items }) {
            let key = (item.identifier?.rawValue ?? "") + (item.key as? String ?? "")
            guard key.contains("StreamTitle") || item.commonKey == .commonKeyTitle || key.contains("TIT2"), let t = item.stringValue?.trimmingCharacters(in: .whitespaces), !t.isEmpty else { continue }
            title(t)
            return
        }
    }
}
