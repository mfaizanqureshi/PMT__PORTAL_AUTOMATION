/**
 * Saves the browser session (cookies + the COMPLETE localStorage of every origin) to
 * .auth/<TEST_ENV>-state.json so later runs can reuse it without logging in again.
 *
 * You sign in by hand in the browser that opens (Cloudflare Access / Microsoft SSO, OTP).
 * The script waits until you are back on the app host, then saves and closes.
 * No credentials are typed or stored by this script.
 *
 * Run (PowerShell, from D:\, Node 18+):
 *   node -r ts-node/register scripts/save-auth-state.ts
 */
import { chromium } from '@playwright/test';
import fs from 'fs';
import path from 'path';
import { envManager } from '../src/utils/envManager';

const baseUrl = envManager.getUiBaseUrl();
const outFile = path.join('.auth', `${envManager.getCurrentEnv()}-state.json`);
const SIGN_IN_BUDGET_MS = Number(process.env.SIGN_IN_TIMEOUT ?? 300000); // from env, not hardcoded

(async () => {
  const browser = await chromium.launch({ headless: false });
  const context = await browser.newContext();
  const page = await context.newPage();
  await page.goto(baseUrl, { waitUntil: 'domcontentloaded' });
  console.log(`Sign in in the opened browser (${baseUrl}). Waiting up to ${SIGN_IN_BUDGET_MS / 1000}s...`);

  const appHost = new URL(baseUrl).host;
  await page.waitForURL(u => u.host === appHost, { timeout: SIGN_IN_BUDGET_MS });
  await page.waitForLoadState('domcontentloaded');

  fs.mkdirSync(path.dirname(outFile), { recursive: true });
  const state = await context.storageState({ path: outFile });
  const keys = state.origins.reduce((n, o) => n + o.localStorage.length, 0);
  console.log(`Saved ${state.cookies.length} cookies and ${keys} localStorage entries to ${outFile}`);
  await browser.close();
})().catch(err => { console.error(err); process.exit(1); });
