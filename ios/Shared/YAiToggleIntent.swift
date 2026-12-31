import AppIntents

/// Кнопка ▶/⏸ виджета. Система выполняет её в процессе приложения, поэтому радио включается, не открывая экран.
@available(iOS 17.0, *)
struct YAiToggleIntent: AudioPlaybackIntent {
    static var title: LocalizedStringResource = "Включить или остановить радио"
    static var isDiscoverable: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        #if YAI_APP
        await YAiPlayer.shared.toggleFromWidget()
        #endif
        return .result()
    }
}
