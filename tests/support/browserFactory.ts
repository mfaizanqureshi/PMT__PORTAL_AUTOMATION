import { chromium, BrowserContext, Page } from '@playwright/test';
import fs from 'fs';
import os from 'os';
import path from 'path';
import { browserLaunchOptions, browserContextOptions, tracingOptions } from '../../src/config/browserConfig';
import { executionConfig } from '../../src/config/executionConfig';
import { envManager } from '../../src/utils/envManager';

let sharedSessionContext: BrowserContext | undefined;
let sharedSessionPage: Page | undefined;

const CHROME_ZOOM_PERCENT = 75;

// Chrome persists zoom as log-scale "levels" (base 1.2), not raw percentages.
function toChromeZoomLevel(percent: number): number {
  return Math.log(percent / 100) / Math.log(1.2);
}

// Chrome's real, per-origin zoom (the % shown next to the 3-dot menu) lives in
// the profile's Preferences file, not anywhere CDP/keyboard automation can reach.
// Seeding "partition.default_zoom_level" before launch applies it to every site
// in that profile. This requires a dedicated user-data-dir per browser instance,
// so each context now launches its own persistent Chrome profile instead of
// sharing one browser process.
function createZoomedUserDataDir(zoomPercent: number): string {
  const userDataDir = fs.mkdtempSync(path.join(os.tmpdir(), 'pw-chrome-profile-'));
  const defaultProfileDir = path.join(userDataDir, 'Default');
  fs.mkdirSync(defaultProfileDir, { recursive: true });

  const preferences = {
    partition: {
      default_zoom_level: { x: toChromeZoomLevel(zoomPercent) },
    },
    // A persistent profile enables Chrome's real password manager UI (unlike
    // the old throwaway contexts), so turn off the "Save password?" prompt.
    credentials_enable_service: false,
    profile: {
      password_manager_enabled: false,
    },
  };

  fs.writeFileSync(path.join(defaultProfileDir, 'Preferences'), JSON.stringify(preferences));
  return userDataDir;
}

const contextUserDataDirs = new WeakMap<BrowserContext, string>();

// Disproven 2026-09-25 via trace: the reCAPTCHA request still used the app's original
// hardcoded key after this ran, so the app does not read window.__env.CAPTCHA at runtime.
// Real fix requires preprod-v2-portal.paymytuition.com to be allowlisted for the site key
// (outside this repo). As a test-side workaround instead: block the real reCAPTCHA script
// from ever loading and replace window.grecaptcha with a stub that resolves immediately,
// so the app's login flow never talks to Google at all.
async function stubRecaptcha(context: BrowserContext): Promise<void> {
  await context.route(/recaptcha/, (route) => route.abort());
  await context.addInitScript((token: string) => {
    (window as any).grecaptcha = {
      ready: (cb: () => void) => cb(),
      execute: () => Promise.resolve(token),
      render: () => 0,
      reset: () => undefined,
    };
  }, envManager.getCaptchaToken());
}

async function launchZoomedPersistentContext(): Promise<BrowserContext> {
  const userDataDir = createZoomedUserDataDir(CHROME_ZOOM_PERCENT);
  const context = await chromium.launchPersistentContext(userDataDir, {
    ...browserLaunchOptions,
    ...browserContextOptions,
  });
  // Single place the DEFAULT_TIMEOUT from .env is applied, so no page or step code
  // needs its own timeout value.
  context.setDefaultTimeout(executionConfig.defaultTimeout);
  context.setDefaultNavigationTimeout(executionConfig.defaultTimeout);
  await stubRecaptcha(context);
  contextUserDataDirs.set(context, userDataDir);
  return context;
}

// The shared session's profile directory is stable (not a fresh mkdtemp per run) and is
// never deleted, so cookies/history/cache accumulate across runs instead of every run
// presenting Google's invisible reCAPTCHA with a completely blank, history-less browser -
// confirmed via trace that a login can silently hang forever after the click (no reCAPTCHA
// verification call, no login API call) on a brand-new profile. One directory per Cucumber
// parallel worker (stable across runs of that worker slot, distinct across concurrent
// workers) so parallel execution can't collide on a locked profile directory.
function getSharedProfileUserDataDir(): string {
  const workerId = process.env.CUCUMBER_WORKER_ID ?? 'main';
  const dir = path.join(os.tmpdir(), 'pw-chrome-profile-shared', `worker-${workerId}`);
  fs.mkdirSync(dir, { recursive: true });
  return dir;
}

// Only seeds the zoom preference the first time this profile directory is ever used -
// on later runs Chrome's own Preferences file (with its own accumulated state) is left
// alone rather than being clobbered by our minimal JSON on every launch.
function ensureZoomedSharedProfile(userDataDir: string, zoomPercent: number): void {
  const defaultProfileDir = path.join(userDataDir, 'Default');
  const preferencesPath = path.join(defaultProfileDir, 'Preferences');
  if (fs.existsSync(preferencesPath)) {
    return;
  }

  fs.mkdirSync(defaultProfileDir, { recursive: true });
  const preferences = {
    partition: {
      default_zoom_level: { x: toChromeZoomLevel(zoomPercent) },
    },
    credentials_enable_service: false,
    profile: {
      password_manager_enabled: false,
    },
  };
  fs.writeFileSync(preferencesPath, JSON.stringify(preferences));
}

