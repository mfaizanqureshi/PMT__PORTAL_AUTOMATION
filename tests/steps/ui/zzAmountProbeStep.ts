// TEMPORARY probe - delete after the 3 amount scenarios are fixed.
import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import { executionConfig } from '../../../src/config/executionConfig';

When('PROBE I click PAY NOW and log what happens {string}', async function (this: CustomWorld, label: string) {
  const page = this.simulatorPage!;
  const payNow = page.getByRole('button', { name: 'PAY NOW', exact: true });
  const amountInput = page.getByRole('spinbutton').first();
  console.log(`\n🔎 [${label}] amount value before PAY NOW: "${await amountInput.inputValue().catch(() => '?')}"`);
  console.log(`🔎 [${label}] PAY NOW enabled: ${await payNow.isEnabled().catch(() => '?')}`);
  const consoleErrors: string[] = [];
  const apiCalls: Promise<string>[] = [];
  const onConsole = (m: any) => { if (m.type() === 'error' || m.type() === 'warning') consoleErrors.push(`${m.type()}: ${m.text()}`.slice(0, 300)); };
  const onPageError = (e: Error) => consoleErrors.push(`pageerror: ${e.message}`.slice(0, 300));
  const onResponse = (r: any) => {
    if (!/staging-api/.test(r.url())) return;
    apiCalls.push(r.text().catch(() => '').then((b: string) => `${r.request().method()} ${r.status()} ${r.url()} -> ${b.slice(0, 300)}`));
  };
  page.on('console', onConsole); page.on('pageerror', onPageError); page.on('response', onResponse);
  await payNow.click();
  const toast = page.locator('#toast-container .toast').first();
  const dropdown = page.locator('kendo-combobox[formcontrolname="paymentMethod"]').first();
  const fieldError = page.locator('.text-danger, .errorMsg, .k-form-error, .error-message, .invalid-feedback').filter({ hasText: /\S/ }).first();
  await toast.or(dropdown).or(fieldError).first().waitFor({ state: 'visible', timeout: executionConfig.rowRetryTimeout }).catch(() => {});
  await page.waitForLoadState('networkidle').catch(() => {});
  page.off('console', onConsole); page.off('pageerror', onPageError); page.off('response', onResponse);
  for (const c of consoleErrors) console.log(`🔎 [${label}] console ${c}`);
  for (const a of await Promise.all(apiCalls)) console.log(`🔎 [${label}] api ${a}`);
  if (!consoleErrors.length) console.log(`🔎 [${label}] console: none`);
  if (!apiCalls.length) console.log(`🔎 [${label}] api: none`);
  console.log(`🔎 [${label}] toast: "${(await toast.innerText().catch(() => '')).trim()}"`);
  console.log(`🔎 [${label}] field error: "${(await fieldError.innerText().catch(() => '')).trim()}"`);
  console.log(`🔎 [${label}] payment method dropdown shown: ${await dropdown.isVisible().catch(() => false)}`);
  console.log(`🔎 [${label}] url: ${page.url()}`);
  const file = `report/screenshots/probe-${label.replace(/\W+/g, '_')}.png`;
  await page.screenshot({ path: file, fullPage: true });
  console.log(`🔎 [${label}] screenshot: ${file}`);
});
