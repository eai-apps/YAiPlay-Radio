import XCTest

/// Проходит по приложению, проверяет главное и сохраняет снимки (папка — SHOT_DIR).
final class YAiUITests: XCTestCase {
    private var app: XCUIApplication!
    private var pad: Bool { UIDevice.current.userInterfaceIdiom == .pad }

    override func setUp() {
        continueAfterFailure = true
        app = XCUIApplication()
        addUIInterruptionMonitor(withDescription: "system") { a in
            for t in ["Разрешить", "Allow", "OK"] where a.buttons[t].exists {
                a.buttons[t].tap()
                return true
            }
            return false
        }
    }

    private func shot(_ name: String) {
        let s = XCUIScreen.main.screenshot()
        let a = XCTAttachment(screenshot: s)
        a.name = name
        a.lifetime = .keepAlways
        add(a)
        if let d = ProcessInfo.processInfo.environment["SHOT_DIR"] {
            try? FileManager.default.createDirectory(atPath: d, withIntermediateDirectories: true)
            try? s.pngRepresentation.write(to: URL(fileURLWithPath: "\(d)/\(name).png"))
        }
    }

    private func button(_ text: String) -> XCUIElement {
        app.webViews.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", text)).firstMatch
    }

    private func text(_ s: String) -> XCUIElement {
        app.webViews.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] %@", s)).firstMatch
    }

    @discardableResult private func tap(_ s: String, _ wait: TimeInterval = 8) -> Bool {
        let b = button(s)
        guard b.waitForExistence(timeout: wait) else {
            XCTFail("нет кнопки «\(s)»")
            return false
        }
        b.tap()
        return true
    }

    private func section(_ phone: String, _ padName: String) {
        if pad { tap(padName) } else {
            tap("Ещё")
            sleep(1)
            tap(phone)
        }
        sleep(4)
    }

    private func start(_ url: String? = nil) {
        app.launchArguments = url.map { ["-YAiOpen", $0] } ?? []
        app.launch()
        XCTAssertTrue(app.webViews.firstMatch.waitForExistence(timeout: 40))
        sleep(9)
    }

    func test1Screens() {
        start()
        shot("01-main")
        for bad in ["PRO", "VIP", "PREMIUM", "купить", "Платная"] {
            XCTAssertFalse(app.webViews.descendants(matching: .any).matching(NSPredicate(format: "label MATCHES[c] %@", ".*\\b\(bad)\\b.*")).firstMatch.exists, "на главной есть «\(bad)»")
        }
        if !pad {
            tap("Ещё")
            sleep(1)
            shot("02-more")
            tap("Закрыть")
        }
        tap("Жанры")
        sleep(4)
        shot("03-genres")
        section("Глобус", "Глобус радио")
        sleep(6)
        shot("04-globe")
        section("Настроение", "Настроение")
        shot("05-moods")
        section("Веб-камеры", "Веб-камеры")
        shot("06-webcams")
        section("Оформление", "Оформление")
        XCTAssertTrue(text("Темы").exists)
        shot("07-themes")
        section("О проекте", "Информация")
        shot("08-info")
        section("История", "История эфиров")
        shot("09-history")
    }

    /// Тестовая станция → играет → эквалайзер → таймер сна → будильник
    func test2Player() {
        let st = "[\"test-live-0001\",\"YAi Test FM\",\"http://127.0.0.1:8765/live.mp3\",\"\",\"Test\"]"
        let b64 = Data(st.utf8).base64EncodedString().replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: "")
        start("yaiplayradio://open?h=%23st%3D\(b64)")
        shot("10-shared")
        tap("Слушать", 15)
        sleep(9)
        shot("11-player")
        XCTAssertTrue(app.webViews.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", "Проверка")).firstMatch.waitForExistence(timeout: 10), "нет названия песни из потока")
        if tap("Эквалайзер") {
            sleep(2)
            tap("Мощный бас")
            sleep(3)
            shot("12-equalizer")
            tap("Закрыть")
        }
        if tap("Будильник") {
            sleep(2)
            shot("13-alarm")
            tap("Отмена")
        }
        // Экран блокировки / фон: приложение свёрнуто, эфир продолжается
        XCUIDevice.shared.press(.home)
        sleep(6)
        shot("14-home")
        app.activate()
        sleep(3)
        shot("15-back")
    }
}
