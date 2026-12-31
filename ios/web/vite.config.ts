/**
 * Сборка сайта для приложения iPhone / iPad (App Store): `npm run build:ios` → папка dist-ios.
 * Исходники сайта и Android не меняются: часть модулей подменяется здесь (как в lite/vite.config.ts),
 * а отдельные строки правятся правилами EDITS. Если правило больше не подходит к исходнику — сборка падает,
 * чтобы лишний текст не попал в магазин незаметно.
 */
import { defineConfig, type Plugin } from 'vite';
import react from '@vitejs/plugin-react';
import tailwindcss from '@tailwindcss/vite';
import path from 'node:path';

const root = path.resolve(import.meta.dirname, '../..');
const web = (f: string) => path.join(root, 'ios/web', f).replaceAll('\\', '/');

const REPLACE: [RegExp, string][] = [
  [/(^|\/)utils\/platform$|^\.\/platform$/, 'platform.ts'],
  [/(^|\/)utils\/owner$/, 'owner.ts'],
  [/(^|\/)constants\/streamPolicy$/, 'streamPolicy.ts'],
  [/(^|\/)appUpdater$/, 'appUpdater.ts'],
  [/\/(AdminModal|SuggestStationModal|AppsView|LiveTVView|RecorderModal|UpdateBanner|PartnersBlock)$/, 'Nothing.tsx'],
  [/\/ProView$/, 'ThemesView.tsx'],
  [/\/InfoTelegramView$/, 'InfoView.tsx'],
  [/\/AboutModal$/, 'AboutModal.tsx'],
];

