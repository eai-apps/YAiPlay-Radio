import React from 'react';
import { Check, Palette, Zap, ShieldCheck, Moon } from 'lucide-react';
import { THEMES } from '../../src/constants/themes';
import { ThemeId } from '../../src/types/radio';
import { YAiLogo } from '../../src/components/YAiLogo';

/** «Оформление»: все темы открыты сразу. Вёрстка — как у раздела в Android. */
export const ProView: React.FC<{ activeTheme: ThemeId; onSelectTheme: (id: ThemeId) => void; [k: string]: unknown }> = ({ activeTheme, onSelectTheme }) => (
  <div className="flex flex-col gap-8 max-w-4xl mx-auto py-4">
    <div className="relative overflow-hidden rounded-3xl p-6 sm:p-10 border border-theme-subtle bg-gradient-to-br from-zinc-900 via-zinc-950 to-black shadow-2xl">
      <div className="absolute top-0 right-0 w-80 h-80 bg-theme-subtle rounded-full blur-[100px] pointer-events-none" />
      <div className="relative z-10 flex items-start gap-4">
        <div className="relative shrink-0">
          <YAiLogo size="lg" className="w-16 h-16 rounded-full border-2 border-violet-400/60 shadow-[0_0_25px_rgba(96,65,216,0.4)]" />
          <div className="absolute -bottom-1 -right-1 p-1 bg-gradient-to-tr from-violet-500 to-cyan-300 text-zinc-950 rounded-full shadow-md">
            <Palette className="w-3.5 h-3.5" />
          </div>
        </div>
        <div>
          <h1 className="text-2xl sm:text-3xl font-extrabold tracking-tight text-white">Оформление</h1>
          <p className="text-sm text-zinc-400 mt-1 max-w-lg">Выберите цветовую тему — кнопки, спектр и свечение поменяются сразу.</p>
        </div>
      </div>
    </div>

    <div className="p-6 rounded-3xl bg-zinc-900/60 border border-zinc-800/80">
      <h2 className="text-lg font-bold text-white flex items-center gap-2 mb-6">
        <Palette className="w-5 h-5 text-theme-accent" />
        <span>Темы</span>
      </h2>
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3.5">
        {THEMES.map((theme) => {
          const isSelected = activeTheme === theme.id;
          return (
            <button
              key={theme.id}
              onClick={() => onSelectTheme(theme.id)}
              className={`p-4 rounded-2xl border text-left transition-all duration-200 flex items-center justify-between ${
                isSelected ? 'bg-zinc-800/90 border-theme-accent shadow-lg shadow-theme-glow ring-1 ring-theme-accent' : 'bg-zinc-900/90 hover:bg-zinc-800/70 border-zinc-800'
              }`}
            >
              <div className="flex items-center gap-3">
                <div className={`w-8 h-8 rounded-xl bg-gradient-to-tr ${theme.previewGradient} shadow-md shrink-0`} />
                <div>
                  <div className="text-sm font-bold text-white">{theme.name}</div>
                  <div className="text-[11px] text-zinc-400">{theme.badge}</div>
                </div>
              </div>
              {isSelected ? (
                <div className="w-6 h-6 rounded-full bg-theme-accent flex items-center justify-center text-white shrink-0">
                  <Check className="w-3.5 h-3.5" />
                </div>
              ) : (
                <span className="text-xs text-zinc-500 font-medium">Выбрать</span>
              )}
            </button>
          );
        })}
      </div>
    </div>

    <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
      {[
        { icon: Zap, title: 'Фильтр по качеству звука', desc: 'Показывайте только станции 128+ или 256–320 kbps — фильтр в верхней панели.' },
        { icon: ShieldCheck, title: 'Без рекламы', desc: 'Никаких баннеров, всплывающих окон и пауз.' },
        { icon: Moon, title: 'Таймер сна', desc: 'Радио плавно выключится через заданное время.' },
        { icon: Palette, title: '5 тем YAi', desc: 'Цветовые схемы переключаются сразу во всём приложении.' },
      ].map(({ icon: Icon, title, desc }) => (
        <div key={title} className="p-5 rounded-2xl bg-zinc-900/60 border border-zinc-800/80 flex items-start gap-4">
          <div className="p-2.5 rounded-xl bg-theme-subtle text-theme-accent shrink-0">
            <Icon className="w-5 h-5" />
          </div>
          <div>
            <h3 className="text-base font-semibold text-white">{title}</h3>
            <p className="text-xs text-zinc-400 mt-1 leading-relaxed">{desc}</p>
          </div>
        </div>
      ))}
    </div>
  </div>
);
