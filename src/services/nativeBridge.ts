/**
 * Мост к нативной части приложений: Android (native/android) и iPhone/iPad (ios/App).
 * На сайте все функции просто ничего не делают.
 */
import { Capacitor, registerPlugin } from '@capacitor/core';

interface YAiNativePlugin {
  getLaunchAction(): Promise<{ action?: string | null }>;
  updateNowPlaying(o: { title: string; subtitle: string; playing: boolean }): Promise<void>;
  saveLibrary(o: Record<string, unknown>): Promise<void>;
  setAlarm(o: Record<string, unknown>): Promise<{ exact: boolean; next: number }>;
  stopAlarm(): Promise<void>;
  openExactAlarmSettings(): Promise<void>;
  share(o: { title: string; text: string }): Promise<void>;
  relayFetch(o: { url: string; method: string; headers: Record<string, string>; body?: string }): Promise<{ status: number; body: string; contentType: string }>;
  // ---- только iPhone / iPad (ios/App) ----
  playerQueue(o: { items: LibItem[]; currentId: string }): Promise<void>;
  playerState(): Promise<NativeState>;
  playerSleep(o: { sec: number }): Promise<void>;
  shareFile(o: { name: string; content: string }): Promise<void>;
  speechStart(o: { lang: string }): Promise<{ text: string }>;
  speechStop(): Promise<void>;
  addListener(event: 'remote' | 'launchAction', cb: (d: { action?: string }) => void): Promise<{ remove: () => void }>;
}

/** Что сейчас играет в нативном плеере iOS (могли переключить с экрана блокировки, виджета или CarPlay) */
export interface NativeState {
  id: string;
  name: string;
  url: string;
  subtitle: string;
  playing: boolean;
  /** сколько секунд осталось таймеру сна; −1 — выключен */
  sleep: number;
}

const Native = registerPlugin<YAiNativePlugin>('YAiNative');

/** Только для relayFetch.ts: запрос через наши ретрансляторы (нативно, с закреплёнными сертификатами). */
export const nativeRelayFetch = (o: { url: string; method: string; headers: Record<string, string>; body?: string }) => Native.relayFetch(o);

export const hasNative = (): boolean => {
  try {
    return Capacitor.getPlatform() !== 'web' && Capacitor.isPluginAvailable('YAiNative');
  } catch {
    return false;
  }
};

/** Приложение для iPhone / iPad */
export const isIosNative = (): boolean => {
  try {
    return Capacitor.getPlatform() === 'ios' && Capacitor.isPluginAvailable('YAiNative');
  } catch {
    return false;
  }
};

const safe = async <T>(fn: () => Promise<T>): Promise<T | undefined> => {
  if (!hasNative()) return undefined;
  try {
    return await fn();
  } catch {
    return undefined;
  }
};

export const nativeNowPlaying = (title: string, subtitle: string, playing: boolean) =>
  safe(() => Native.updateNowPlaying({ title, subtitle, playing }));

export interface LibItem {
  id: string;
  name: string;
  url: string;
  subtitle?: string;
  art?: string;
}
let lastLib = '';
export const nativeSaveLibrary = (lib: { fav: LibItem[]; recent: LibItem[]; record: LibItem[] }) => {
  const s = JSON.stringify(lib);
  if (s === lastLib) return;
  lastLib = s;
  return safe(() => Native.saveLibrary(lib as any));
};

// ---------- iPhone / iPad ----------
/** Список для «дальше/назад»: на экране блокировки страница «спит», станции переключает сам нативный плеер */
export const nativeQueue = (items: LibItem[], currentId: string) => (isIosNative() ? safe(() => Native.playerQueue({ items, currentId })) : undefined);
export const nativeState = () => (isIosNative() ? safe(() => Native.playerState()) : Promise.resolve(undefined));
/** Таймер сна в нативном плеере (работает при выключенном экране); 0 — выключить */
export const nativeSleep = (sec: number) => (isIosNative() ? safe(() => Native.playerSleep({ sec })) : undefined);
export const nativeShareFile = (name: string, content: string) => safe(() => Native.shareFile({ name, content }));
export const nativeSpeech = (lang: string) => Native.speechStart({ lang });
export const nativeSpeechStop = () => safe(() => Native.speechStop());

export const nativeSetAlarm = (o: { enabled: boolean; hour: number; minute: number; days: number[]; url: string; name: string; fadeSec: number; id?: string }) =>
  safe(() => Native.setAlarm(o as any));
export const nativeStopAlarm = () => safe(() => Native.stopAlarm());
export const nativeOpenExactAlarmSettings = () => safe(() => Native.openExactAlarmSettings());
export const nativeLaunchAction = async (): Promise<string | null> => (await safe(() => Native.getLaunchAction()))?.action || null;
export const onNative = (event: 'remote' | 'launchAction', cb: (action: string) => void): (() => void) => {
  if (!hasNative()) return () => {};
  let h: { remove: () => void } | null = null;
  let gone = false;
  Native.addListener(event, (d) => d?.action && cb(d.action))
    .then((x) => (gone ? x.remove() : (h = x)))
    .catch(() => {});
  return () => {
    gone = true;
    h?.remove();
  };
};

/** Системное окно «Поделиться» Android / iOS (в приложении у WebView нет navigator.share) */
export const nativeShare = async (title: string, text: string): Promise<boolean> => {
  if (!hasNative()) return false;
  try {
    await Native.share({ title, text });
    return true;
  } catch {
    return false; // старый APK без этой функции
  }
};
