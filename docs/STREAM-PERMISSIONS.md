# Что станции пишут о своих потоках

Отчёт робота `scripts/permission-scan.mjs` от 2026-12-01.
Проверено станций: 3000, их сайтов: 1661.

| Итог | Сайтов |
|---|---|
| ✅ Прямо разрешают сторонние приложения/плееры | 6 |
| ❌ Прямо запрещают (кандидаты в data/stream-policy.json) | 13 |
| 🟡 Сами дают адрес потока «для вашего плеера» | 120 |
| ❓ Ничего не написано | 1147 |
| — Сайт не открылся / закрыт для роботов | 375 |

> Робот ищет фразы автоматически и может ошибаться — перед решением открывайте страницу по ссылке.
> Запреты в приложении не применяются сами: проверяем и переносим в `data/stream-policy.json`.

## ❌ Запрещают
| Сайт | Станции | Цитата (страница) |
|---|---|---|
| somafm.com | SomaFM Groove Salad (128k MP3), SomaFM Secret Agent (128k MP3), SomaFM Space Station Soma (128k AAC), SomaFM Indie Pop Rocks! (128k AAC), SomaFM Underground 80s (128k MP3) и ещё 21 | «We can't grant permission for third-party SomaFM clients or applications, even noncommercial ones.» ([страница](https://somafm.com/contact/tos.html)) |
| bigrradio.com | Big R Radio - 80s Metal FM | «Please don't record, rebroadcast, re-stream, play our streams in a business as background music for customers, or put our streams in another app, site or player without our written permission.» ([страница](https://www.bigrradio.com/terms/)) |
| cgtn.com | CGTN - English | «You will not share your account information or your user name and password with any third party or permit any third party to logon to the Sites using your account information.» ([страница](https://www.cgtn.com/terms-of-use)) |
| newsradio.live | News Radio (India) | «Anything beyond that, including re-broadcasting, re-streaming, republishing, selling, or including our audio or text in another product, needs our written permission.» ([страница](https://newsradio.live/terms-and-conditions/)) |
| aljazeera.com | Al Jazeera - English, Al Jazeera English (Live) | «You may not authorise, encourage, permit or assist in any way any third party to copy, reproduce, download, post, store, distribute, transmit, broadcast, commercially exploit or modify in any way, or otherwise infringe any intellectual property rights (or any equivalent or similar rights) in any mat» ([страница](https://www.aljazeera.com/terms-and-conditions/)) |
| 2000fm.net | 2000 FM - RnB & Hip-Hop | «Please don't record, rebroadcast, re-stream, play our streams in a business as background music for customers, or put our streams in another app, site or player without our written permission.» ([страница](http://www.2000fm.net/terms.html)) |
| streamingsoundtracks.com | StreamingSoundtracks.com | «You may not rebroadcast, rip, syndicate, or redistribute our audio streams without explicit written permission.» ([страница](https://streamingsoundtracks.com/tos.php)) |
| dushevnoeradio.by | Душевное радио | «Допущено размещение любых ссылок на сторонние ресурсы без предварительного согласования с ООО «МУЗЫКАЛЬНАЯ ЧАСТОТА» или модераторов, включая скрытые и сокращённые ссылки, QR-коды, @упоминания и приглашения в сторонние чаты и каналы; ссылки на запрещённые ресурсы запрещены в любом случае;» ([страница](https://dushevnoeradio.by/)) |
| littlive.com | LITT Live - Lofi - Chill & Instrumental Jazz Beats | «In particular, any unauthorized use of copyrighted material within Your Content (including by way of reproduction, distribution, modification, adaptation, public display, public performance, preparation of derivative works, making available or otherwise communicating to the public via the App) witho» ([страница](https://littlive.com/tos)) |
| sbs.com.au | SBS PopAsia | «engage in any activity which could mislead or deceive a person into believing that the Material is from a source other than the Services, including embedding, deep-linking or framing the Material without SBS’s consent.» ([страница](https://www.sbs.com.au/aboutus/terms-and-conditions/)) |
| loficafe.net | LoFi Cafe Chilling | «Can I embed Lofi Cafe on my website or Notion page?» ([страница](https://loficafe.net/)) |
| tuneyou.com | Star KSA 99.9 FM | «Redistribute, rebroadcast, or commercially exploit the content without authorization» ([страница](https://tuneyou.com/terms)) |
| tamilradios.com | AIR Madurai FM | «Record, reproduce, redistribute, or rebroadcast any audio content without permission from the rights holder» ([страница](https://www.tamilradios.com/terms)) |

## ✅ Разрешают
| Сайт | Станции | Цитата (страница) |
|---|---|---|
| stupidpotato.com | Christmas Lounge \| Stupid Potato, Vintage Christmas \| Stupid Potato | «our public players and badges where we offer them, is welcome.» ([страница](https://stupidpotato.com/terms/)) |
| wbgo.org | WBGO Jazz 88.3 FM | «You can pause the live stream to have a conversation and pick up right where you left off!» ([страница](https://www.wbgo.org/top-stories/2026-07-04/the-ultimate-jazz-companion-discover-the-features-of-the-new-wbgo-app)) |
| jointil.com | #joint radio Blues Rock, #joint radio Beat Trance | «You can ask Amazon Alexa or Apple Siri to play the station name, and it will start the stream.» ([страница](https://www.jointil.com/radio/frequently-asked-questions-faq-joint-radio/)) |
| sexsoundradio.com | Sex Sound Radio | «You may not record, redistribute or reuse any part of the stream without permission.» ([страница](https://sexsoundradio.com/terms)) |
| j1fm.tokyo | J1 HITS | «If you prefer to use your own MP3 player, you are welcome to do so.» ([страница](https://www.j1fm.tokyo/listen/)) |
| radiokantipur.com | Radio Kantipur FM 96.1 MHz | «5.4 Third Party Advertisements : We may use third party companies to serve advertisements on the Services.» ([страница](https://radiokantipur.com/pages/privacy-policy)) |

## 🟡 Дают адрес потока для плееров
| Сайт | Станции | Цитата (страница) |
|---|---|---|
| christmashits.net | Christmas Hits Radio NL | «📻 Your own media player» ([страница](https://christmashits.net/listen/)) |
| 101smoothjazz.com | 101 SMOOTH JAZZ, 101 SMOOTH JAZZ MELLOW MIX | «101 Smooth Jazz Internet Radio» ([страница](http://101smoothjazz.com/)) |
| radiofrance.fr | France Inter, France Culture, FIP, France Inter, France Info и ещё 8 | «Du contrepoint sacré de Cererols à la poésie intime de Dowland, Clément Rochefort réunit onze jalons emblématiques du répertoire baroque» ([страница](https://www.radiofrance.fr/ecouter-musique/classique)) |
| swr3.de | SWR3, SWR3 \| 48k aac | «Ihr wollt SWR3 direkt über einen externen Player oder ein Internetradio abrufen? Hier findet ihr alle Infos» ([страница](https://www.swr3.de/musik/webradio/index.html)) |
| heart.co.uk | Heart 80s, Heart 90s, Heart Dance, Heart Xmas, Heart и ещё 5 | «Download 'Chandelier' on iTunes» ([страница](https://www.heart.co.uk/help/)) |
| dancewave.online | Dance Wave! \| MP3, Dance Wave Retro! \| MP3, Dance Wave! \| OGG | «If your player supports the OGG/Vorbis format, it is recommended to listen to this» ([страница](https://dancewave.online/)) |
| capitalfm.com |  CAPITAL - The UK's No.1 Hit Music Station, Capital FM London, Capital XTRA | «Download 'A Bar Song (Tipsy)' on iTunes» ([страница](https://www.capitalfm.com/)) |
| radiodimensionemix.torontocast.stream |  # RdMix Classic Rock 70s 80s 90s, # 70s 80s 90s RdMix Network, # RdMix DJSET 70s 80s 90s, # RdMix Italo Disco 80s, #1 RdMix Love Songs | «Categories: Info Tags: android &#183; app &#183; apple &#183; internetradio &#183; ipad &#183; iphone &#183; onlineradio &#183; radioapp &#183; smartphone &#183; tablet» ([страница](https://radiodimensionemix.torontocast.stream/tag/app/)) |
| lbc.co.uk | LBC Radio, LBC London (National stream), LBC London (London stream) AAC | «How To Listen to LBC On Sonos» ([страница](https://www.lbc.co.uk/article/getting-started-DWyqT6_2/)) |
| ambientsleepingpill.com | Ambient Sleeping Pill, Ambient Sleeping Pill, Ambient Sleeping Pill \| 128 kbps mp3 | «Ambient Sleeping Pill - Internet Radio for Sleep, Meditation & Relaxation» ([страница](https://ambientsleepingpill.com/stream-links)) |
| rusradio.ru | Русское Радио, Русское Радио: Русский Рок, Русское радио, Высоцкий | «m3u8?e=1796169600\u0026s=LllU6-i2BsRwLanx_huNNQ\",\"image_url\":\"/b/d/XWbK87shCEIQathNKDm-EpBoMuEPD1pWOs2ucZHVGon_KQzod35rkA1fBDEG-QBQhzdb9fe7AOec=QDUCmklmFEo6nvoeNPmkUw» ([страница](https://rusradio.ru/)) |
| radyo7.com | Radyo 7, Radyo 7 | «(Winamp)» ([страница](https://www.radyo7.com/)) |
| fm4.orf.at | FM4 \| ORF \| HQ, FM4 \| ORF | «Du willst Radio FM4 über dein Badezimmerradio, im Auto, mit Internetradio oder einem externen Player empfangen? Hier findest du alle Frequenzen und Streams, die zu Radio FM4 führen» ([страница](https://fm4.orf.at/story/frequenzen-streams100)) |
| 90s90s.de | 90s90s Hits, 90s90s HipHop & Rap, 90s90s Techno HQ, 90s90s Grunge | «Sonos» ([страница](https://www.90s90s.de/)) |
| dfm.ru | DFM Дискач 90-х, DFM RUSSIAN DANCE, DFM, DFM - Vocal Trance | «SWANKY TUNES / SHOWLAND» ([страница](https://dfm.ru/)) |
| br.de | BR24, Bayern 2, Bayern 1 Oberbayern, Bayern 1 Franken, Bayern 1 Schwaben и ещё 2 | «Webradio im eigenen Player starten:» ([страница](https://www.br.de/radio/br24/service/sendefrequenzen/index.html)) |
| oldie-antenne.de | OLDIE ANTENNE | «80er 90er OLDIE ANTENNE Internetradio \| 80er 90er OLDIE ANTENNE» ([страница](https://www.oldie-antenne.de/programm/so-hoert-ihr-uns/internet-radio)) |
| mygoldmusic.co.uk | Gold | «If you live outside of these areas talk to your retailer about a wi-fi or internet radio device instead of a DAB radio» ([страница](https://www.goldradio.com/faq/)) |
| smoothradio.com | Smooth Chill, Smooth Christmas, Smooth Radio (London, UK) 48k aac+, Smooth Relax, Smooth 80s | «Download 'So Emotional' on iTunes» ([страница](https://www.smoothradio.com/chill/)) |
| asiadreamradio.torontocast.stream | Jazz Sakura (asia dream radio), Jazz Sakura | «\| どうぞごゆっくりお楽しみください \| asia DREAM radio plays more current J-Pop Top Forty tracks than any other J-Pop internet radio station \| Stations also available on Apple Music, TuneIn, radio» ([страница](https://asiadreamradio.torontocast.stream/stations/en/index.html)) |
| classicfm.com | Classic FM HD, Classic FM, Classic FM Calm, Classic FM Movies, Classic FM UK и ещё 2 | «Download 'Cello Concerto in E minor Opus 85 (1/2)' on iTunes» ([страница](https://www.classicfm.com/terms-conditions/)) |
| hits1radio.com | Hits 1 Algérie | «Écoutez avec iTunes» ([страница](https://www.hits1radio.com/nous-ecouter/)) |
| antenne.de | Antenne Bayern, Antenne Bayern - Chillout, Antenne Bayern - Classic Rock Live (MP3), Antenne Bayern - Weihnachtshits, Antenne Bayern - Top 40 и ещё 3 | «Ihr habt aber auch die Möglichkeit unsere Streams direkt in euer WLAN-Radio einzutragen und darüber bequem zu hören» ([страница](https://www.antenne.de/programm/empfang/webradio)) |
| hrhradio.com | Hard Rock Heaven | «Hard Rock Heaven is the best 80s rock and metal internet radio station because we go deep in the genre and play all the commercial bands and songs we love, plus those that were not so big but also kick ass» ([страница](https://www.hrhradio.com/)) |
| kissfm.ro | Kiss Fm Ro | «Ascultă în WinAmp» ([страница](https://www.kissfm.ro/)) |
| radiobollyfm.in | Radio BollyFm | «Bollywood Radio: India’s Live 24×7 Bollywood Internet Radio, This is a tribute to all Hindi music singers, lyrics writers, music composers who contributed and laid foundation of Bollywood music and made it popular» ([страница](https://www.radiobollyfm.in/)) |
| absolutradio.de | Absolut Relax, Absolut Relax, Absolut relax, Absolut Germany, Absolut Christmas Time | «Amazon Echo, Sonos oder BOSE Sound Systeme, Smart TVs, Apple TV, Google Chromecast oder Amazon Fire TV – mit der Radioplayer App könnt ihr uns über all diese Geräte (und noch vie» ([страница](https://absolutradio.de/empfang)) |
| francemusique.fr | France Musique, France Musique, France Musique \| Classique Easy | «Du contrepoint sacré de Cererols à la poésie intime de Dowland, Clément Rochefort réunit onze jalons emblématiques du répertoire baroque» ([страница](https://www.radiofrance.fr/ecouter-musique/classique)) |
| hellorayo.co.uk |  KISS - The Best Vibes & Energy, PLANET ROCK: Where Rock Lives, Greatest Hits Radio, Magic Radio UK, Absolute Radio и ещё 6 | «com/559859956","is_featured":false,"showId":18586,"title":"KISS Dance at Tomorrowland","description":"Mixes and highlights direct from one of the most iconic dance music festivals in the world» ([страница](https://www.hellorayo.co.uk/kiss)) |
| dorognoe.ru | дорожное радио (Dorognoe Radio) | «Удобный минималистичный интерфейс, запуск плеера в один клик, стабильный звук и работа в фоновом режиме – приложение создано для комфортного прослушивания в любом ритме жизни» ([страница](https://dorognoe.ru/radiostation/mobile-app)) |
| ffh.de | Hit Radio FFH, Hit Radio FFH - Weihnachtsradio, Hit Radio FFH - 80er | «Smartspeaker: Alexa+, Google, Sonos» ([страница](https://www.ffh.de/musik/webradio/42-ffh-leider-geil.html)) |
| ambientmodern.com | Ambient Modern | «an internet radio stream featuring modern organic textures» ([страница](https://ambientmodern.com/stream-links)) |
| funkthepla.net | Funk the Planet | «Sonos» ([страница](https://funkthepla.net/links)) |
| 1.fm | 1.FM - Deep House Radio, 1.FM - Deep Techno & Deep House, 1.FM - Amsterdam Trance Radio, 1.FM - Blues Radio, 1.FM - Ambient Psychill и ещё 14 | «FM Radio \| Free Internet Radio & Online Radio Stations» ([страница](https://www.1.fm/)) |
| deutschlandfunknova.de | Deutschlandfunk Nova \| DLF \| AAC 192k, Deutschlandfunk Nova \| DLF \| MP3 128k | «spotify itunes soundcloud amazon deezer podcast» ([страница](https://www.deutschlandfunknova.de/info/empfang)) |
| radiox.co.uk | Radio X, Radio X Classic Rock, Radio X 90s, Radio X Manchester | «Download 'You Can't Always Get What You Want' on iTunes» ([страница](https://www.radiox.co.uk/terms-conditions/)) |
| fip.fr | FIP Jazz, FIP Groove, FIP Reggae, FIP Musiques du monde, FIP Rock | «Du contrepoint sacré de Cererols à la poésie intime de Dowland, Clément Rochefort réunit onze jalons emblématiques du répertoire baroque» ([страница](https://www.radiofrance.fr/ecouter-musique/classique)) |
| amfmph.com | Christmas Radio Philippines - Powered By www.amfmph.net | «Internet Radio» ([страница](https://www.amfmph.com/k5-news-fm-tanjay-20070.html)) |
| myradio24.com | Pyongyang FM Radio, Радио Ностальжи Россия | «&lt;!--PLAYER - Блок расположения плеера» ([страница](https://myradio24.com/en/set/69366)) |
| hr-inforadio.de | HR Info | «Abgesehen vom Livestream auf der Website können Sie hr INFO auch mit einem externen Player, beispielsweise dem VLC-Player, abspielen» ([страница](https://www.hr-inforadio.de/livestream/index.html)) |
| radiobob.de | RADIO BOB! Classic Rock, RADIO BOB! BOBs Alternative Rock, RADIO BOB - Power Metal, RadioBob, Radio BOB и ещё 4 | «im iTunes App Store» ([страница](https://www.radiobob.de/radiobob/mybob-app)) |
| oldiesinternetradio.com | Oldies Internet Radio | «Oldies Internet Radio» ([страница](https://oldiesinternetradio.com/)) |
| jawharafm.net | Jawhara FM | «Ecoute la radio sur Windows Media Player Ecoute la radio sur Itunes» ([страница](https://www.jawharafm.net/ar/webradio/webradio2/216)) |
| esradio.libertaddigital.com | esRadio Madrid, esRadio_AAC, EsRadio | «iTunes» ([страница](https://esradio.libertaddigital.com/)) |
| rtbf.be | RTBF La Première, La Première - Bruxelles, Classic21, Classic 21 80's New Wave, RTBF Classic 21 | «follow\"}],[\"$\",\"meta\",\"4\",{\"name\":\"verify-v1\",\"content\":\"ElLCgmAk3WnVju9JjouVvTCR41cgLBDl92yuPIQ1KTI=\"}],[\"$\",\"meta\",\"5\",{\"name\":\"apple-itunes-app\",\"content\":\"app-id=412453498, app-argument=https://www» ([страница](https://www.rtbf.be/lapremiere)) |
| radioparty.pl | Radio Party - Kanał Główny, Radioparty.pl Dj Mixes Party, Radioparty.pl Energy2000 | «Winamp 128kbps» ([страница](https://radioparty.pl/ramowka/glowny)) |
| 80sforever.radio | 80s Forever - We Keep The 80s Alive | «Winamp / iTune s: http://azuracast» ([страница](https://www.80sforever.radio/how-to-listen/)) |
| lounge.fm | Lounge.FM - 100% Austria | «LoungeFM App im iTunes Store» ([страница](https://www.lounge.fm/empfangen/app/)) |
| smoothjazz.com.pl | SmoothJazz.com.pl 320k MP3 | «INTERNET RADIO» ([страница](https://smoothjazz.com.pl/)) |
| beachfm.co.jp | Shonan Beach FM 78.9 | «サイマルラジオを視聴するためには、Windows Media Playerが必要です。» ([страница](https://www.beachfm.co.jp/about/help/)) |
| music.yojosuknam.com | yojosuknam Radio | «다른 앱(VLC, 라디오 앱, 스마트 스피커 등)에서 들으려면 이 주소를 넣으세요» ([страница](https://music.yojosuknam.com/radio)) |
| europafm.ro | Europa FM, EuropaFM | «În cazul în care preferi să asculţi Europa FM într-un player extern, poţi folosi VLC, Windows Media Player, Winamp sau orice alt player care suportă standardul ACC+ Ascultă Europa FM online în playerul preferat» ([страница](https://www.europafm.ro/club-vip/faq/cum-asculti-europa-fm/)) |
| wfuv.org | 90.7 WFUV | «SONOS:» ([страница](https://wfuv.org/options)) |
| radio886.at | radio 88.6, 88.6 Classic Rock, 88.6 Hard Rock | «Windows Media Player» ([страница](https://radio886.at/Backstage/Empfang/Webstreams?page=Webstreams&content=headerpreview)) |
| magicfm.ro | Magic FM , Magic Party Mix, Magic FM Love | «Ascultă în WinAmp» ([страница](https://www.magicfm.ro/)) |
| lan.fm | Club Hits 2000s | «Свой плеер M3U MP3 XSPF» ([страница](https://www.lan.fm/)) |
| franceinter.fr | France Inter | «Du contrepoint sacré de Cererols à la poésie intime de Dowland, Clément Rochefort réunit onze jalons emblématiques du répertoire baroque» ([страница](https://www.radiofrance.fr/ecouter-musique/classique)) |
| radiomaya.blogspot.com | Radio Campursari Yogyakarta | «Streaming Radio Campursari Jogjakarta ini tidak autoplay, silahkan klik play media player dan tunggu beberapa saat» ([страница](https://radiomaya.blogspot.com/2018/08/streaming-radio-campursari-jogjakarta.html?m=1)) |
| bossajazzbrasil.com | Bossa Jazz Brasil | «I live between Switzerland and Panama and in both places, I always have it on SONOS, throughout the house» ([страница](https://bossajazzbrasil.com/)) |
| chillofi-radio.dez.ovh | Chillofi Radio: relax & study beats | «fr myTuner VLC» ([страница](https://www.kalizoradio.com/radio/lofi/)) |
| liquiddnbstation.ucoz.net | Liquid DnB Station | «Слушать в своем плеере» ([страница](https://liquiddnbstation.ucoz.net/)) |
| lebkuchen-radio.de | Christmas Radio | «Unser Streamingpartner – höre Lebkuchen Radio einfach und unkompliziert über diese wundervolle Plattform für Internetradios» ([страница](https://lebkuchen-radio.de/empfang)) |
| grittyrockradio.com | Gritty Rock Radio | «iTunes» ([страница](https://www.grittyrockradio.com/en/how-to-listen-to-gritty-rock-radio)) |
| z100.iheart.com | Z100 WHTZ FM 100.3 New York | «Sonos» ([страница](https://z100.iheart.com/apps/)) |
| weatherusa.net | NOAA Weather Radio - Dallas, Texas (KEC56) | «400 KNAMedia - Internet Radio from Charleston, West Virginia -- Listen» ([страница](https://www.weatherusa.net/radio)) |
| edmdnb.com | DnB&EDM | «AIMP» ([страница](https://edmdnb.com/help-faq)) |
| country108.com | Country 108 | «Streaming URLs für Internetradio-Empfänger (Internetradios, FRITZ!Fon …) oder Player-Software (VLC, Winamp …):» ([страница](https://www.country108.com/)) |
| wunc.org | WUNC 91.5 NPR Newscast | «Download it from the iTunes App store , and see links for the latest WUNC News stories, podcasts, and more» ([страница](https://www.wunc.org/ways-to-listen-to-wunc-online)) |
| ostseewelle.de | Ostseewelle  | «WLAN-Radio» ([страница](https://www.ostseewelle.de/empfang/%C3%9Cber-Amazon-Echo-h%C3%B6ren-id367785.html)) |
| radiopilatus.ch | Radio Pilatus | «Um Radio Pilatus übers Internet zu hören, nutzt du die Livestream-URLs für dein Internetradio» ([страница](https://www.radiopilatus.ch/ueber-uns/radio-pilatus-dab-und-digital-weltweit-empfangen-140227836)) |
| capitaldance.com |  CAPITAL DANCE: The UK's Official Dance Station - Londres, Inglaterra, Capital Dance | «Download 'Think of You' on iTunes» ([страница](https://www.capitaldance.com/terms-conditions/)) |
| absolutechillout.com | Absolute Chillout | «Absolute Chillout Internet Radio» ([страница](http://www.absolutechillout.com/)) |
| meinkinderradio.at | Radino - Mein Kinderradio Wien 103,2 | «Kennt Dein Internetradio unsere Adresse schon?» ([страница](https://www.meinkinderradio.at/empfang/)) |
| turkuradyo.net | TürküRadyo | «Winamp / VLC (» ([страница](https://turkuradyo.net/)) |
| radi.fm | Radi.fm 中文古典音乐 | «用VLC Media Player» ([страница](https://radi.fm/ZhongwenGudianYinyue/)) |
| berliner-rundfunk.de | Berliner Rundfunk 91.4 | «Unseren Livestream empangen Sie zum Beispiel mit dem kostenlosen Programm VideoLan VLC media player» ([страница](https://www.berliner-rundfunk.de/programm/empfang)) |
| radiosummernight.ch | 1000 Weihnachten | «Sonos:» ([страница](https://radiosummernight.ch/empfang/)) |
| kissfm.de | 98.8 Kiss FM | «Destiny's Child (Beyoncé Knowles, Kelly Rowland und Michelle Williams), bei einem Auftritt» ([страница](https://www.kissfm.de/streams/unsere-kiss-streams/oldschool-r-n-b)) |
| ukhozifm.co.za | Ukhozi FM S.A | «VIA ITUNES» ([страница](https://www.ukhozifm.co.za/ukhozifm/frequently-asked-questions/)) |
| goodnews.org.tw | 佳音經典音樂網 | «安裝 VLC Player 軟體» ([страница](http://www.goodnews.org.tw/faqs.php)) |
| radio-romantic.ro | Romantic Radio | «Winamp» ([страница](https://radio-romantic.ro/)) |
| hirschmilch.de | Hirschmilch Radio Psytrance, Hirschmilch Radio Prog-House, Hirschmilch Radio - Organic-House, Hirschmilch Radio Electronic | «24/7 Chillout Electronic Hypnotic Organic-House Prog-House Progressive Psytrance Techno Internet Radio Streams » Hirschmilch» ([страница](https://hirschmilch.de/homepage)) |
| sensimedia.net | senshiphop | «Web/Media Players» ([страница](https://sensimedia.net/radio/other/web)) |
| radioclassique.fr | Radio Classique (France) | «sur Itunes» ([страница](https://www.radioclassique.fr/comment-ecouter-radio-classique-frequence-appli/)) |
| lebonmix.radio | Le Bon Mix HiFi Flac 1411 Kbps | «- En rentrant l'URL sur votre ordinateur dans le lecteur multim&eacute;dia VLC ou FooBar2000 (PC et Mac), avec un DAC en USB pour &eacute;coute au casque filaire ou vers un syst&egrave;me son amplifi&eacute; :» ([страница](https://www.lebonmix.radio/hifi)) |
| radiodeea.ro | Radio DEEA | «Listen with your favourite radio player: Live Stream (for Winamp player, VLC etc» ([страница](https://radiodeea.ro/live-streaming)) |
| u7radio.org | The Very Best Of Art Bell - U7 Radio (U7Radio.org) | «U7 Radio provides 3 streams of 24/7 internet radio — including the Very Best of Art Bell» ([страница](https://u7radio.org/)) |
| roshidonfm.uz | Roshidon FM radiosi | «ONLINE INTERNET RADIO» ([страница](https://roshidonfm.uz/)) |
| radiolabelleaventure.com | Radio La Belle Aventure | «VLC, iTunes, Winamp ou une enceinte connectée : ajoutez simplement l'adresse de notre flux, indiquée dans la FAQ» ([страница](https://www.radiolabelleaventure.com/)) |
| 1035kissfm.iheart.com | 103.5 KISS FM - WKSC-FM Chicago | «Sonos» ([страница](https://1035kissfm.iheart.com/apps/)) |
| controradio.it | Controradio | «Winamp, iTunes» ([страница](https://www.controradio.it/streaming-come-ascoltare-controradio/)) |
| sanjaydeshpande.com | Sandesh Radio | «Sandesh Radio is a pioneer internet radio exclusively dedicated to pure forms of Indian Classical music like instrumental and vocal music, basically focusing on unexplored talents across the globe» ([страница](http://www.sanjaydeshpande.com/sandeshradio.htm)) |
| antennebrandenburg.de | Antenne Brandenburg | «Stars bei Antenne Brandenburg - bei iTunes» ([страница](https://www.antennebrandenburg.de/programm/hoeren/podcasts/antenne_star_interviews/Antenne_Star_Interviews.html)) |
| kdfc.com | Classical California KDFC AAC | «To play in Sonos, Bose or any 3rd party streaming device» ([страница](https://www.classicalcalifornia.org/articles/how-to-listen-to-classical-california)) |
| dieneue1077.de | DIE NEUE 107.7 Rock & Pop | «Sonos Lautsprecher» ([страница](https://dieneue1077.de/radio-hoeren)) |
| hpr.org | HPR1: Traditional Classic Country | «Live Radio Channels (choose your player and bandwidth)» ([страница](https://hpr.org/listen/)) |
| rnz.co.nz | RNZ National MP3, RNZ National AAC (128kbps) | «iTunes, VLC)» ([страница](https://www.rnz.co.nz/listen/amfm)) |
| francebleu.fr | France Bleu Provence, ICI 100% Chansons françaises, France Bleu Alsace | «Retrouvez ICI sur Alexa d’Amazon, Google Assistant de Google, Siri d’Apple et Sonos Voice Controler de Sonos : voici comment accéder aux contenus ICI sur les différents appareils compatibles» ([страница](https://www.ici.fr/comment-ecouter-ici-sur-les-assistants-vocaux)) |
| voiceofvashon.org | Vashon Island Alerts 1650 AM - Vashon Island, Washington | «On iTunes (for iPhone, iPad and iPod Touch):» ([страница](https://voiceofvashon.org/vov-app/)) |
| bobskaradio.com | Bob's Ska Radio | «Or click to open in your player» ([страница](https://www.bobskaradio.com/radioxmas/htmlplayer.html)) |
| thebuzz.iheart.com | 94.5 The Buzz Houston's Rock and Alternative | «ing":false,"queryParamsHandling":"ORIGINAL"},{"id":"/d26b0b7471e225ae153e11dc5cc63ea5/inferno/477ce75fe29dbbb67d84ba3e441099efd58aa992","priority":0,"source":"/sonos","regex":false,"schedule":{"begin":1543208400000,"end":4115978604802},"destination":{"type":"URL","value":"https://sonos» ([страница](https://thebuzz.iheart.com/)) |
| nevasayneva.com | Bushwick Radio | «Independent internet radio from Bushwick, Brooklyn since 2012, streaming hip-hop, boom bap, R&B, reggae, dancehall and house 24/7» ([страница](https://nevasayneva.com/)) |
| kissfm.md | Kiss FM Moldova | «Ascultă în WinAmp» ([страница](https://www.kissfm.md/)) |
| muziektop50.nl | Muziekknallers  | «wij zijn een internetradio ons motto is u vraagt wij draaien» ([страница](https://www.muziektop50.nl/?i=1503)) |
| topradio.be | Topradio TopRetroArena | «Het beste van Tomorrowland» ([страница](https://www.topradio.be/player/topretroarena)) |
| docradio.org | Christian music channel  | «Listen on your Amazon Echo, Sonos, Bose, or Google Nest smart speaker by simply asking it to Play D-O-C Radio» ([страница](https://docradio.org/waystolisten.html)) |
| wfmu.org | WFMU | «Recommended players: VLC Player ( Mac or PC ) \| iTunes (Mac or PC) \| Winamp (PC only)» ([страница](https://wfmu.org/ssaudionet.shtml)) |
| kissfm.com.au | Kiss FM 87.6, 87.8 & 88.0 Melbourne, VIC | «2026 has brought My Love with Seamus D on Spinnin&#8217; Records, To The Max and You Da Shh Girl, plus a set at Tomorrowland» ([страница](https://kissfm.com.au/)) |
| radio-ethiopia.com |  Bisrat FM 101.1 Addis Ababa · 101.1 FM | «Mirt Internet Radio» ([страница](https://radio-ethiopia.com/stations)) |
| frequence3.com | Frequence 3 Gold FLAC, FREQUENCE 3 - DANCE FLAC [Powered by IKOULA] - M2 Club | «Sur Itunes» ([страница](https://www.frequence3.com/howlisten/)) |
| onlineradiofm.com | RTL - France | «Free live FM, AM & internet radio from around the world» ([страница](https://onlineradiofm.com/fr/faq/)) |
| ranfm.lk | Ran FM | «Listen in your favourite player» ([страница](https://ranfm.lk/)) |
| republicbroadcasting.org | RBN - Republic Broadcastin Network | «or with &#8220;INTERNET RADIOS&#8221;!» ([страница](http://republicbroadcasting.org/listen-live/)) |
| avtoradio.lv | Авторадио Латвия | «jpg&url_achat=https://itunes» ([страница](http://avtoradio.lv/)) |
| europaplus.ru | Europa Plus | «Слушай любимое радио где угодно и когда угодно с новым официальным приложением Европы Плюс! Никаких регистраций, подписок и рекламы — просто скачивай и включай плеер в один клик» ([страница](https://europaplus.ru/app)) |
| onefm.ro | One FM Dance | «Facebook Instagram Ascultă în Winamp» ([страница](https://www.onefm.ro/)) |
| radioflomanele.ro | Radio Flo Manele  | «Asculta Live in Winamp» ([страница](https://radioflomanele.ro/)) |
| ntv.de | Korean city pop | «Streit um Wehrmachtslied Heino stürmt mit "Erika" iTunes-Spitze - und kontert Kritik» ([страница](https://www.n-tv.de/)) |
| radio.macinmind.com | Antioch OTR | «iTunes/Music use File or Advanced menu--Open Stream» ([страница](https://radio.macinmind.com/)) |
| nordiclodgeradio.com | nordic lodge copenhagen | «Listen with Windows Media Player» ([страница](https://www.nordiclodgeradio.com/)) |
