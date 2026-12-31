import AVFoundation
import AudioToolbox

/// Загрузка и декодирование эфира MP3/AAC (Icecast, Shoutcast): сеть → ICY → AudioFileStream → PCM.
/// Работает в своей очереди, результаты отдаёт в главный поток.
final class YAiStream: NSObject, URLSessionDataDelegate {
    enum End {
        /// Не MP3/AAC или сервер отвечает не по HTTP — такой поток умеет играть системный плеер
        case unsupported(String)
        case failed(String)
    }

    var onPCM: ((AVAudioPCMBuffer) -> Void)?
    var onTitle: ((String) -> Void)?
    var onEnd: ((End) -> Void)?

    private let queue = DispatchQueue(label: "yai.stream", qos: .userInitiated)
    private var session: URLSession?
    private var task: URLSessionDataTask?
    private var icy = IcyParser(interval: 0)
    private var file: AudioFileStreamID?
    private var converter: AVAudioConverter?
    private var input: AVAudioFormat?
    private var output: AVAudioFormat?
    private var finished = false
    private var badPackets = 0

    func start(_ url: URL) {
        var r = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        r.setValue("1", forHTTPHeaderField: "Icy-MetaData")
        r.setValue("YAiPlayer/1.0 (iOS)", forHTTPHeaderField: "User-Agent")
        let c = URLSessionConfiguration.ephemeral
        c.timeoutIntervalForRequest = 20
        c.timeoutIntervalForResource = 7 * 24 * 3600
        c.urlCache = nil
        c.waitsForConnectivity = false
        let q = OperationQueue()
        q.maxConcurrentOperationCount = 1
        q.underlyingQueue = queue
        let s = URLSession(configuration: c, delegate: self, delegateQueue: q)
        session = s
        task = s.dataTask(with: r)
        task?.resume()
    }

    func cancel() {
        onPCM = nil
        onTitle = nil
        onEnd = nil
        session?.invalidateAndCancel() // делегат освободится, когда сессия закроется
        queue.async { [self] in
            finished = true
            closeFile()
        }
    }

    /// Сервер отдаёт быстрее, чем играем, — придерживаем загрузку
    func hold(_ on: Bool) {
        if on { task?.suspend() } else { task?.resume() }
    }

    private func closeFile() {
        if let f = file { AudioFileStreamClose(f) }
        file = nil
        converter = nil
    }

    private func end(_ e: End) {
        if finished { return }
        finished = true
        closeFile()
        session?.invalidateAndCancel()
        DispatchQueue.main.async { [weak self] in self?.onEnd?(e) }
    }

