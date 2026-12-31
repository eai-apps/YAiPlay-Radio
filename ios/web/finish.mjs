/** После сборки: докладывает картинки и страницу конфиденциальности, затем ищет запрещённые слова в готовой сборке. */
import fs from 'node:fs';
import path from 'node:path';

const root = path.resolve(import.meta.dirname, '../..');
const out = path.join(root, 'dist-ios');
for (const f of ['logo.png', 'logo-globe.png', 'favicon.png', 'globe']) fs.cpSync(path.join(root, 'public', f), path.join(out, f), { recursive: true });
fs.copyFileSync(path.join(root, 'ios/web/privacy.html'), path.join(out, 'privacy.html'));

const B = '(?<![\\p{L}\\p{N}])';
const E = '(?![\\p{L}\\p{N}])';
const RULES = [
  ['слово', new RegExp(`${B}(pro|vip|premium|donate|donation|paywall|crown)${E}`, 'giu')],
  ['слово', /платн\p{L}*|бета-тест\p{L}*|купить|покупк\p{L}*|подписк[аиу]\p{L}*|донат\p{L}*|оплат\p{L}*|корон[аыу]/giu],
  ['витрина', /\.apk|\bAPK\b|google play|play\.google|rustore|android tv|IPTV|t\.me\/YAi|yaiplayer\.pages/giu],
  ['админка', /админ-панель|панель администратора|\/admin\/|ADMIN_PASSWORD/giu],
];
/** Совпадения, которые не видны человеку и не относятся к покупкам (служебный код библиотек) */
const ALLOW = JSON.parse(fs.readFileSync(path.join(root, 'ios/web/allow.json'), 'utf8'));
let bad = 0;
const walk = (d) => fs.readdirSync(d, { withFileTypes: true }).flatMap((e) => (e.isDirectory() ? walk(path.join(d, e.name)) : [path.join(d, e.name)]));
for (const f of walk(out)) {
  if (!/\.(js|css|html|json|webmanifest|txt)$/.test(f)) continue;
  const text = fs.readFileSync(f, 'utf8');
  for (const [kind, re] of RULES)
    for (const m of text.matchAll(re)) {
      const around = text.slice(Math.max(0, m.index - 50), m.index + m[0].length + 50).replace(/\s+/g, ' ');
      if (ALLOW.some((a) => around.includes(a.text))) continue;
      bad++;
      console.error(`✗ ${kind} «${m[0]}» — ${path.relative(root, f)}: …${around}…`);
    }
}
if (bad) {
  console.error(`\nВ сборке для App Store остались запрещённые слова: ${bad}`);
  process.exit(1);
}
console.log('✓ Сборка для App Store: запрещённых слов, ссылок на загрузки и админки нет');
