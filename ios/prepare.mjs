/** Готовит файлы для Xcode: веб-часть, настройки Capacitor, звук будильника. Перед этим — npm run build:ios. */
import fs from 'node:fs';
import path from 'node:path';

const root = path.resolve(import.meta.dirname, '..');
const gen = path.join(root, 'ios/App/Resources/generated');
fs.rmSync(gen, { recursive: true, force: true });
fs.mkdirSync(gen, { recursive: true });
fs.cpSync(path.join(root, 'dist-ios'), path.join(gen, 'public'), { recursive: true });
fs.writeFileSync(
  path.join(gen, 'capacitor.config.json'),
  JSON.stringify(
    {
      appId: process.env.YAI_APP_ID || 'com.yaiplay.radio',
      appName: 'YAiPlay Radio',
      webDir: 'public',
      loggingBehavior: 'none',
      ios: { backgroundColor: '#0e0924ff', contentInset: 'never', appendUserAgent: 'YAi-Store', webContentsDebuggingEnabled: false },
      packageClassList: [],
    },
    null,
    2
  )
);

// Мелодия будильника для iOS 16–18: 28 секунд, мягкое нарастание (своя, без чужих прав)
const rate = 16000;
const notes = [523.25, 659.25, 783.99, 1046.5, 783.99, 659.25];
const n = rate * 28;
const pcm = Buffer.alloc(44 + n * 2);
pcm.write('RIFF', 0);
pcm.writeUInt32LE(36 + n * 2, 4);
pcm.write('WAVEfmt ', 8);
[[16, 4], [1, 2], [1, 2], [rate, 4], [rate * 2, 4], [2, 2], [16, 2]].reduce((o, [v, s]) => (s === 4 ? pcm.writeUInt32LE(v, o) : pcm.writeUInt16LE(v, o)), 16);
pcm.write('data', 36);
pcm.writeUInt32LE(n * 2, 40);
for (let i = 0; i < n; i++) {
  const t = i / rate;
  const k = Math.floor(t / 0.4);
  const local = t - k * 0.4;
  const f = notes[k % notes.length];
  const env = Math.min(1, local / 0.01) * Math.exp(-local * 5);
  const v = (Math.sin(2 * Math.PI * f * t) + 0.35 * Math.sin(4 * Math.PI * f * t)) * env * (0.25 + 0.6 * Math.min(1, t / 12));
  pcm.writeInt16LE(Math.round(Math.max(-1, Math.min(1, v * 0.7)) * 32767), 44 + i * 2);
}
fs.writeFileSync(path.join(gen, 'alarm.wav'), pcm);
console.log('✓ Файлы для Xcode готовы');
