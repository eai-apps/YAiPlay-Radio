# CarPlay

Код готов (`ios/App/CarPlayScene.swift`): Избранное, Недавние, Radio Record, экран «Исполняется».
Без права от Apple сборку с CarPlay нельзя подписать, поэтому в проекте оно пока не включено.

1. После покупки Apple Developer подать заявку: https://developer.apple.com/contact/carplay/ → тип приложения **Audio**.
2. Когда Apple одобрит: в `ios/project.yml` в `entitlements` приложения добавить `com.apple.developer.carplay-audio: true`.
3. Собрать заново. До этого в описании App Store CarPlay не упоминать.
