import CarPlay

/// CarPlay: Избранное, Недавние, Radio Record и экран «Исполняется» — как Android Auto в Android-версии.
/// Включится, когда Apple выдаст аккаунту право com.apple.developer.carplay-audio (см. ios/store/CARPLAY.md).
class CarPlayScene: UIResponder, CPTemplateApplicationSceneDelegate {
    private var controller: CPInterfaceController?
    private static let folders = [("fav", "Избранное", "heart.fill"), ("recent", "Недавние", "clock.fill"), ("record", "Radio Record", "flame.fill")]

    func templateApplicationScene(_ scene: CPTemplateApplicationScene, didConnect controller: CPInterfaceController) {
        self.controller = controller
        NotificationCenter.default.addObserver(self, selector: #selector(reload), name: .yaiLibrary, object: nil)
        reload()
    }

    func templateApplicationScene(_ scene: CPTemplateApplicationScene, didDisconnectInterfaceController controller: CPInterfaceController) {
        NotificationCenter.default.removeObserver(self)
        self.controller = nil
    }

    @objc private func reload() {
        let tabs: [CPTemplate] = CarPlayScene.folders.compactMap { key, name, icon in
            let list = Array(YAiStore.library(key).prefix(CPListTemplate.maximumItemCount))
            guard !list.isEmpty else { return nil }
            let rows = list.map { st -> CPListItem in
                let row = CPListItem(text: st.name, detailText: st.subtitle)
                row.handler = { [weak self] _, done in
                    YAiPlayer.shared.playItem(st, in: list)
                    self?.controller?.pushTemplate(CPNowPlayingTemplate.shared, animated: true) { _, _ in }
                    done()
                }
                return row
            }
            let t = CPListTemplate(title: name, sections: [CPListSection(items: rows)])
            t.tabTitle = name
            t.tabImage = UIImage(systemName: icon)
            return t
        }
        if tabs.isEmpty {
            let empty = CPListTemplate(title: "YAiPlay Radio", sections: [])
            empty.emptyViewTitleVariants = ["Откройте YAiPlay Radio на телефоне"]
            empty.emptyViewSubtitleVariants = ["и добавьте станции в избранное"]
            controller?.setRootTemplate(empty, animated: false) { _, _ in }
        } else {
            controller?.setRootTemplate(CPTabBarTemplate(templates: tabs), animated: false) { _, _ in }
        }
    }
}
