import React from 'react';
import { FileText, Globe, Info, MessageSquare, ShieldCheck } from 'lucide-react';
import { YAiLogo } from '../../src/components/YAiLogo';
import { useYAiSettings } from '../../src/context/YAiSettingsContext';
import { isSectionHidden } from '../../src/utils/visibility';
import { rightsText } from './texts';

/** «О проекте» в приложении для App Store: без ссылок на каналы и загрузки, связь — через форму поддержки. */
export const InfoTelegramView: React.FC<{ onSuggestStation: () => void; [k: string]: unknown }> = ({ onSuggestStation }) => {
  const { settings } = useYAiSettings();
  const cams = !isSectionHidden(settings, 'webcams');
  return (
    <div className="flex flex-col gap-6 max-w-4xl mx-auto py-4">
      <div className="relative overflow-hidden rounded-3xl p-6 sm:p-8 bg-gradient-to-br from-cyan-950/60 via-zinc-900 to-zinc-950 border border-cyan-800/40 shadow-2xl">
        <div className="absolute top-0 right-0 w-72 h-72 bg-cyan-600/10 rounded-full blur-[90px] pointer-events-none" />
        <div className="relative z-10 flex items-start gap-4">
          <div className="relative shrink-0">
            <YAiLogo size="lg" className="w-14 h-14 rounded-full border border-cyan-400/50 shadow-[0_0_25px_rgba(6,182,212,0.4)]" />
            <div className="absolute -bottom-1 -right-1 p-1 bg-cyan-500 text-zinc-950 rounded-full shadow-md font-bold">
              <Info className="w-3.5 h-3.5" />
            </div>
          </div>
          <div>
            <div className="flex items-center gap-2">
              <h1 className="text-xl sm:text-2xl font-extrabold text-white">YAiPlay Radio</h1>
              <span className="px-2 py-0.5 rounded-full text-[10px] font-mono font-bold bg-cyan-500/20 text-cyan-300 border border-cyan-500/30">{settings.appVersion}</span>
            </div>
            <p className="text-xs sm:text-sm text-zinc-300 mt-1 max-w-lg leading-relaxed">
              Радио со всего мира: жанры, страны, подборки по настроению{cams ? ' и веб-камеры' : ''}.
            </p>
          </div>
        </div>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
        <button onClick={onSuggestStation} className="p-5 rounded-2xl bg-zinc-900/70 hover:bg-zinc-800/80 border border-zinc-800/80 text-left transition-all flex items-start gap-4 group">
          <div className="p-3 rounded-xl bg-theme-subtle text-theme-accent shrink-0">
            <MessageSquare className="w-5 h-5" />
          </div>
          <div>
            <h3 className="text-sm font-bold text-white">Предложить радиостанцию / Написать разработчику</h3>
            <p className="text-xs text-zinc-400 mt-1">Знаете крутую станцию{cams ? ' или веб-камеру' : ''}, которой нет в каталоге? Отправьте нам ссылку.</p>
          </div>
        </button>
        <a href="./privacy.html" className="p-5 rounded-2xl bg-zinc-900/70 hover:bg-zinc-800/80 border border-zinc-800/80 text-left transition-all flex items-start gap-4 group">
          <div className="p-3 rounded-xl bg-violet-500/10 text-violet-300 shrink-0">
            <ShieldCheck className="w-5 h-5" />
          </div>
          <div>
            <h3 className="text-sm font-bold text-white">Политика конфиденциальности</h3>
            <p className="text-xs text-zinc-400 mt-1">Какие данные остаются на устройстве, а какие хранит сервер синхронизации.</p>
          </div>
        </a>
      </div>

      <div className="p-6 rounded-3xl bg-zinc-900/50 border border-zinc-800/80">
        <h2 className="text-base font-bold text-white flex items-center gap-2 mb-3">
          <Globe className="w-5 h-5 text-theme-accent" />
          <span>О каталоге станций{cams ? ' и веб-камер' : ''}</span>
        </h2>
        <div className="space-y-2 text-xs sm:text-sm text-zinc-300 leading-relaxed">
          <p>
            Каталог — <strong>десятки тысяч живых радиостанций</strong> из открытой базы Radio Browser и laut.fm. Если один сервер каталога не отвечает, приложение само переходит на другой.
          </p>
          {cams && <p>Раздел «Веб-камеры» показывает города, курорты, горы и побережья — можно смотреть и слушать музыку одновременно.</p>}
        </div>
      </div>

      <div className="p-6 rounded-3xl bg-zinc-900/40 border border-zinc-800/60">
        <div className="flex items-center gap-2 mb-3">
          <FileText className="w-5 h-5 text-cyan-400" />
          <h2 className="text-sm font-bold text-zinc-200">Права на эфиры</h2>
        </div>
        <div className="text-xs text-zinc-300 leading-relaxed whitespace-pre-line bg-zinc-950/70 p-4 rounded-2xl border border-zinc-800/80">{rightsText(cams)}</div>
      </div>
    </div>
  );
};
