import AVFoundation
import Speech

/// Голосовой поиск: распознавание речи системы. На время записи радио ставится на паузу.
@MainActor final class YAiSpeech {
    static let shared = YAiSpeech()
    private let engine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var done: ((Result<String, Error>) -> Void)?
    private var text = ""
    private var resumeRadio = false
    private var silence: Timer?

    struct Problem: LocalizedError {
        let errorDescription: String?
    }

    func start(_ lang: String, _ cb: @escaping (Result<String, Error>) -> Void) {
        finish()
        SFSpeechRecognizer.requestAuthorization { st in
            AVAudioSession.sharedInstance().requestRecordPermission { mic in
                DispatchQueue.main.async {
                    guard st == .authorized, mic else { return cb(.failure(Problem(errorDescription: "Разрешите микрофон и распознавание речи: «Настройки» → «YAiPlay Radio»"))) }
                    self.listen(lang, cb)
                }
            }
        }
    }

    private func listen(_ lang: String, _ cb: @escaping (Result<String, Error>) -> Void) {
        guard let rec = SFSpeechRecognizer(locale: Locale(identifier: lang)), rec.isAvailable else { return cb(.failure(Problem(errorDescription: "Голосовой ввод сейчас недоступен"))) }
        resumeRadio = YAiPlayer.shared.want
        if resumeRadio { YAiPlayer.shared.pause() }
        done = cb
        text = ""
        do {
            let s = AVAudioSession.sharedInstance()
            try s.setCategory(.record, mode: .measurement, options: .duckOthers)
            try s.setActive(true)
            let r = SFSpeechAudioBufferRecognitionRequest()
            r.shouldReportPartialResults = true
            request = r
            let mic = engine.inputNode
            let f = mic.outputFormat(forBus: 0)
            guard f.sampleRate > 0 else { throw Problem(errorDescription: "Микрофон недоступен") }
            mic.installTap(onBus: 0, bufferSize: 1024, format: f) { b, _ in r.append(b) }
            engine.prepare()
            try engine.start()
            wait(6)
            task = rec.recognitionTask(with: r) { [weak self] res, err in
                DispatchQueue.main.async {
                    guard let self = self, self.done != nil else { return }
                    if let t = res?.bestTranscription.formattedString, !t.isEmpty {
                        self.text = t
                        self.wait(1.3) // замолчали — считаем, что фраза закончена
                    }
                    if err != nil || res?.isFinal == true { self.finish() }
                }
            }
        } catch {
            text = ""
            let e = error
            done = nil
            cb(.failure(e))
            finish()
        }
    }

    private func wait(_ sec: Double) {
        silence?.invalidate()
        silence = Timer.scheduledTimer(withTimeInterval: sec, repeats: false) { [weak self] _ in
            Task { @MainActor in self?.finish() }
        }
    }

    func finish() {
        silence?.invalidate()
        silence = nil
        if engine.isRunning {
            engine.stop()
            engine.inputNode.removeTap(onBus: 0)
        }
        request?.endAudio()
        request = nil
        task?.cancel()
        task = nil
        let cb = done
        done = nil
        cb?(.success(text))
        if resumeRadio {
            resumeRadio = false
            YAiPlayer.shared.resume()
        }
    }
}
