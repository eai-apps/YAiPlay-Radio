/** Замена src/utils/platform.ts в сборке для App Store (подставляет ios/web/vite.config.ts). */
export const isNativeApp: boolean = typeof window !== 'undefined' && !!(window as any).Capacitor?.isNativePlatform?.();
export const isStoreBuild: boolean = true;
export const isIosStoreBuild: boolean = true;
export const isRuStoreBuild: boolean = false;
export const RUSTORE_TV_BLOCK = { countries: [] as string[], categories: [] as string[], newsNames: /^\b$/, officialNames: /^\b$/ };
export const FEATURES = { apkLinks: false, otaUpdates: false, recorder: false, tvStreams: false };
export const DATA_BASE = 'https://eai-apps.github.io/YAiPlay-Radio/';
/** На iPhone и iPad громкость меняют только боковые кнопки и Пункт управления */
export const CAN_SET_VOLUME: boolean = false;