    // MARK: URLSession

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse, completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        guard !finished, let http = response as? HTTPURLResponse else { return completionHandler(.cancel) }
        NSLog("[YAi] answer: %d %@", http.statusCode, http.mimeType ?? "")
        if http.statusCode >= 400 {
            completionHandler(.cancel)
            return end(.failed("HTTP \(http.statusCode)"))
        }
        let type = (http.mimeType ?? "").lowercased()
        var hint: AudioFileTypeID = 0
        if type.contains("aac") { hint = kAudioFileAAC_ADTSType } else if type.contains("mpeg") || type.contains("mp3") { hint = kAudioFileMP3Type }
        let other = type.contains("mpegurl") || type.contains("ogg") || type.contains("opus") || type.contains("flac") || type.contains("scpls") || type.contains("html") || type.hasPrefix("video/")
        if other || (hint == 0 && !type.hasPrefix("audio/") && !type.contains("octet-stream") && !type.isEmpty) {
            completionHandler(.cancel)
            return end(.unsupported(type))
        }
        icy = IcyParser(interval: Int(http.value(forHTTPHeaderField: "icy-metaint") ?? "") ?? 0)
        let me = Unmanaged.passUnretained(self).toOpaque()
        let st = AudioFileStreamOpen(me, { client, _, property, _ in
            Unmanaged<YAiStream>.fromOpaque(client).takeUnretainedValue().property(property)
        }, { client, bytes, count, data, packets in
            Unmanaged<YAiStream>.fromOpaque(client).takeUnretainedValue().packets(Int(bytes), Int(count), data, packets)
        }, hint, &file)
        if st != noErr {
            completionHandler(.cancel)
            return end(.unsupported("parser \(st)"))
        }
        completionHandler(.allow)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        guard !finished, let file = file else { return }
        let (audio, titles) = icy.feed(data)
        for t in titles { DispatchQueue.main.async { [weak self] in self?.onTitle?(t) } }
        guard !audio.isEmpty else { return }
        let st = audio.withUnsafeBytes { AudioFileStreamParseBytes(file, UInt32($0.count), $0.baseAddress, []) }
        if st != noErr && converter == nil { end(.unsupported("parse \(st)")) }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard let e = error as NSError? else { return end(.failed("ended")) }
        if e.code == NSURLErrorCancelled { return }
        // Старые Shoutcast отвечают «ICY 200 OK» вместо HTTP — это понимает только системный плеер
        let odd = [NSURLErrorBadServerResponse, NSURLErrorCannotParseResponse, NSURLErrorNetworkConnectionLost].contains(e.code)
        end(odd && converter == nil ? .unsupported("net \(e.code)") : .failed("net \(e.code)"))
    }

    // MARK: Разбор и декодирование

    private func property(_ id: AudioFileStreamPropertyID) {
        guard id == kAudioFileStreamProperty_ReadyToProducePackets, converter == nil, let file = file else { return }
        var formats: [AudioStreamBasicDescription] = []
        // HE-AAC описывается несколькими форматами, лучший — первым
        var size: UInt32 = 0
        var writable: DarwinBoolean = false
        if AudioFileStreamGetPropertyInfo(file, kAudioFileStreamProperty_FormatList, &size, &writable) == noErr, size > 0 {
            var items = [AudioFormatListItem](repeating: AudioFormatListItem(), count: Int(size) / MemoryLayout<AudioFormatListItem>.stride)
            if AudioFileStreamGetProperty(file, kAudioFileStreamProperty_FormatList, &size, &items) == noErr { formats = items.map { $0.mASBD } }
        }
        var basic = AudioStreamBasicDescription()
        size = UInt32(MemoryLayout<AudioStreamBasicDescription>.size)
        if AudioFileStreamGetProperty(file, kAudioFileStreamProperty_DataFormat, &size, &basic) == noErr { formats.append(basic) }
        for var f in formats {
            guard f.mSampleRate > 0, f.mChannelsPerFrame > 0, let inFmt = AVAudioFormat(streamDescription: &f),
                  let outFmt = AVAudioFormat(standardFormatWithSampleRate: f.mSampleRate, channels: min(2, f.mChannelsPerFrame)),
                  let c = AVAudioConverter(from: inFmt, to: outFmt) else { continue }
            var cookie: UInt32 = 0
            if AudioFileStreamGetPropertyInfo(file, kAudioFileStreamProperty_MagicCookieData, &cookie, &writable) == noErr, cookie > 0 {
                var d = Data(count: Int(cookie))
                let st = d.withUnsafeMutableBytes { AudioFileStreamGetProperty(file, kAudioFileStreamProperty_MagicCookieData, &cookie, $0.baseAddress!) }
                if st == noErr { c.magicCookie = d }
            }
            input = inFmt
            output = outFmt
            converter = c
            return
        }
        end(.unsupported("codec"))
    }

    private func packets(_ bytes: Int, _ count: Int, _ data: UnsafeRawPointer, _ desc: UnsafeMutablePointer<AudioStreamPacketDescription>?) {
        guard !finished, let converter = converter, let input = input, let output = output, count > 0, let desc = desc else { return }
        var biggest = 1
        for i in 0..<count { biggest = max(biggest, Int(desc[i].mDataByteSize)) }
        let comp = AVAudioCompressedBuffer(format: input, packetCapacity: AVAudioPacketCount(count), maximumPacketSize: biggest)
        var offset = 0
        for i in 0..<count {
            let n = Int(desc[i].mDataByteSize)
            guard offset + n <= Int(comp.byteCapacity) else { return }
            comp.data.advanced(by: offset).copyMemory(from: data.advanced(by: Int(desc[i].mStartOffset)), byteCount: n)
            comp.packetDescriptions?[i] = AudioStreamPacketDescription(mStartOffset: Int64(offset), mVariableFramesInPacket: desc[i].mVariableFramesInPacket, mDataByteSize: UInt32(n))
            offset += n
        }
        comp.byteLength = UInt32(offset)
        comp.packetCount = AVAudioPacketCount(count)

        let perPacket = max(1024, Int(input.streamDescription.pointee.mFramesPerPacket))
        guard let pcm = AVAudioPCMBuffer(pcmFormat: output, frameCapacity: AVAudioFrameCount(perPacket * count * 2 + 4096)) else { return }
        var fed = false
        var err: NSError?
        let st = converter.convert(to: pcm, error: &err) { _, status in
            if fed {
                status.pointee = .noDataNow
                return nil
            }
            fed = true
            status.pointee = .haveData
            return comp
        }
        if st == .error || pcm.frameLength == 0 {
            if st == .error {
                converter.reset()
                badPackets += 1
                if badPackets > 40 { end(.unsupported("decode")) }
            }
            return
        }
        badPackets = 0
        DispatchQueue.main.async { [weak self] in self?.onPCM?(pcm) }
    }
}
