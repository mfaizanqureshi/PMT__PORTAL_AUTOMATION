// Self-healing check for PaymentPlan.feature's shared session (@sharedSession tag) -
// Before hook already provides the shared context/page via getSharedSessionContext();
// this verifies it's still alive and recovers it if not, then ensures the scenario is
// actually logged in.
import { Given } from '@cucumber/cucumber';
import { Page } from '@playwright/test';
import { CustomWorld } from '../../support/world';
import { LoginPage } from '../../../src/ui/pages/LoginPage';
import { envManager } from '../../../src/utils/envManager';
import { ensureSharedSessionAlive } from '../../support/browserFactory';

// Checks "still on /login", not "on /payments" - a real scenario ends on other
// authenticated routes (e.g. the payment-plans list), which a /payments-only check
// would wrongly treat as logged out and re-login every scenario for nothing.
async function ensureLoggedIn(page: Page): Promise<void> {
  if (!page.url().includes('/login') && page.url() !== 'about:blank') {
    return;
  }

  await page.goto(`${envManager.getUiBaseUrl()}/login`, { waitUntil: 'domcontentloaded' });

  // Race the login form against an already-authenticated redirect, which can lag
  // behind domcontentloaded (same reasoning as LoginPage.goto()'s own race).
  await Promise.race([
    page.locator('input[placeholder="Enter email*"]').waitFor({ state: 'visible' }),
    page.waitForURL((url) => !url.pathname.includes('/login')),
  ]);

  if (!page.url().includes('/login')) {
    return;
  }

  const email = process.env.TEST_USERNAME;
  const password = process.env.TEST_PASSWORD;
  if (!email || !password) {
    throw new Error('TEST_USERNAME and TEST_PASSWORD must be configured.');
  }
  await new LoginPage(page).login(email, password);
  await page.waitForURL((url) => !url.pathname.includes('/login'));
}

// Longer step timeout than the global default (STEP_TIMEOUT in .env) - this step pays
// the QA environment's cold-cache cost (bundles measured at up to 30s each) whenever it's
// the first login in a fresh browser/worker, on top of the login submission itself. That
// applies to every worker under --parallel, not just the file's first scenario, so the
// extra headroom lives here rather than in any one scenario.
Given('the session is ready', { timeout: 300000 }, async function (this: CustomWorld) {
  const { context, page, recovered } = await ensureSharedSessionAlive(this.context!, this.page!);
  this.context = context;
  this.page = page;
  this.loginPage = new LoginPage(this.page);

  if (recovered) {
    console.log('🔧 Shared session was dead - relaunched.');
  }

  await ensureLoggedIn(this.page);
});