async function launchZoomedSharedProfileContext(): Promise<BrowserContext> {
  const userDataDir = getSharedProfileUserDataDir();
  ensureZoomedSharedProfile(userDataDir, CHROME_ZOOM_PERCENT);

  try {
    const context = await chromium.launchPersistentContext(userDataDir, {
      ...browserLaunchOptions,
      ...browserContextOptions,
    });
    context.setDefaultTimeout(executionConfig.defaultTimeout);
    context.setDefaultNavigationTimeout(executionConfig.defaultTimeout);
    await stubRecaptcha(context);
    // Deliberately not added to contextUserDataDirs - this directory must survive
    // closeBrowserContext()/closeSharedSessionContext() so it persists across runs.
    return context;
  } catch (error) {
    // Chrome locks a user-data-dir to one running instance, so an overlapping run (or a
    // previous run's browser still shutting down) makes the shared profile unusable.
    // Fall back to a throwaway profile rather than failing the whole run - it just loses
    // this run's accumulated cookies/cache, not correctness.
    console.log(`⚠️ Shared Chrome profile unavailable (${(error as Error).message.split('\n')[0]}) - using a temporary profile for this run.`);
    return launchZoomedPersistentContext();
  }
}

// Reuses a session saved by scripts/save-auth-state.ts (.auth/<TEST_ENV>-state.json): cookies
// (incl. the Cloudflare Access one) and localStorage. No-op when the file does not exist.
// Persistent contexts take no storageState option, so it is applied after launch.
async function applySavedAuthState(context: BrowserContext): Promise<void> {
  const file = path.join('.auth', `${envManager.getCurrentEnv()}-state.json`);
  if (!fs.existsSync(file)) {
    return;
  }
  const state = JSON.parse(fs.readFileSync(file, 'utf-8'));
  if (state.cookies?.length) {
    await context.addCookies(state.cookies);
  }
  for (const origin of state.origins ?? []) {
    if (!origin.localStorage?.length) continue;
    await context.addInitScript(({ host, items }: { host: string; items: { name: string; value: string }[] }) => {
      if (window.location.origin === host) {
        for (const { name, value } of items) window.localStorage.setItem(name, value);
      }
    }, { host: origin.origin, items: origin.localStorage });
  }
}

export async function createBrowserContext(): Promise<{ context: BrowserContext; page: Page }> {
  const context = await launchZoomedPersistentContext();
  await applySavedAuthState(context);

  if (executionConfig.traceMode !== 'off') {
    await context.tracing.start(tracingOptions);
  }

  const page = context.pages()[0] ?? (await context.newPage());

  return { context, page };
}

export async function getSharedSessionContext(): Promise<{ context: BrowserContext; page: Page }> {
  if (!sharedSessionContext) {
    sharedSessionContext = await launchZoomedSharedProfileContext();
    await applySavedAuthState(sharedSessionContext);

    if (executionConfig.traceMode !== 'off') {
      await sharedSessionContext.tracing.start(tracingOptions);
    }
  }

  if (!sharedSessionPage || sharedSessionPage.isClosed()) {
    sharedSessionPage = sharedSessionContext.pages()[0] ?? (await sharedSessionContext.newPage());
  }

  return { context: sharedSessionContext, page: sharedSessionPage };
}

// Kept separate from getSharedSessionContext() so Authentication.feature's shared
// session is unaffected. Probes whether the context/page Before already handed the
// scenario is still alive; relaunches and updates the same singleton (so later
// scenarios' getSharedSessionContext() calls see the recovered session too) if not.
export async function ensureSharedSessionAlive(context: BrowserContext, page: Page): Promise<{ context: BrowserContext; page: Page; recovered: boolean }> {
  try {
    await page.evaluate(() => true);
    return { context, page, recovered: false };
  } catch {
    // Falls through to relaunch below - the shared session is dead.
  }

  sharedSessionContext = await launchZoomedSharedProfileContext();

  if (executionConfig.traceMode !== 'off') {
    await sharedSessionContext.tracing.start(tracingOptions);
  }

  sharedSessionPage = sharedSessionContext.pages()[0] ?? (await sharedSessionContext.newPage());

  return { context: sharedSessionContext, page: sharedSessionPage, recovered: true };
}

export async function closeBrowserContext(context: BrowserContext): Promise<void> {
  const userDataDir = contextUserDataDirs.get(context);
  await context.close();
  if (userDataDir) {
    fs.rmSync(userDataDir, { recursive: true, force: true });
  }
}

export async function closeSharedSessionContext(tracePath?: string): Promise<void> {
  if (sharedSessionContext) {
    if (executionConfig.traceMode !== 'off') {
      // A missing/!cleaned-up tracing artifact must not take down the whole run at teardown.
      try {
        if (tracePath) {
          await sharedSessionContext.tracing.stop({ path: tracePath });
        } else {
          await sharedSessionContext.tracing.stop();
        }
      } catch (error) {
        console.log(`⚠️ Could not save shared session trace: ${(error as Error).message.split('\n')[0]}`);
      }
    }

    await closeBrowserContext(sharedSessionContext);
    sharedSessionContext = undefined;
    sharedSessionPage = undefined;
  }
}
