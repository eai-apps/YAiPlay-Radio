/** Как src/constants/streamPolicy.ts, но вернуть запрещённые станции нельзя (в App Store их нет никогда). */
import policy from '../../data/stream-policy.json';

const HOSTS = (policy.blockedHosts || []).map((h) => h.host.toLowerCase());
export const BLOCKED_STATIONS: { host: string; name: string; reason: string }[] = [];
export function setAllowedStreamHosts(_allowed: string[]) {}
const hostOf = (u?: string) => {
  try {
    return u ? new URL(u).hostname.toLowerCase() : '';
  } catch {
    return '';
  }
};
export function isBlockedSource(st: { url?: string; url_resolved?: string; homepage?: string }): boolean {
  return [st.url, st.url_resolved, st.homepage].some((u) => {
    const h = hostOf(u);
    return !!h && HOSTS.some((b) => h === b || h.endsWith('.' + b));
  });
}
