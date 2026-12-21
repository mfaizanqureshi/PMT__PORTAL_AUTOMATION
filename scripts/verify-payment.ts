/**
 * READ-ONLY verification: open student 1000053's emulator and read the
 * Payment Plan History + Payment History to confirm the plan + $51.25 charge
 * created by the automated payment. Submits nothing.
 *
 * Run (PowerShell, from D:\):
 *   $env:DISCOVERY_OUT="<scratchpad>"; node -r ts-node/register scripts/verify-payment.ts
 */
import { Page } from '@playwright/test';
import fs from 'fs';
import path from 'path';
import { getSharedSessionContext, closeSharedSessionContext } from '../tests/support/browserFactory';
import { envManager } from '../src/utils/envManager';
import { LoginPage } from '../src/ui/pages/LoginPage';
import { PaymentPlanPage } from '../src/ui/pages/PaymentPlanPage';
import { StudentPortalPage } from '../src/ui/pages/StudentPortalPage';

const STUDENT = process.env.DISC_STUDENT ?? '1000053';
const OUT = path.join(process.env.DISCOVERY_OUT ?? '.', 'verify-payment.json');
const out: any = { at: new Date().toISOString(), tabs: {} };
const save = () => fs.writeFileSync(OUT, JSON.stringify(out, null, 2));

async function readTab(page: Page, tabName: string, key: string) {
  const tab = page.getByText(tabName, { exact: true }).first();
  try {
    await tab.waitFor({ state: 'visible', timeout: 60000 });
    await tab.scrollIntoViewIfNeeded().catch(() => undefined);
    await tab.click();
  } catch (e) {
    out.tabs[key] = { error: `tab not clickable: ${String(e).split('\n')[0].slice(0, 80)}` };
    save();
    console.log(`⚠️ ${tabName}: ${String(e).split('\n')[0].slice(0, 80)}`);
    return;
  }
  await page.waitForTimeout(6000);
  const rows = await page
    .getByRole('row')
    .allTextContents()
    .then((t) => t.map((s) => s.replace(/\s+/g, ' ').trim()).filter(Boolean))
    .catch(() => []);
  const body = (await page.locator('body').innerText().catch(() => '')).replace(/\s+/g, ' ').slice(0, 1500);
  out.tabs[key] = { rows, body };
  save();
  console.log(`\n=== ${tabName} ===`);
  rows.forEach((r) => console.log('  ', r));
}

(async () => {
  console.log(`🔎 Verify payment for ${STUDENT} on ${envManager.getCurrentEnv().toUpperCase()}`);
  const { context, page } = await getSharedSessionContext();
  try {
    const loginPage = new LoginPage(page);
    await loginPage.goto();
    if (loginPage.isOnLoginForm()) {
      await loginPage.login(process.env.TEST_USERNAME!, process.env.TEST_PASSWORD!);
    }
    await page.waitForURL('**/payments*', { waitUntil: 'domcontentloaded', timeout: 180000 });
    console.log('✅ on dashboard');

    await new PaymentPlanPage(page).clickSideMenu();
    await page.getByText('Service Center', { exact: true }).click();
    await page.getByText('Student Emulator', { exact: true }).click();
    const portal = new StudentPortalPage(page);
    await portal.enterStudnetID(STUDENT);
    const [sim] = await Promise.all([context.waitForEvent('page'), portal.clickContinue()]);
    await sim.waitForLoadState('domcontentloaded').catch(() => undefined);
    await sim.getByText('Payment Center', { exact: true }).first().waitFor({ state: 'visible', timeout: 120000 }).catch(() => undefined);
    console.log(`✅ emulator open for ${STUDENT}`);

    await readTab(sim, 'Payment Plan History', 'planHistory');
    await readTab(sim, 'Payment History', 'paymentHistory');
    console.log(`\n📝 saved -> ${OUT}`);
  } catch (err) {
    out.error = String(err).slice(0, 400);
    save();
    console.error('❌ verify error:', err);
  } finally {
    await closeSharedSessionContext().catch(() => undefined);
    process.exit(0);
  }
})();
