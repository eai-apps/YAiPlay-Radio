import React from 'react';
import { AlarmClock, CheckCircle2, Radio, Sliders, Sparkles, Video, X } from 'lucide-react';
import { YAiLogo } from '../../src/components/YAiLogo';
import { isSectionHidden } from '../../src/utils/visibility';
import { useYAiSettings } from '../../src/context/YAiSettingsContext';

const FEATURES = [
  'Фоновое воспроизведение, экран блокировки и Пункт управления',
  '10-полосный эквалайзер, усиление басов и живой спектр',
  'Защита от обрывов: запас эфира от 1 до 12 секунд',
  'Виджет с кнопкой ▶ и радио-будильник',
  'Таймер сна с плавным затуханием',
  'Избранное, плейлисты и перенос на другое устройство',
];

/** «О приложении» для App Store */
export const AboutModal: React.FC<{ onClose: () => void }> = ({ onClose }) => {
  const { settings } = useYAiSettings();
  return (
    <div className="fixed inset-0 z-[65] flex items-center justify-center p-4 bg-black/80 backdrop-blur-md animate-fade-in">
      <div className="relative w-full max-w-2xl rounded-3xl bg-zinc-950 border border-zinc-800 shadow-2xl overflow-hidden flex flex-col max-h-[85vh]">
        <div className="relative p-6 border-b border-zinc-800/80 bg-gradient-to-r from-cyan-950/40 via-zinc-950 to-violet-950/40 flex items-center justify-between">
          <div className="flex items-center gap-4">
            <YAiLogo size="md" allowUpload={false} />
            <div>
              <h2 className="text-xl font-black text-white tracking-tight">YAiPlay Radio</h2>
              <p className="text-xs text-violet-400 font-mono mt-0.5">{settings.appVersion}</p>
            </div>
          </div>
          <button onClick={onClose} aria-label="Закрыть" className="p-1.5 rounded-xl text-zinc-400 hover:text-white hover:bg-zinc-800 transition-colors">
            <X className="w-5 h-5" />
          </button>
        </div>
        <div className="p-6 overflow-y-auto space-y-6">
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5">
            {[
              { icon: Radio, title: 'Десятки тысяч станций мира', text: 'Каталог Radio Browser: страны, жанры, артисты, настроение.' },
              isSectionHidden(settings, 'webcams')
                ? { icon: Video, title: '3D-глобус', text: 'Станции на вращающемся глобусе.' }
                : { icon: Video, title: 'Веб-камеры и 3D-глобус', text: 'Города и курорты мира, станции на вращающемся глобусе.' },
              { icon: Sliders, title: 'Максимальное качество звука', text: 'Лучший поток станции, а при плохой связи — режим «Слабый интернет».' },
              { icon: AlarmClock, title: 'Будильник и таймер сна', text: 'Просыпайтесь и засыпайте под любимую станцию.' },
            ].map(({ icon: Icon, title, text }) => (
              <div key={title} className="p-3 rounded-2xl bg-zinc-900/60 border border-zinc-800/80 flex items-start gap-3">
                <Icon className="w-5 h-5 text-violet-400 shrink-0 mt-0.5" />
                <div>
                  <h4 className="text-xs font-bold text-white">{title}</h4>
                  <p className="text-[11px] text-zinc-400 mt-0.5">{text}</p>
                </div>
              </div>
            ))}
          </div>
          <div className="p-4 rounded-2xl border bg-gradient-to-b from-cyan-950/20 to-zinc-900/80 border-cyan-500/30">
            <div className="text-sm font-bold text-white flex items-center gap-2 mb-2">
              <Sparkles className="w-4 h-4 text-violet-400" /> В этой версии
            </div>
            <ul className="space-y-1.5">
              {FEATURES.map((f) => (
                <li key={f} className="text-xs text-zinc-300 flex items-start gap-2">
                  <CheckCircle2 className="w-3.5 h-3.5 text-cyan-400 shrink-0 mt-0.5" />
                  <span>{f}</span>
                </li>
              ))}
            </ul>
          </div>
        </div>
        <div className="p-4 border-t border-zinc-800 bg-zinc-900/30 flex items-center justify-between">
          <div className="text-[11px] text-zinc-500 font-mono">YAiPlay Radio © {new Date().getFullYear()}</div>
          <button onClick={onClose} className="px-5 py-2 rounded-xl bg-zinc-800 hover:bg-zinc-700 text-white font-medium text-xs transition-colors">
            Закрыть
          </button>
        </div>
      </div>
    </div>
  );
};
