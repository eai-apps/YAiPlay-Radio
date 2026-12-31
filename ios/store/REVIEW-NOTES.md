# App Review Notes (вставить в App Store Connect → App Review Information → Notes)

YAiPlay Radio is an internet radio tuner. No sign-in is needed to review the app.

HOW TO TEST
1. Open the app and tap any station. Audio starts and continues in the background, on the Lock Screen and in Control Center.
2. In the full-screen player: Эквалайзер (Equalizer), Будильник (Alarm), Таймер сна (Sleep timer).
3. Ещё → Оформление (More → Appearance): colour themes. All features are available to everyone.
4. Optional account: Ещё → Вход и синхронизация (More → Sign in & sync). It only syncs favourites and playlists. The account can be deleted on the same screen: “Удалить аккаунт”.

BACKGROUND AUDIO
UIBackgroundModes “audio” is used only for continuous radio playback started by the user.

ALARM
On iOS 26 and later the app uses AlarmKit for one alarm the user sets. Earlier versions use a local notification. The app does not start audio by itself.

APP TRANSPORT SECURITY
NSAllowsArbitraryLoads is enabled because many broadcasters still stream over plain HTTP, and the stream address is chosen by the user from an open directory at run time, so exception domains cannot be listed in advance. Our own API uses HTTPS only.

CONTENT AND RIGHTS (Guidelines 5.2.2, 5.2.3)
- The app does not host, copy, re-stream, record or download audio. The device connects directly to each broadcaster's own public stream.
- The station directory comes from Radio Browser (radio-browser.info), an open community directory, and laut.fm. Station names and logos identify the broadcasters.
- We scan the published terms of the most popular stations. Stations we find to refuse third-party players are blocked in the app.
- We have not obtained individual written licences from every broadcaster in the directory.
- Broadcasters can ask for changes or removal through the in-app form (Ещё → Поддержка → «Правообладателю»); we act within 72 hours.
- The app has no recording and no live TV.

WEBCAMS
Webcam players are embedded from Windy's Webcams service through its API; other cameras link to their official websites.
