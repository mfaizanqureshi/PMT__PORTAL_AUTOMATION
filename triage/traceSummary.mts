import fs from 'node:fs';
import AdmZip from 'adm-zip';
import type { TraceSummary } from './types.mjs';

const MAX_ITEMS = 15;
// Hosts that are noise for triage (analytics, fonts, ...). Extend as needed.
const IGNORED_HOSTS = /google-analytics|googletagmanager|doubleclick|hotjar|fonts\.g(oogle)?static|sentry\.io/i;

/** Reads a Playwright trace .zip and pulls out what matters for triage. */
export function summarizeTrace(tracePath: string): TraceSummary | undefined {
  if (!fs.existsSync(tracePath)) return undefined;
  try {
    const zip = new AdmZip(tracePath);
    const lines = (name: string) =>
      (zip.getEntry(name) ? zip.readAsText(name) : '')
        .split('\n')
        .filter(Boolean)
        .map((l) => { try { return JSON.parse(l); } catch { return undefined; } })
        .filter(Boolean);

    const events = lines('trace.trace');
    const befores = new Map<string, any>();
    const failedActions: string[] = [];
    const consoleErrors: string[] = [];
    let lastUrl: string | undefined;

    for (const ev of events) {
      if (ev.type === 'before') befores.set(ev.callId, ev);
      if (ev.type === 'after' && ev.error) {
        const b = befores.get(ev.callId);
        const what = b ? `${b.apiName ?? `${b.class}.${b.method}`} ${b.params?.selector ?? b.params?.url ?? ''}`.trim() : ev.callId;
        failedActions.push(`${what} -> ${String(ev.error.message).split('\n')[0]}`);
      }
      if (ev.type === 'console' && (ev.messageType === 'error' || ev.messageType === 'warning')) {
        consoleErrors.push(`[${ev.messageType}] ${String(ev.text).slice(0, 300)}`);
      }
      if (ev.type === 'event' && ev.method === 'pageError') consoleErrors.push(`[pageerror] ${JSON.stringify(ev.params).slice(0, 300)}`);
      if (ev.type === 'frame-snapshot' && ev.snapshot?.frameUrl) lastUrl = ev.snapshot.frameUrl;
    }

    const httpErrors: string[] = [];
    for (const n of lines('trace.network')) {
      const s = n.snapshot;
      const status = s?.response?.status;
      const url: string = s?.request?.url ?? '';
      if (!status || IGNORED_HOSTS.test(url)) continue;
      if (status >= 400 || status === -1) httpErrors.push(`${status === -1 ? 'FAILED' : status} ${s.request.method} ${url.slice(0, 200)}`);
    }

    return {
      failedActions: failedActions.slice(-MAX_ITEMS),
      consoleErrors: [...new Set(consoleErrors)].slice(-MAX_ITEMS),
      httpErrors: [...new Set(httpErrors)].slice(-MAX_ITEMS),
      lastUrl,
    };
  } catch (err) {
    return { failedActions: [`(could not read trace: ${(err as Error).message})`], consoleErrors: [], httpErrors: [] };
  }
}
