import Capacitor
import UIKit
import UserNotifications

@main
class AppDelegate: UIResponder, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        YAiPlayer.shared.setup()
        UNUserNotificationCenter.current().delegate = self
        #if DEBUG
        // Только для автопроверки: открыть ссылку сразу при запуске
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "-YAiOpen"), i + 1 < args.count, let u = URL(string: args[i + 1]) { YAiNativePlugin.open(u) }
        #endif
        return true
    }

    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let car = session.role == .carTemplateApplication
        let c = UISceneConfiguration(name: car ? "CarPlay" : "Phone", sessionRole: session.role)
        c.delegateClass = car ? CarPlayScene.self : SceneDelegate.self
        return c
    }

    func applicationWillTerminate(_ application: UIApplication) { YAiPlayer.shared.stop() }

    // Будильник-уведомление: приложение на экране — включаем станцию сразу, иначе — по нажатию
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent n: UNNotification, withCompletionHandler done: @escaping (UNNotificationPresentationOptions) -> Void) {
        guard n.request.identifier.hasPrefix(YAiAlarm.noteId) else { return done([.banner, .sound]) }
        DispatchQueue.main.async { YAiAlarm.ring() }
        done([.banner])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive r: UNNotificationResponse, withCompletionHandler done: @escaping () -> Void) {
        if r.notification.request.identifier.hasPrefix(YAiAlarm.noteId) { DispatchQueue.main.async { YAiAlarm.ring() } }
        done()
    }
}

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let ws = scene as? UIWindowScene else { return }
        let w = UIWindow(windowScene: ws)
        w.backgroundColor = UIColor(red: 0.055, green: 0.035, blue: 0.14, alpha: 1)
        w.rootViewController = MainViewController()
        window = w
        w.makeKeyAndVisible()
        options.urlContexts.forEach { YAiNativePlugin.open($0.url) }
    }

    func scene(_ scene: UIScene, openURLContexts contexts: Set<UIOpenURLContext>) {
        contexts.forEach { YAiNativePlugin.open($0.url) }
    }
}

class MainViewController: CAPBridgeViewController {
    #if DEBUG
    private var pageLoad: NSKeyValueObservation?
    /// Автопроверка на GitHub: -YAiJS <код> выполняется на странице после запуска, результат — в журнал
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-YAiJS"), i + 1 < args.count else { return }
        var web = 0
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in // сменился процесс — страницу перезапустила сама iOS
            let id = (self?.webView?.value(forKey: "_webProcessIdentifier") as? NSNumber)?.intValue ?? 0
            if id != web { NSLog("[YAi] web process: %d -> %d", web, id) }
            web = id
        }
        pageLoad = webView?.observe(\.isLoading, options: [.new]) { w, _ in NSLog("[YAi] page loading=%d", w.isLoading ? 1 : 0) }
        Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in
            let p = YAiPlayer.shared
            NSLog("[YAi] beat: want=%d playing=%d state=%d", p.want ? 1 : 0, p.playing ? 1 : 0, UIApplication.shared.applicationState.rawValue)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 9) { [weak self] in
            self?.webView?.callAsyncJavaScript(args[i + 1], arguments: [:], in: nil, in: .page) { r in
                switch r {
                case .success(let v): NSLog("[YAi] js: %@", "\(v)")
                case .failure(let e): NSLog("[YAi] js FAIL: %@", "\(e)")
                }
            }
        }
    }
    #endif

    override func capacitorDidLoad() {
        bridge?.registerPluginInstance(YAiNativePlugin())
        #if DEBUG
        webView?.isInspectable = true
        #endif
        webView?.allowsBackForwardNavigationGestures = false
        webView?.scrollView.bounces = false
        webView?.scrollView.contentInsetAdjustmentBehavior = .never
    }
}
