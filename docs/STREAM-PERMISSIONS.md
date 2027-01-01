# Что станции пишут о своих потоках

Отчёт робота `scripts/permission-scan.mjs` от 2027-01-01.
Проверено станций: 3000, их сайтов: 1632.

| Итог | Сайтов |
|---|---|
| ✅ Прямо разрешают сторонние приложения/плееры | 6 |
| ❌ Прямо запрещают (кандидаты в data/stream-policy.json) | 17 |
| 🟡 Сами дают адрес потока «для вашего плеера» | 125 |
| ❓ Ничего не написано | 1140 |
| — Сайт не открылся / закрыт для роботов | 344 |

> Робот ищет фразы автоматически и может ошибаться — перед решением открывайте страницу по ссылке.
> Запреты в приложении не применяются сами: проверяем и переносим в `data/stream-policy.json`.

## ❌ Запрещают
| Сайт | Станции | Цитата (страница) |
|---|---|---|
| somafm.com | SomaFM Groove Salad (128k MP3), SomaFM Christmas Lounge 256k, SomaFM Indie Pop Rocks! (128k AAC), SomaFM Secret Agent (128k MP3), SomaFM Space Station Soma (128k AAC) и ещё 15 | «We can't grant permission for third-party SomaFM clients or applications, even noncommercial ones.» ([страница](https://somafm.com/contact/tos.html)) |
| newsradio.live | News Radio (India), News Radio Hindi (न्यूज़ रेडियो हिंदी), News Radio Malayalam (ന്യൂസ് റേഡിയോ മലയാളം) | «Anything beyond that, including re-broadcasting, re-streaming, republishing, selling, or including our audio or text in another product, needs our written permission.» ([страница](https://newsradio.live/terms-and-conditions/)) |
| friskyradio.com | Frisky, Frisky Chill, Frisky Deep | «Third Party Materials, whether or not provided by us, does not imply our endorsement, approval, or verification of such Third Party Materials or the policies, products or services of any third party.» ([страница](https://frisky.fm/about/terms)) |
| bigrradio.com | Big R Radio - 80s Metal FM | «Please don't record, rebroadcast, re-stream, play our streams in a business as background music for customers, or put our streams in another app, site or player without our written permission.» ([страница](https://www.bigrradio.com/terms/)) |
| g-tunes.app | Christmas Soul & Jazz \| G-Tunes | «rebroadcast or embed the stream without our permission» ([страница](https://g-tunes.app/radio)) |
| aljazeera.com | Al Jazeera - English, Al Jazeera English (Audio) | «You may not authorise, encourage, permit or assist in any way any third party to copy, reproduce, download, post, store, distribute, transmit, broadcast, commercially exploit or modify in any way, or otherwise infringe any intellectual property rights (or any equivalent or similar rights) in any mat» ([страница](https://www.aljazeera.com/terms-and-conditions/)) |
| 2000fm.net | 2000 FM - RnB & Hip-Hop | «Please don't record, rebroadcast, re-stream, play our streams in a business as background music for customers, or put our streams in another app, site or player without our written permission.» ([страница](http://www.2000fm.net/terms.html)) |
| tuneyou.com | An Opera Celebration | «Redistribute, rebroadcast, or commercially exploit the content without authorization» ([страница](https://tuneyou.com/terms)) |
| thepartydenver.com | THE PARTY — Denver Internet Radio | «Record, reproduce, redistribute, or rebroadcast protected content without authorization or another lawful basis.» ([страница](https://thepartydenver.com/page/3207564/terms-of-use/)) |
| cgtn.com | CGTN - English | «You will not share your account information or your user name and password with any third party or permit any third party to logon to the Sites using your account information.» ([страница](https://www.cgtn.com/terms-of-use)) |
| tamilradios.com | AIR Madurai FM | «Record, reproduce, redistribute, or rebroadcast any audio content without permission from the rights holder» ([страница](https://www.tamilradios.com/terms)) |
| frisky.fm | Frisky Classics | «Third Party Materials, whether or not provided by us, does not imply our endorsement, approval, or verification of such Third Party Materials or the policies, products or services of any third party.» ([страница](https://frisky.fm/about/terms)) |
| sbs.com.au | SBS PopAsia | «engage in any activity which could mislead or deceive a person into believing that the Material is from a source other than the Services, including embedding, deep-linking or framing the Material without SBS’s consent.» ([страница](https://www.sbs.com.au/aboutus/terms-and-conditions/)) |
| boomradiouk.com | Boom Radio UK | «agreeing that it will not apply for (either itself or in conjunction with any third party) nor authorise any third party to apply for (or otherwise secure) any protection in respect of the Boom Radio Material, all such rights are reserved to Boom Radio; 7.2.4.» ([страница](https://www.boomradiouk.com/advertiser-terms/)) |
| nowmusic.com | Now 80s | «The inclusion of any hyperlinks to Third Party Websites on this Website does not mean that We approve or endorse those Third Party Websites.» ([страница](https://nowmusic.com/policies/terms-of-service)) |
| radiomast.io | Kurdistan24 | «The Embedded Player Widget is not currently compatible with external Shoutcast or Icecast streams due to limitations» ([страница](https://www.radiomast.io/solutions/radio-player-widget)) |
| dushevnoeradio.by | Душевное радио | «Допущено размещение любых ссылок на сторонние ресурсы без предварительного согласования с ООО «МУЗЫКАЛЬНАЯ ЧАСТОТА» или модераторов, включая скрытые и сокращённые ссылки, QR-коды, @упоминания и приглашения в сторонние чаты и каналы; ссылки на запрещённые ресурсы запрещены в любом случае;» ([страница](https://dushevnoeradio.by/)) |

## ✅ Разрешают
| Сайт | Станции | Цитата (страница) |
|---|---|---|
| wbgo.org | WBGO Jazz 88.3 FM | «You can pause the live stream to have a conversation and pick up right where you left off!» ([страница](https://www.wbgo.org/top-stories/2026-07-04/the-ultimate-jazz-companion-discover-the-features-of-the-new-wbgo-app)) |
| stupidpotato.com | Christmas Lounge \| Stupid Potato, New Year's Eve Radio - Free Old-Time Radio New Year's Shows (Stupid Potato) | «our public players and badges where we offer them, is welcome.» ([страница](https://stupidpotato.com/terms/)) |
| jointil.com | #joint radio Blues Rock, #joint radio Beat Trance | «You can ask Amazon Alexa or Apple Siri to play the station name, and it will start the stream.» ([страница](https://www.jointil.com/radio/frequently-asked-questions-faq-joint-radio/)) |
| radioking.com | Hawa Dijlah Radio, Radio MPSepang, てんしのはしご発信局 | «With our mobile app offers, you can add as many radio streams as you want.» ([страница](https://www.radioking.com/create-radio-mobile-app)) |
| radiokantipur.com | Radio Kantipur FM 96.1 MHz | «5.4 Third Party Advertisements : We may use third party companies to serve advertisements on the Services.» ([страница](https://radiokantipur.com/pages/privacy-policy)) |
| sexsoundradio.com | Sex Sound Radio | «You may not record, redistribute or reuse any part of the stream without permission.» ([страница](https://sexsoundradio.com/terms)) |

## 🟡 Дают адрес потока для плееров
| Сайт | Станции | Цитата (страница) |
|---|---|---|
| 101smoothjazz.com | 101 SMOOTH JAZZ, 101 SMOOTH JAZZ MELLOW MIX | «101 Smooth Jazz Internet Radio» ([страница](http://101smoothjazz.com/)) |
| swr3.de | SWR3, SWR3, SWR3 \| 48k aac | «Jetzt gehe in Apple Music (ehemals iTunes ) auf „Ablage“ › „Mediathek“ › „Playlist importieren“ und wähle aus dem entsprechenden Ordner die eben heruntergeladene Datei SWR-Radio_v6» ([страница](https://www.swr3.de/empfang/index.html)) |
| heart.co.uk | Heart 80s, Heart 90s, Heart Dance, Heart, Heart London 106.2 [AAC] и ещё 3 | «Download 'Show Me Love' on iTunes» ([страница](https://www.heart.co.uk/terms-conditions/)) |
| radiodimensionemix.torontocast.stream |  # RdMix Classic Rock 70s 80s 90s, # 70s 80s 90s RdMix Network, # RdMix DJSET 70s 80s 90s, # RdMix Italo Disco 80s, #1 RdMix Love Songs | «Categories: Info Tags: android &#183; app &#183; apple &#183; internetradio &#183; ipad &#183; iphone &#183; onlineradio &#183; radioapp &#183; smartphone &#183; tablet» ([страница](https://radiodimensionemix.torontocast.stream/tag/app/)) |
| dancewave.online | Dance Wave!, Dance Wave Retro!, Dance Wave! | «If your player supports the OGG/Vorbis format, it is recommended to listen to this» ([страница](https://dancewave.online/)) |
| capitalfm.com |  CAPITAL - The UK's No.1 Hit Music Station, Capital FM London, Capital XTRA | «Download 'Great Expectation' on iTunes» ([страница](https://www.capitalfm.com/how-to-listen/all-the-ways-you-can-listen-to-capital-chill/)) |
| radiofrance.fr | France Inter, France Culture, FIP, France Inter, France Info и ещё 6 | «Du contrepoint sacré de Cererols à la poésie intime de Dowland, Clément Rochefort réunit onze jalons emblématiques du répertoire baroque» ([страница](https://www.radiofrance.fr/ecouter-musique/classique)) |
| discomagic.ru | Disco Magic - Новогоднее, Disco Magic | «Плеер продолжит играть, даже если ты перейдёшь в другой раздел сайта» ([страница](https://discomagic.ru/radio)) |
| hellorayo.co.uk | KISS (UK), KISS - The Best Vibes & Energy, Jazz FM, PLANET ROCK: Where Rock Lives, Magic Radio UK и ещё 17 | «com/image/upload/q_auto/v1798527719/episodes/jhnkgnp6tf3uy4e4vlcs» ([страница](https://www.hellorayo.co.uk/kiss)) |
| classicfm.com | Classic FM HD, Classic FM Calm, Classic FM, Classic FM Movies, Classic FM Essential Classical и ещё 3 | «Download ''Nessun Dorma'' on iTunes» ([страница](https://www.classicfm.com/faq/)) |
| smoothradio.com | Smooth Chill, Smooth Radio (London, UK) 48k aac+, Smooth Christmas, Smooth Relax | «Download 'Sweet Little Mystery' on iTunes» ([страница](https://www.smoothradio.com/chill/)) |
| radiobollyfm.in | Radio BollyFm | «Bollywood Radio: India’s Live 24×7 Bollywood Internet Radio, This is a tribute to all Hindi music singers, lyrics writers, music composers who contributed and laid foundation of Bollywood music and made it popular» ([страница](https://www.radiobollyfm.in/)) |
| oldie-antenne.de | OLDIE ANTENNE | «80er 90er OLDIE ANTENNE Internetradio \| 80er 90er OLDIE ANTENNE» ([страница](https://www.oldie-antenne.de/programm/so-hoert-ihr-uns/internet-radio)) |
| mygoldmusic.co.uk | Gold | «Download 'Hanging On The Telephone' on iTunes» ([страница](https://www.goldradio.com/terms-conditions/)) |
| christmashits.net | Christmas Hits Radio NL | «📻 Your own media player» ([страница](https://christmashits.net/listen/)) |
| fm4.orf.at | FM4 \| ORF \| HQ, FM4 \| ORF | «Du willst Radio FM4 über dein Badezimmerradio, im Auto, mit Internetradio oder einem externen Player empfangen? Hier findest du alle Frequenzen und Streams, die zu Radio FM4 führen» ([страница](https://fm4.orf.at/story/frequenzen-streams100)) |
| antenne.de | Antenne Bayern, Antenne Bayern - Chillout, Antenne Bayern - Classic Rock Live (MP3), Antenne Bayern - Top 40, Antenne Bayern - Weihnachtshits и ещё 1 | «Ihr habt aber auch die Möglichkeit unsere Streams direkt in euer WLAN-Radio einzutragen und darüber bequem zu hören» ([страница](https://www.antenne.de/programm/empfang/webradio)) |
| lbc.co.uk | LBC Radio, LBC London (National stream), LBC London (London stream) AAC | «How To Listen to LBC On Sonos» ([страница](https://www.lbc.co.uk/article/getting-started-DWyqT6_2/)) |
| ambientsleepingpill.com | Ambient Sleeping Pill, Ambient Sleeping Pill | «Ambient Sleeping Pill - Internet Radio for Sleep, Meditation & Relaxation» ([страница](https://ambientsleepingpill.com/stream-links)) |
| dfm.ru | DFM Дискач 90-х, DFM RUSSIAN DANCE, DFM, DFM - Vocal Trance | «SWANKY TUNES / SHOWLAND» ([страница](https://dfm.ru/)) |
| ukhozifm.co.za | Ukhozi FM S.A | «VIA ITUNES» ([страница](https://www.ukhozifm.co.za/ukhozifm/frequently-asked-questions/)) |
| radiobob.de | RADIO BOB! Classic Rock, Radio BOB, RadioBob, RADIO BOB! BOBs Alternative Rock, Radio BOB - Nu Metal (mp3 192) и ещё 3 | «: Dieses schicke Smart-Digitalradio mit riesiger Funktionsvielfalt eignet sich neben dem Empfang von digitalem DAB+ und analogem UKW Radio auch zum Empfang von Internetradio» ([страница](https://www.radiobob.de/radiobob/mybob-app)) |
| skyradio.nl | Sky Radio, Sky Radio Christmas, Sky Radio 101 FM, Sky Radio 80's Hits, Sky Radio Christmas | «Tik op iTunes & App Store» ([страница](https://www.skyradio.nl/online-radio/app)) |
| br.de | BR24, Bayern 1 Oberbayern, Bayern 2, Bayern 1 Franken, Bayern 1 Schwaben и ещё 3 | «Webradio im eigenen Player starten:» ([страница](https://www.br.de/radio/br24/service/sendefrequenzen/index.html)) |
| radyo7.com | Radyo 7, Radyo 7, Radyo 7 Türkü, Radyo 7 Arabesk | «Winamp ile dinle» ([страница](https://www.radyo7.com/)) |
| ffh.de | Hit Radio FFH, Hit Radio FFH - Weihnachtsradio | «Smartspeaker: Alexa+, Google, Sonos» ([страница](https://www.ffh.de/musik/webradio/42-ffh-leider-geil.html)) |
| absolutradio.de | Absolut Relax, Absolut Relax, Absolut Germany | «Amazon Echo, Sonos oder BOSE Sound Systeme, Smart TVs, Apple TV, Google Chromecast oder Amazon Fire TV – mit der Radioplayer App könnt ihr uns über all diese Geräte (und noch vie» ([страница](https://absolutradio.de/empfang)) |
| radioparty.pl | Radio Party - Kanał Główny, Radioparty.pl Dj Mixes Party, Radioparty.pl, Radioparty.pl Energy2000, Radioparty.pl Energy 2000 AAC+ и ещё 2 | «Winamp 128kbps» ([страница](https://radioparty.pl/ramowka/glowny)) |
| kissfm.ro | Kiss Fm Ro | «Ascultă în WinAmp» ([страница](https://www.kissfm.ro/)) |
| z100.iheart.com | Z100 WHTZ FM 100.3 New York | «Sonos» ([страница](https://z100.iheart.com/apps/)) |
| hrhradio.com | Hard Rock Heaven | «Hard Rock Heaven is the best 80s rock and metal internet radio station because we go deep in the genre and play all the commercial bands and songs we love, plus those that were not so big but also kick ass» ([страница](https://www.hrhradio.com/)) |
| ambientmodern.com | Ambient Modern | «an internet radio stream featuring modern organic textures» ([страница](https://ambientmodern.com/stream-links)) |
| ibizaglobalradio.com | Ibiza Global Radio | «Tomorrowland makes its Asia debut in Thailand» ([страница](https://www.ibizaglobalradio.com/)) |
| asiadreamradio.torontocast.stream | Jazz Sakura (asia dream radio), Jazz Sakura, J-Pop Powerplay Kawaii(asia dream radio) | «\| どうぞごゆっくりお楽しみください \| asia DREAM radio plays more current J-Pop Top Forty tracks than any other J-Pop internet radio station \| Stations also available on Apple Music, TuneIn, radio» ([страница](https://asiadreamradio.torontocast.stream/stations/en/index.html)) |
| music.yojosuknam.com | yojosuknam Radio | «다른 앱(VLC, 라디오 앱, 스마트 스피커 등)에서 들으려면 이 주소를 넣으세요» ([страница](https://music.yojosuknam.com/radio)) |
| francemusique.fr | France Musique, France Musique, France Musique Opéra | «Du contrepoint sacré de Cererols à la poésie intime de Dowland, Clément Rochefort réunit onze jalons emblématiques du répertoire baroque» ([страница](https://www.radiofrance.fr/ecouter-musique/classique)) |
| myradio24.com | Pyongyang FM Radio, Радио Ностальжи Россия | «&lt;!--PLAYER - Блок расположения плеера» ([страница](https://myradio24.com/en/set/69366)) |
| magicfm.ro | Magic FM , Magic Party Mix, Magic FM 90s Hits, Magic FM 80s HIts, Magic Gold Hits | «Ascultă în WinAmp» ([страница](https://www.magicfm.ro/)) |
| 1.fm | 1.FM - Deep House Radio, 1.FM - Amsterdam Trance Radio, 1.FM - Deep Techno & Deep House, 1.FM - Ambient Psychill, 1.FM - Blues Radio и ещё 14 | «FM Radio \| Free Internet Radio & Online Radio Stations» ([страница](https://www.1.fm/)) |
| deutschlandfunknova.de | Deutschlandfunk Nova \| DLF \| AAC 192k, Deutschlandfunk Nova \| DLF \| MP3 128k | «spotify itunes soundcloud amazon deezer podcast» ([страница](https://www.deutschlandfunknova.de/info/empfang)) |
| capitaldance.com | Capital Dance, CAPITAL DANCE: The UK's Official Dance Station - Londres, Inglaterra | «Download 'Look Right Through (MK Dub)' on iTunes» ([страница](https://www.capitaldance.com/terms-conditions/)) |
| funkthepla.net | Funk the Planet | «Sonos» ([страница](https://funkthepla.net/links)) |
| radiox.co.uk | Radio X, Radio X Classic Rock, Radio X 90s | «Download 'Married With Children' on iTunes» ([страница](https://www.radiox.co.uk/mental-health/how-to-get-help/)) |
| fip.fr | FIP Jazz, FIP Reggae, FIP Rock, FIP Groove, FIP Musiques du monde | «Du contrepoint sacré de Cererols à la poésie intime de Dowland, Clément Rochefort réunit onze jalons emblématiques du répertoire baroque» ([страница](https://www.radiofrance.fr/ecouter-musique/classique)) |
| smoothjazz.com.pl | SmoothJazz.com.pl | «INTERNET RADIO» ([страница](https://smoothjazz.com.pl/)) |
| radio886.at | radio 88.6, 88.6 Classic Rock, 88.6 Hard Rock, 88.6 Metal | «Windows Media Player» ([страница](https://radio886.at/Backstage/Empfang/Webstreams?page=Webstreams&content=headerpreview)) |
| oldiesinternetradio.com | Oldies Internet Radio | «Oldies Internet Radio» ([страница](https://oldiesinternetradio.com/)) |
| turkuradyo.net | TürküRadyo | «Winamp / VLC (» ([страница](https://turkuradyo.net/)) |
| hr-inforadio.de | HR Info | «Abgesehen vom Livestream auf der Website können Sie hr INFO auch mit einem externen Player, beispielsweise dem VLC-Player, abspielen» ([страница](https://www.hr-inforadio.de/livestream/index.html)) |
| amfmph.com | Christmas Radio Philippines - Powered By www.amfmph.net | «Internet Radio» ([страница](https://www.amfmph.com/k5-news-fm-tanjay-20070.html)) |
| hits1radio.com | Hits 1 Algérie | «Écoutez avec iTunes» ([страница](https://www.hits1radio.com/nous-ecouter/)) |
| dorognoe.ru | дорожное радио (Dorognoe Radio) | «Удобный минималистичный интерфейс, запуск плеера в один клик, стабильный звук и работа в фоновом режиме – приложение создано для комфортного прослушивания в любом ритме жизни» ([страница](https://dorognoe.ru/radiostation/mobile-app)) |
| radiocmp3.eu | RadioCmp3.eu - Electronic Dance Music \| Kanal EDM | «Jak słuchać? Aplikacja, VLC, TV Słuchaj w Winamp (» ([страница](https://radiocmp3.eu/)) |
| alserajradio.com | Alseraj Radio Islam | «للاستماع عبر VLC أو تطبيقات الراديو أو مكبرات الصوت الذكية» ([страница](https://www.alserajradio.com/)) |
| kink.nl | KINK | «Muzieknieuws Sam Fender bij eerste Lowlands Headliners» ([страница](https://kink.nl/)) |
| liquiddnbstation.ucoz.net | Liquid DnB Station | «Слушать в своем плеере» ([страница](https://liquiddnbstation.ucoz.net/)) |
| deepinspace.ru | DEEP IN SPACE | «Плеер сайта» ([страница](https://deepinspace.ru/)) |
| lan.fm | Club Hits 2000s | «Свой плеер M3U MP3 XSPF» ([страница](https://www.lan.fm/)) |
| indiexfm.com | Indie X FM | «We are also available via Alexa and Sonos!» ([страница](https://indiexfm.com/)) |
| themaestroradio.com | The Maestro Radio – Japan, The Maestro Radio – Classical | «Maestro Japan — J-Pop, City Pop, J-Rock internet radio · The Maestro Radio» ([страница](https://themaestroradio.com/station/maestro-japan)) |
| europafm.ro | EuropaFM, Europa FM | «În cazul în care preferi să asculţi Europa FM într-un player extern, poţi folosi VLC, Windows Media Player, Winamp sau orice alt player care suportă standardul ACC+ Ascultă Europa FM online în playerul preferat» ([страница](https://www.europafm.ro/club-vip/faq/cum-asculti-europa-fm/)) |
| sanjaydeshpande.com | Sandesh Radio | «Sandesh Radio is a pioneer internet radio exclusively dedicated to pure forms of Indian Classical music like instrumental and vocal music, basically focusing on unexplored talents across the globe» ([страница](http://www.sanjaydeshpande.com/sandeshradio.htm)) |
| beachfm.co.jp | Shonan Beach FM 78.9 | «サイマルラジオを視聴するためには、Windows Media Playerが必要です。» ([страница](https://www.beachfm.co.jp/about/help/)) |
| lounge.fm | Lounge.FM - 100% Austria | «LoungeFM App im iTunes Store» ([страница](https://www.lounge.fm/empfangen/app/)) |
| hpr.org | HPR1: Traditional Classic Country | «Live Radio Channels (choose your player and bandwidth)» ([страница](https://hpr.org/listen/)) |
| beautifulmusicstation.blogspot.com | BEAUTIFUL Instrumentals | «If you have an Internet radio, radio app or similar device add our code» ([страница](https://beautifulmusicstation.blogspot.com/)) |
| p4.no | P4 Norge (AAC HQ) | «Slik får du P4 på Sonos» ([страница](https://www.lydenavradio.no/p4/)) |
| wfmu.org | WFMU | «Recommended players: VLC Player ( Mac or PC ) \| iTunes (Mac or PC) \| Winamp (PC only)» ([страница](https://wfmu.org/ssaudionet.shtml)) |
| 1003kissfm.iheart.com | 100.3 KISS FM | «Sonos» ([страница](https://hitscarolina.iheart.com/apps/)) |
| moshhead.org |  Mosh Head Black Metal ID | «Internetradio laut» ([страница](https://moshhead.org/)) |
| kdfc.com | Classical California KDFC AAC | «To play in Sonos, Bose or any 3rd party streaming device» ([страница](https://www.classicalcalifornia.org/articles/how-to-listen-to-classical-california)) |
| rtbf.be | Classic21, RTBF La Première, RTBF Classic 21, Classic 21 80's New Wave | «follow\"}],[\"$\",\"meta\",\"4\",{\"name\":\"verify-v1\",\"content\":\"ElLCgmAk3WnVju9JjouVvTCR41cgLBDl92yuPIQ1KTI=\"}],[\"$\",\"meta\",\"5\",{\"name\":\"apple-itunes-app\",\"content\":\"app-id=412453498, app-argument=https://www» ([страница](https://www.rtbf.be/)) |
| beatsfm.com.br | Beats Funk Brasil | «Cole no campo de rádio do jogo, no IMVU, no Euro Truck ou no VLC» ([страница](https://beatsfm.com.br/radio/funk)) |
| radiobollerwagen.de | Radio Bollerwagen | «URLs FÜR EURE EIGENEN PLAYER» ([страница](https://radiobollerwagen.de/)) |
| radiomaya.blogspot.com | Radio Campursari Yogyakarta | «Streaming Radio Campursari Jogjakarta ini tidak autoplay, silahkan klik play media player dan tunggu beberapa saat» ([страница](https://radiomaya.blogspot.com/2018/08/streaming-radio-campursari-jogjakarta.html)) |
| streams.radiobob.de | Radio BOB! Live | «RADIO BOB!, 70er Rock, 70er, 70, Livestream, Internetradio, Digitalradio, Classic Rock, Hard Rock, Heavy Metal, Punk, AC/DC, Aerosmith, Alice Cooper, Creedence Clearwater Revival, CCR, David Bowie, Deep Purple, Eagles,» ([страница](http://streams.radiobob.de/)) |
| antennebrandenburg.de | Antenne Brandenburg | «Stars bei Antenne Brandenburg - bei iTunes» ([страница](https://www.antennebrandenburg.de/programm/hoeren/podcasts/antenne_star_interviews/Antenne_Star_Interviews.html)) |
| franceinter.fr | France Inter | «Du contrepoint sacré de Cererols à la poésie intime de Dowland, Clément Rochefort réunit onze jalons emblématiques du répertoire baroque» ([страница](https://www.radiofrance.fr/ecouter-musique/classique)) |
| nobexradio.com | Chak de India | «Video: How to Broadcast Your Internet Radio Station From Your Computer (Nobex Streamer, Mac & Windows) Watch on YouTube Read the transcript Want your radio station on air from your own computer, or strai» ([страница](https://www.nobexradio.com/docs/streaming-agent)) |
| jawharafm.net | Jawhara FM | «Ecoute la radio sur Windows Media Player Ecoute la radio sur Itunes» ([страница](https://www.jawharafm.net/ar/webradio/webradio2/216)) |
| bossajazzbrasil.com | Bossa Jazz Brasil | «I live between Switzerland and Panama and in both places, I always have it on SONOS, throughout the house» ([страница](https://bossajazzbrasil.com/)) |
| radi.fm | Radi.fm 中文古典音乐, Radi.fm Classical Global, Radi.fm Clásica Global | «用VLC Media Player» ([страница](https://radi.fm/ZhongwenGudianYinyue/)) |
| berliner-rundfunk.de | Berliner Rundfunk 91.4 | «Unseren Livestream empangen Sie zum Beispiel mit dem kostenlosen Programm VideoLan VLC media player» ([страница](https://www.berliner-rundfunk.de/programm/empfang)) |
| radioyanosik.pl | Radio Yanosik | «Nieustannie podróżuje po całym świecie, by w wypełnionych klubach, na największych scenach festiwalowych, takich jak Tomorrowland, Parookaville, Ultra Music Festival czy podczas swojej corocznej letniej rezydencji w Pacha na Ibizie, porywać publiczność swoimi elektryzującymi występami» ([страница](https://radioyanosik.pl/)) |
| 1035kissfm.iheart.com | 103.5 KISS FM - WKSC-FM Chicago | «Sonos» ([страница](https://1035kissfm.iheart.com/apps/)) |
| ostseewelle.de | Ostseewelle , Ostseewelle Live Radio | «WLAN-Radio» ([страница](https://www.ostseewelle.de/empfang/)) |
| cinemix.radio | CINEMIX | «iTunes/Apple» ([страница](https://www.cinemix.us/content/view/94/132/lang,en/)) |
| country108.com | Country 108 | «Streaming URLs für Internetradio-Empfänger (Internetradios, FRITZ!Fon …) oder Player-Software (VLC, Winamp …):» ([страница](https://www.country108.com/)) |
| 80s-mixed.com | '80s Mixed | «Winamp / iTunes» ([страница](https://80s-mixed.com/legal/)) |
| kkjz.org | KJazz 88.1 HD2 The Bebop Channel | «Internet Radio Compatible Stream» ([страница](https://kkjz.org/home/engagement/index.aspx?id=17&title=Listen)) |
| radio-romantic.ro | Romantic Radio | «Winamp» ([страница](https://radio-romantic.ro/)) |
| muziektop50.nl | Muziekknallers  | «wij zijn een internetradio ons motto is u vraagt wij draaien» ([страница](https://www.muziektop50.nl/?i=1503)) |
| esradio.libertaddigital.com | esRadio Madrid | «iTunes» ([страница](https://esradio.libertaddigital.com/)) |
| meinkinderradio.at | Radino - Mein Kinderradio Wien 103,2 | «Kennt Dein Internetradio unsere Adresse schon?» ([страница](https://www.meinkinderradio.at/empfang/)) |
| stream.live.vc.bbcmedia.co.uk | BBC Arabic  | «n because something's not worked, and it's still not working, and they haven't taken me up on my suggestion, I would probably get a little bit annoyed with the other players» ([страница](https://www.bbc.co.uk/mediacentre/mediapacks/the-traitors-series-5-contestants)) |
| wunc.org | WUNC 91.5 NPR Newscast | «Download it from the iTunes App store , and see links for the latest WUNC News stories, podcasts, and more» ([страница](https://www.wunc.org/ways-to-listen-to-wunc-online)) |
| radiopilatus.ch | Radio Pilatus | «Um Radio Pilatus übers Internet zu hören, nutzt du die Livestream-URLs für dein Internetradio» ([страница](https://www.radiopilatus.ch/ueber-uns/radio-pilatus-dab-und-digital-weltweit-empfangen-140227836)) |
| haul.fm | HaulFM | «VLC & radio apps» ([страница](https://haul.fm/)) |
| myjoyonline.com | Joy Fm | «iTunes» ([страница](https://www.myjoyonline.com/)) |
| 24-7nicheradio.com | 24-7 Reggae | «Internet Radio» ([страница](https://24-7nicheradio.com/audiogallery/24-7-reggae/)) |
| edmdnb.com | DnB&EDM | «AIMP» ([страница](https://edmdnb.com/help-faq)) |
| fastcast4u.com | Aivox | «Listen in your favourite player» ([страница](https://fastcast4u.com/player/aivox/)) |
| 1mix.co.uk | 1Mix Radio - Trance (UK) 320kb mp3 | «8) Visit Internet Radio» ([страница](https://www.1mix.co.uk/blog/so-many-ways-to-listen)) |
| capitalxtra.com | Capital XTRA UK | «Download 'In The Morning' on iTunes» ([страница](https://www.capitalxtra.com/)) |
| radioclassique.fr | Radio Classique (France) | «sur Itunes» ([страница](https://www.radioclassique.fr/comment-ecouter-radio-classique-frequence-appli/)) |
| europaplus.ru | Europa Plus | «Слушай любимое радио где угодно и когда угодно с новым официальным приложением Европы Плюс! Никаких регистраций, подписок и рекламы — просто скачивай и включай плеер в один клик» ([страница](https://europaplus.ru/app)) |
| chillofi-radio.dez.ovh | Chillofi Radio: relax & study beats | «fr myTuner VLC» ([страница](https://www.kalizoradio.com/radio/lofi/)) |
| dnbradio.com | DNBRadio - 24-7 Live Dj Mixes - All Flavors of DnB via @dnbradio | «download a playlist, then pick your player for step-by-step help» ([страница](https://dnbradio.com/how-to-listen)) |
| rockfm.ro | RockFM | «Ascultă în WinAmp» ([страница](https://www.rockfm.ro/)) |
| jazzradionetwork.com | Classical Jazz Radio | «Current Stream URLs you can enter in your Internet Radio app or your favorite player such as:» ([страница](https://jazzradionetwork.com/how-to-listen/)) |
| radiotvornica.hr | Radio Tvornica Zagreb | «Winamp,» ([страница](https://www.radiotvornica.hr/)) |
| 80sforever.radio | 80s Forever - We Keep The 80s Alive, 80s Forever Radio - We Keep The 80s Alive (2. Stream) | «Winamp / iTune s: http://azuracast» ([страница](https://www.80sforever.radio/how-to-listen/)) |
| absolutechillout.com | Absolute Chillout | «Absolute Chillout Internet Radio» ([страница](http://www.absolutechillout.com/)) |
| rnz.co.nz | RNZ National MP3 | «iTunes, VLC)» ([страница](https://www.rnz.co.nz/listen/amfm)) |
| newstalkzb.co.nz | Newstalk ZB | «If you're using another voice assistant such as a Bixby device, Bose Sonos or any other device, you'll be able to find Newstalk ZB by asking:» ([страница](https://www.newstalkzb.co.nz/on-demand/listen-via-alexa-smart-speakers/)) |
| jago.fm | Jago FM 94.4 | «Winamp(» ([страница](http://www.jago.fm/)) |
| bobskaradio.com | Bob's Ska Radio | «Or click to open in your player» ([страница](https://www.bobskaradio.com/radioxmas/htmlplayer.html)) |
| antenne1.de | Hitradio antenne 1 | «Deiner FritzBox oder dem VLC-Player» ([страница](https://www.antenne1.de/Webchannels-Streaming)) |
| rsh.de | RSH Radio Schleswig-Holstein AAC 64 kBit | «iTunes App Store» ([страница](https://www.rsh.de/mein-rsh/rsh-app)) |
| radio.macinmind.com | Antioch OTR | «iTunes/Music use File or Advanced menu--Open Stream» ([страница](https://radio.macinmind.com/)) |
| inselradio.com | Das Inselradio Mallorca | «Damit unterstützen wir auch nahezu alle Empfangsgeräte wie Sonos, Bose, Google, Alexa und Co» ([страница](https://www.inselradio.com/infos/ueber-uns/empfang)) |
| republicbroadcasting.org | RBN - Republic Broadcastin Network | «or with &#8220;INTERNET RADIOS&#8221;!» ([страница](http://republicbroadcasting.org/listen-live/)) |
| good-air.com | ヤツシロラジヲ - Yatsushiro Radio | «世界のインターネットラジオ： InternetRadio» ([страница](https://good-air.com/radiochannel/good-air-yatsushiro/)) |
| avtoradio.lv | Авторадио Латвия | «jpg&url_achat=https://itunes» ([страница](https://avtoradio.lv/)) |
| 1027kissfm.iheart.com | 102.7 KISS FM WEGR Memphis  | «Sonos» ([страница](https://1027kissfm.iheart.com/apps/)) |
