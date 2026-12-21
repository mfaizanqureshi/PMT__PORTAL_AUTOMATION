import { BrowserContext, ConsoleMessage, Page, Request, Response } from '@playwright/test';

export interface HealthIssue {
  kind: 'console-error' | 'api-error' | 'request-failed' | 'page-error';
  detail: string;
}

// Collects browser console errors, failed HTTP responses (>= 400), failed requests and uncaught
// page errors from a page (and any popup it opens) so a test can assert "no console / API errors".
// Third-party hosts (chat widget, reCAPTCHA, analytics) are ignored - they are not app bugs.
export class PageHealthMonitor {
  private readonly issues: HealthIssue[] = [];
  private readonly watched = new Set<Page>();

  constructor(private readonly context: BrowserContext, private readonly ignoredHosts: string[]) {}

  start(page: Page): void {
    this.watch(page);
    this.context.on('page', popup => this.watch(popup));
  }

  private ignored(url: string): boolean {
    try {
      const host = new URL(url).host;
      return this.ignoredHosts.some(h => host === h || host.endsWith(`.${h}`));
    } catch {
      return false;
    }
  }

  private watch(page: Page): void {
    if (this.watched.has(page)) return;
    this.watched.add(page);

    page.on('console', (msg: ConsoleMessage) => {
      if (msg.type() !== 'error') return;
      const where = msg.location().url;
      if (where && this.ignored(where)) return;
      this.issues.push({ kind: 'console-error', detail: `${msg.text()} (${where || 'no source'})` });
    });
    page.on('pageerror', (error: Error) => {
      this.issues.push({ kind: 'page-error', detail: error.message });
    });
    page.on('response', (response: Response) => {
      if (response.status() < 400 || this.ignored(response.url())) return;
      const req = response.request();
      this.issues.push({ kind: 'api-error', detail: `${response.status()} ${req.method()} ${response.url()}` });
    });
    page.on('requestfailed', (request: Request) => {
      const reason = request.failure()?.errorText ?? 'unknown';
      // Navigations that hand off to a download are aborted by design
      if (reason.includes('ERR_ABORTED') || this.ignored(request.url())) return;
      this.issues.push({ kind: 'request-failed', detail: `${request.method()} ${request.url()} - ${reason}` });
    });
  }

  found(): HealthIssue[] {
    return [...this.issues];
  }

  report(): string {
    return this.issues.map((i, n) => `${n + 1}. [${i.kind}] ${i.detail}`).join('\n');
  }
}