/** [файл, что искать, на что заменить] */
const EDITS: [string, string | RegExp, string][] = [
  ['components/BottomPlayer.tsx', 'Эквалайзер YAi PRO', 'Эквалайзер'],
  ['components/Sidebar.tsx', /\s*\{item\.isProBadge && \([\s\S]*?<\/span>\s*\)\}/, ''],
  ['components/Sidebar.tsx', /\s*isProBadge: true,/, ''],
  ['components/Sidebar.tsx', /<span className="text-\[9px\] font-mono text-violet-400">PRO TOOLS<\/span>/, ''],
  ['components/Sidebar.tsx', /\s*\{ id: 'tv' as MainTab[^\n]*/, ''],
  ['components/Sidebar.tsx', /\s*\{ id: 'apps' as MainTab[^\n]*/, ''],
  ['components/Sidebar.tsx', /\s*\{!isNativeApp && \(\s*<a href=\{LITE_URL\}[\s\S]*?<\/a>\s*\)\}/, ''],
  ['components/Sidebar.tsx', /\s*\{!isNativeApp && \(\s*<a href=\{RU_MIRROR_URL\}[\s\S]*?<\/a>\s*\)\}/, ''],
  ['components/BottomNav.tsx', /\s*\{ id: 'tv' as MainTab[^\n]*/, ''],
  ['components/BottomNav.tsx', /\s*\{ id: 'apps' as MainTab[^\n]*/, ''],
  ['components/BottomNav.tsx', /\s*\{!isNativeApp && \(\s*<a\s+href=\{LITE_URL\}[\s\S]*?<\/a>\s*\)\}/, ''],
  ['components/BottomNav.tsx', /\s*\{!isNativeApp && \(\s*<a\s+href=\{RU_MIRROR_URL\}[\s\S]*?<\/a>\s*\)\}/, ''],
  ['components/Header.tsx', /<a\s+href="https:\/\/yaiplayer\.pages\.dev\/"[\s\S]*?<\/a>/, ''],
  ['components/Header.tsx', /alert\('Голосовой ввод не поддерживается[^\n]*/, "alert('Голосовой ввод сейчас недоступен');"],
  ['components/AlarmModal.tsx', 'Сработает, даже если приложение закрыто', 'Прозвенит, даже если приложение закрыто'],
  ['components/AlarmModal.tsx', 'Автоматически начнет вещание в назначенное время', 'Зазвонит в назначенное время. Станция включится кнопкой «Включить радио» или нажатием на уведомление'],
  ['components/AlarmModal.tsx', ' (сайт должен быть открыт)', ''],
  ['components/EqualizerModal.tsx', 'Меняет звук сразу, на любой станции', 'Меняет звук сразу. На станциях формата HLS не действует'],
  ['components/SyncModal.tsx', 'или очистке браузера', 'или переустановке приложения'],
  ['components/GlobeView.tsx', 'станций, которые работают на сайте', 'работающих станций'],
  ['constants/themes.ts', 'Gold VIP', 'Gold'],
  // Тексты и ссылки из админки сайта в приложение не попадают — только данные
  ['context/YAiSettingsContext.tsx', '  // Версию задаёт код, а не файл контента', "  for (const k of ['appTitle', 'appSubtitle', 'customLogoUrl', 'telegramUrl', 'customLinks', 'customTvChannels', 'partners', 'heroTitle', 'heroSubtitle', 'versionChangelog', 'dmcaPolicy', 'allowedStreamHosts', 'adminLock']) delete c[k];\n  if (c.hiddenSections) c.hiddenSections = c.hiddenSections.filter((x: string) => x !== 'pro' && x !== 'nativeplayer');"],
  // Выключенные владельцем разделы помним на устройстве: они не мелькают при запуске и не появляются без интернета
  ['context/YAiSettingsContext.tsx', 'useState<SiteContent>({})', "useState<SiteContent>(() => sanitizeSiteContent(readJson('YAi_site_content_v1')))"],
  ['context/YAiSettingsContext.tsx', '        setPublished(pub);\n', "        setPublished(pub);\n        try {\n          if (Object.keys(pub).length) localStorage.setItem('YAi_site_content_v1', JSON.stringify(pub));\n        } catch {}\n"],
  ['context/YAiSettingsContext.tsx', "telegramUrl: 'https://t.me/YAiPlayer'", "telegramUrl: ''"],
  ['context/YAiSettingsContext.tsx', /customLinks: \[[\s\S]*?\n  \],/, 'customLinks: [],'],
  ['context/YAiSettingsContext.tsx', 'напишите нам через официальный Telegram-канал', 'напишите нам через форму поддержки'],
  ['context/AudioPlayerContext.tsx', /\s*import\('@capgo\/capacitor-media-session'\)\s*\.then\(\(\{ MediaSession \}\) => MediaSession\.setPlaybackState[\s\S]*?\.catch\(\(\) => \{\}\);/, ''],
  ['context/AudioPlayerContext.tsx', /import\('@capgo\/capacitor-media-session'\)[\s\S]*?\.catch\(\(e\) => console\.warn\('Нативная карточка плеера недоступна', e\)\);/, ''],
  // Запрещённая станция из старого избранного или по чужой ссылке тоже не включится
  ['context/AudioPlayerContext.tsx', '      if (!audioRef.current || !station) return;\n', "      if (!audioRef.current || !station) return;\n      if (isBlockedSource(station)) {\n        setError('Эта станция не разрешает слушать себя в сторонних приложениях');\n        return;\n      }\n"],
  ['context/AudioPlayerContext.tsx', "import { isNativeApp }", "import { isBlockedSource } from '../constants/streamPolicy';\nimport { isNativeApp }"],
  ['utils/visibility.ts', /export const TOGGLABLE_SECTIONS[\s\S]*?\n\];/, 'export const TOGGLABLE_SECTIONS: { id: string; label: string }[] = [];'],
  ['services/share.ts', /export function openInAppLink[\s\S]*?\n\}/, 'export function openInAppLink(_hash: string): string | null {\n  return null;\n}'],
  ['App.tsx', /\s*\/\/ Набрали #admin в адресе[\s\S]*?\n  \}, \[\]\);/, ''],
  ['App.tsx', 'FREE RADIO', 'WORLD RADIO'],
  ['context/YAiSettingsContext.tsx', /APP_VERSION = 'v[^']*'/, `APP_VERSION = 'v${process.env.YAI_VERSION || '1.0.0'}'`],
  // Слова о цене в приложении не нужны: оно всё открыто сразу
  ['App.tsx', 'Тысячи бесплатных радиостанций', 'Тысячи радиостанций'],
  ['App.tsx', /(>\s*)Бесплатно(\s*<)/, '>Эквалайзер<'],
  ['components/MobileHome.tsx', 'Бесплатно · без рекламы · без регистрации', 'Без рекламы · без регистрации'],
  ['services/share.ts', 'Слушай бесплатно в', 'Слушай в'],
  ['components/Header.tsx', /\s*\{onOpenAdmin && \([\s\S]*?<\/button>\s*\)\}/, ''],
  ['components/Sidebar.tsx', /\s*\{onOpenAdmin && \([\s\S]*?<\/button>\s*\)\}/, ''],
];

/** Внутренние имена: чтобы поиск по готовой сборке был чистым, их тоже переименовываем во всех файлах */
const RENAME: [RegExp, string][] = [
  [/(['"])pro\1/g, '$1themes$1'],
  [/\bisPro\b/g, 'allOpen'],
  [/\btogglePro\b/g, 'toggleAll'],
  [/\bonTogglePro\b/g, 'onToggleAll'],
  [/navPro: '[^']*'/g, "navPro: 'Оформление'"],
  [/\bnavPro\b/g, 'navThemes'],
  [/gold-vip/g, 'gold'],
  [/О сайте & История версий/g, 'О приложении'],
  [/(\n\s*)Crown,/g, '$1Palette as Crown,'],
  [/, Crown,/g, ', Palette as Crown,'],
];

/** Часы и батарея iPhone / iPad: полоса сверху, шапка и боковое меню начинаются под ней */
const SAFE_AREA = `
body::before{content:'';position:fixed;top:0;left:0;right:0;height:env(safe-area-inset-top);z-index:45;background:rgba(9,9,11,.92);pointer-events:none}
header.sticky{top:env(safe-area-inset-top)}
@media (min-width:768px){
  aside.h-screen{padding-top:calc(env(safe-area-inset-top) + 1rem)}
  header.sticky{top:0;padding-top:calc(env(safe-area-inset-top) + .625rem)}
  main{padding-top:max(1.5rem,env(safe-area-inset-top))}
}`;

function appStore(): Plugin {
  const used = new Set<number>();
  return {
    name: 'yai-app-store',
    enforce: 'pre',
    resolveId(id, importer) {
      if (!importer || importer.replaceAll('\\', '/').includes('/node_modules/')) return null;
      for (const [re, file] of REPLACE) if (re.test(id)) return web(file);
      return null;
    },
    transform(code, id) {
      const file = id.replaceAll('\\', '/').split('?')[0];
      const i = file.indexOf('/src/');
      if (i < 0 || file.includes('/node_modules/')) return null;
      const rel = file.slice(i + 5);
      EDITS.forEach(([f, find, to], n) => {
        if (f !== rel) return;
        const next = typeof find === 'string' ? code.replaceAll(find, () => to) : code.replace(find, () => to);
        if (next === code) this.error(`Правка для App Store не подошла: ${f} ← ${find}. Обновите EDITS в ios/web/vite.config.ts`);
        code = next;
        used.add(n);
      });
      for (const [re, to] of RENAME) code = code.replace(re, to);
      return { code, map: null };
    },
    buildEnd(err) {
      if (err) return;
      EDITS.forEach(([f, find], n) => {
        if (!used.has(n)) this.error(`Файл правки не попал в сборку: ${f} (${find})`);
      });
    },
    transformIndexHtml: {
      order: 'pre',
      handler: (html) =>
        html
          .replace('</head>', `<style>${SAFE_AREA}</style>\n  </head>`)
          .replace('тысячи бесплатных радиостанций', 'тысячи радиостанций')
          .replace(/\s*<!-- iPhone: тёмная заставка[\s\S]*?(?=\s*<!-- Тёмный фон)/, '')
          .replace(/\s*<meta property="og:[^>]*>/g, '')
          .replace(/\s*<meta name="(twitter|apple-mobile|mobile-web)[^>]*>/g, '')
          .replace(/\s*<!-- Установка как приложение[^>]*-->/, '')
          .replace(/\s*<link rel="(manifest|apple-touch-icon)"[^>]*>/g, ''),
    },
  };
}

export default defineConfig({
  root,
  base: './',
  publicDir: false,
  plugins: [appStore(), react(), tailwindcss()],
  define: { __BUILD__: JSON.stringify((process.env.BUILD_ID || process.env.GITHUB_SHA || 'dev').slice(0, 7)) },
  resolve: { alias: { '@': root } },
  build: { outDir: path.join(root, 'dist-ios'), emptyOutDir: true, target: 'safari16.4' },
});
