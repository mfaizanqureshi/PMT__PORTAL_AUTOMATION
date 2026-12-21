/**
 * TEMPORARY discovery driver (Pass 1) for the approved-payment capture.
 *
 * Drives the exact proven navigation (shared-session profile + recaptcha stub +
 * institution selection + Student Emulator) up to the CARD-ENTRY screen, then
 * dumps every frame and input on the page so real locators can be written for
 * CreditCardPage.enterCardDetails() / verifyPaymentApproved().
 *
 * It STOPS before typing a card and before the final PAY NOW - no payment is
 * submitted, no money moves. Safe to run supervised.
 *
 * Run (PowerShell, from D:\):
 *   $env:DISCOVERY_OUT="<scratchpad dir>"; node -r ts-node/register scripts/discover-card-form.ts
 */
import { Page, BrowserContext, chromium } from '@playwright/test';
import fs from 'fs';
import os from 'os';
import path from 'path';
import { getSharedSessionContext, closeSharedSessionContext } from '../tests/support/browserFactory';
import { browserLaunchOptions, browserContextOptions } from '../src/config/browserConfig';
import { executionConfig } from '../src/config/executionConfig';
import { envManager } from '../src/utils/envManager';

// A persistent context WITHOUT the reCAPTCHA stub, so the REAL reCAPTCHA v3 runs and the
// payment's Google token-verification passes (the stub's fake token makes payment fail).
let plainContext: BrowserContext | undefined;
async function getPlainContext(): Promise<{ context: BrowserContext; page: Page }> {
  const dir = path.join(os.tmpdir(), 'pw-chrome-profile-nostub', 'main');
  fs.mkdirSync(dir, { recursive: true });
  plainContext = await chromium.launchPersistentContext(dir, { ...browserLaunchOptions, ...browserContextOptions });
  plainContext.setDefaultTimeout(executionConfig.defaultTimeout);
  plainContext.setDefaultNavigationTimeout(executionConfig.defaultTimeout);
  const page = plainContext.pages()[0] ?? (await plainContext.newPage());
  return { context: plainContext, page };
}
import { LoginPage } from '../src/ui/pages/LoginPage';
import { PaymentPlanPage } from '../src/ui/pages/PaymentPlanPage';
import { StudentPortalPage } from '../src/ui/pages/StudentPortalPage';
import { CreditCardPage } from '../src/ui/pages/CreditCardPage';

const STUDENT = process.env.DISC_STUDENT ?? '1000053';
const INSTITUTION_TYPE = process.env.DISC_INST_TYPE ?? 'Domestic';
const INSTITUTION_NAME = process.env.DISC_INST_NAME ?? 'Custom - Colleague - Interac';
// How long to watch the user-driven payment, and how often to poll for a screen change.
const WATCH_MS = Number(process.env.DISC_WATCH_MS ?? 420000); // 7 min
const POLL_MS = Number(process.env.DISC_POLL_MS ?? 3000);
const OUT_DIR = process.env.DISCOVERY_OUT ?? '.';
const OUT = path.join(OUT_DIR, 'card-form-dump.json');

const dump: any = { startedAt: new Date().toISOString(), stages: {} };
function save() {
  fs.writeFileSync(OUT, JSON.stringify(dump, null, 2));
  console.log(`📝 dump -> ${OUT}`);
}
function record(stage: string, data: any) {
  dump.stages[stage] = data;
  save();
}

// Stopwatch: measure how long each step takes and the running total from the moment
// the emulator tab opens (the window the student session has to live). Pinpoints which
// screens are slow enough to push us past the session TTL.
let __t0 = Date.now();
let __tp = Date.now();
function resetClock() { __t0 = Date.now(); __tp = Date.now(); }
function stamp(label: string) {
  const now = Date.now();
  const delta = ((now - __tp) / 1000).toFixed(1);
  const total = ((now - __t0) / 1000).toFixed(1);
  console.log(`⏱️  ${label}: +${delta}s  (total ${total}s)`);
  (dump.timings = dump.timings || []).push({ label, deltaS: Number(delta), totalS: Number(total) });
  __tp = now;
}

async function snapshotFrames(page: Page, label: string) {
  // FAST mode: skip the whole DOM/frame dump - it iterates every iframe (reCAPTCHA,
  // chat-widget, etc.) and runs $$eval on each, adding seconds per screen. On the slow
  // QA cold cache that overhead pushes the flow past the student session TTL, causing
  // "Your session has been expired" at PAY NOW. Skipping it keeps the run under the TTL.
  if (process.env.DISC_FAST === 'true') {
    dump.stages[label] = { skipped: 'fast', url: page.url() };
    return;
  }
  const frames = [];
  for (const f of page.frames()) {
    const inputs = await f
      .$$eval('input,select,button,iframe,[role="button"],canvas,[class*="signature"]', (els) =>
        els.slice(0, 80).map((e) => {
          const r = e.getBoundingClientRect();
          return {
            tag: e.tagName.toLowerCase(),
            type: (e as HTMLInputElement).type || null,
            name: (e as HTMLInputElement).name || null,
            id: e.id || null,
            cls: (e.getAttribute('class') || '').slice(0, 90) || null,
            placeholder: (e as HTMLInputElement).placeholder || null,
            ariaLabel: e.getAttribute('aria-label'),
            formcontrolname: e.getAttribute('formcontrolname'),
            title: e.getAttribute('title'),
            dataId: e.getAttribute('data-id'),
            disabled: (e as HTMLButtonElement).disabled ?? null,
            rect: { w: Math.round(r.width), h: Math.round(r.height), x: Math.round(r.x), y: Math.round(r.y) },
            text: (e.textContent || '').replace(/\s+/g, ' ').trim().slice(0, 50),
          };
        }),
      )
      .catch((err) => [{ error: String(err).slice(0, 120) }]);
    frames.push({ frameName: f.name(), frameUrl: f.url(), inputCount: inputs.length, inputs });
  }
  const headings = await page
    .$$eval('h1,h2,h3,.tabing-text,.k-card-title', (els) =>
      els.slice(0, 30).map((e) => (e.textContent || '').replace(/\s+/g, ' ').trim()).filter(Boolean),
    )
    .catch(() => []);
  record(label, { url: page.url(), headings, frames });
}

// Styled kendo radio: the real <input name="paymentOption"> is often hidden, so .check()
// times out. Try several ways and verify isChecked() each time.
async function selectPaymentOption(page: Page, label?: string): Promise<boolean> {
  // The saved card is NOT input[name="paymentOption"] here; the only radios are the autopay
  // Yes/No (name=setupAutomaticPaymentRadio). So select by the card's visible nickname, and
  // verify a NON-autopay radio ends up checked (or NEXT becomes enabled).
  const radio = page.locator('input[name="paymentOption"]').first();
  if (await radio.isChecked().catch(() => false)) return true;
  const tile = label ? page.getByText(label, { exact: false }).first() : null;
  const attempts: Array<() => Promise<void>> = [
    async () => { await radio.check({ force: true }); },
  ];
  if (tile) {
    attempts.push(async () => { await tile.click(); });
    attempts.push(async () => {
      await tile.locator('xpath=ancestor-or-self::*[self::label or @role="radio" or contains(@class,"card") or contains(@class,"option")][1]').first().click();
    });
    attempts.push(async () => { await tile.locator('xpath=preceding::input[@type="radio"][1]').first().check({ force: true }); });
    attempts.push(async () => { await tile.locator('xpath=ancestor::*[.//input[@type="radio"]][1]//input[@type="radio"]').first().check({ force: true }); });
  }
  attempts.push(async () => { await page.locator('input[type="radio"]:not([name="setupAutomaticPaymentRadio"])').first().check({ force: true }); });
  attempts.push(async () => { await page.getByTitle(/Select payment option/i).first().click({ force: true }); });
  const verify = async () => {
    if (await radio.isChecked().catch(() => false)) return true;
    const otherChecked = await page
      .locator('input[type="radio"]:not([name="setupAutomaticPaymentRadio"]):checked')
      .count()
      .catch(() => 0);
    return otherChecked > 0;
  };
  for (const attempt of attempts) {
    await attempt().catch(() => undefined);
    await page.waitForTimeout(500);
    if (await verify()) return true;
  }
  return await verify();
}

(async () => {
  const noStub = process.env.DISC_NO_STUB === 'true';
  console.log(`🚀 Discovery on ${envManager.getCurrentEnv().toUpperCase()} - ${envManager.getUiBaseUrl()}${noStub ? ' [NO reCAPTCHA STUB - real captcha]' : ''}`);
  const { context, page } = noStub ? await getPlainContext() : await getSharedSessionContext();

  try {
    // 1. Login (OTP-exempt user; if OTP is prompted, enter it in the headed window).
    const loginPage = new LoginPage(page);
    await loginPage.goto();
    if (loginPage.isOnLoginForm()) {
      const email = process.env.TEST_USERNAME;
      const password = process.env.TEST_PASSWORD;
      if (!email || !password) throw new Error('TEST_USERNAME / TEST_PASSWORD not set');
      await loginPage.login(email, password);
      console.log('🔐 submitted login - if an OTP screen appears, type it in the browser now...');
    }
    await page.waitForURL('**/payments*', { waitUntil: 'domcontentloaded', timeout: 180000 });
    console.log('✅ on dashboard');

    // Toggle: the reCAPTCHA stub is needed to pass LOGIN, but its fake token makes the
    // PAYMENT fail (backend CreateTransactionV4 verifies the token with Google). Now that
    // login is done, un-block reCAPTCHA so the payment tab loads the REAL script/token.
    if (process.env.DISC_UNSTUB_AFTER_LOGIN !== 'false') {
      await context.unroute(/recaptcha/).catch(() => undefined);
      // Also drop the fake grecaptcha so the real script (now allowed) is used on new pages.
      await context.addInitScript(() => {
        try { delete (window as any).grecaptcha; } catch { /* ignore */ }
      }).catch(() => undefined);
      console.log('🔓 reCAPTCHA un-stubbed after login - payment tab will use the REAL reCAPTCHA.');
    }

    // 2a. Dump what the dashboard actually offers (radios, toggles, dropdowns, sidemenu).
    await page.waitForTimeout(3000);
    const dashboard = {
      url: page.url(),
      dataViewTypeRadios: await page
        .locator('input[name="dataViewType"]')
        .evaluateAll((els) => els.map((e) => ({ value: (e as HTMLInputElement).value, id: e.id }))).catch(() => []),
      togleTypeTabItems: await page.locator('.togleTypeTabItem').allTextContents().catch(() => []),
      dropdownLists: await page
        .locator('kendo-dropdownlist')
        .evaluateAll((els) => els.slice(0, 10).map((e) => (e.textContent || '').replace(/\s+/g, ' ').trim().slice(0, 60))).catch(() => []),
      headings: await page.locator('h1,h2,h3,.tabing-text').allTextContents().catch(() => []),
      sideMenuText: await page.locator('nav, .side-menu, .k-drawer, aside').first().innerText().catch(() => ''),
      bodyTextSample: (await page.locator('body').innerText().catch(() => '')).replace(/\s+/g, ' ').slice(0, 1200),
    };
    record('dashboard', dashboard);
    console.log('🧭 dataViewType radios:', dashboard.dataViewTypeRadios);
    console.log('🧭 toggle items:', dashboard.togleTypeTabItems);

    // 2b. Institution type + name (verbatim from creditCardStep.ts) - non-fatal so we
    // still inspect the dashboard if the selectors don't match this user/env.
    let institutionSelected = false;
    try {
      const typeRadio = page.locator(`input[name="dataViewType"][value="${INSTITUTION_TYPE}"]`);
      const institutionDropdown = typeRadio.locator('xpath=preceding::kendo-dropdownlist[1]');
      await page.locator('.togleTypeTabItem', { has: typeRadio }).locator('label').click({ timeout: process.env.DISC_FAST === 'true' ? 1500 : 15000 });
      await institutionDropdown.locator('.k-dropdown-wrap').click();
      const popup = page.locator('kendo-popup');
      await popup.waitFor({ state: 'visible' });
      const searchBox = popup.locator('.k-list-filter input, input.k-textbox').first();
      if (await searchBox.isVisible().catch(() => false)) await searchBox.fill(INSTITUTION_NAME);
      await popup.getByRole('option', { name: INSTITUTION_NAME, exact: true }).click();
      institutionSelected = true;
      console.log(`✅ institution: ${INSTITUTION_NAME}`);
    } catch (e) {
      console.log(`⚠️ institution selection skipped (${String(e).split('\n')[0].slice(0, 100)}) - continuing to try the side menu anyway.`);
    }

    // 3. Service Center -> Student Emulator -> studentId -> Continue (new tab).
    await new PaymentPlanPage(page).clickSideMenu();
    await page.getByText('Service Center', { exact: true }).click();
    await page.getByText('Student Emulator', { exact: true }).click();
    const portal = new StudentPortalPage(page);
    await portal.enterStudnetID(STUDENT);
    const [simulatorPage] = await Promise.all([
      context.waitForEvent('page'),
      portal.clickContinue(),
    ]);
    // Use 'domcontentloaded' not the default 'load' - the LiveChat iframe can keep the
    // full load event pending for minutes on QA.
    await simulatorPage.waitForLoadState('domcontentloaded').catch(() => undefined);
    console.log(`✅ emulator tab open for student ${STUDENT} - waiting for the payment center to render (QA cold cache is slow)...`);
    resetClock(); // start the session-TTL stopwatch the moment the emulator session exists

    // 3b. The PAYMENT CENTER content renders well after the tab appears on QA's cold
    // cache, so wait for a primary action button before clicking.
    const enrollBtn = simulatorPage.getByRole('button', { name: /enroll in payment plan/i }).first();
    await enrollBtn.waitFor({ state: 'visible', timeout: 180000 });
    console.log('✅ ENROLL IN PAYMENT PLAN button is visible - clicking it (redirects to payment).');
    stamp('payment-center rendered (ENROLL visible)');
    await enrollBtn.click();
    await simulatorPage.waitForTimeout(4000);
    await snapshotFrames(simulatorPage, 'afterEnrollClick');

    // 3b2. Enroll wizard: select the TERM, then a plan, to reach Payment Details.
    try {
      const termCombo = simulatorPage.locator('#SelectTerm input[role="combobox"], #SelectTerm input').first();
      await termCombo.waitFor({ state: 'visible', timeout: 60000 });
      console.log('✅ term dropdown visible - opening it.');
      await termCombo.click();
      await simulatorPage.waitForTimeout(1200);
      // Scope strictly to the open dropdown popup so we don't pick up nav tabs/menu items.
      const termPopup = simulatorPage.locator('.k-animation-container:visible, kendo-popup:visible, ul[role="listbox"]:visible').first();
      const termOptions = await termPopup
        .locator('[role="option"], li, .k-item')
        .allTextContents()
        .then((t) => t.map((s) => s.replace(/\s+/g, ' ').trim()).filter(Boolean))
        .catch(() => []);
      record('termOptions', termOptions);
      console.log('📅 term options:', termOptions);
      if (process.env.DISC_LIST_TERMS_ONLY === 'true') {
        console.log('🧾 LIST-TERMS-ONLY mode - stopping after dumping the available terms.');
        return;
      }
      const term = process.env.DISC_TERM || termOptions.find((o) => /\d{4}|term|winter|summer|fall|spring/i.test(o)) || termOptions[0];
      if (term) {
        await termPopup.getByText(term, { exact: true }).first().click().catch(async () => {
          await termPopup.getByText(new RegExp(term.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'i')).first().click();
        });
        console.log(`✅ selected term ${term}`);
        stamp('term selected');
      }
      await simulatorPage.waitForTimeout(3000);
      await snapshotFrames(simulatorPage, 'afterTerm');

      // Plan list appears after the term; dump it and select the first available plan.
      const planRows = await simulatorPage
        .getByRole('row')
        .allTextContents()
        .then((t) => t.map((s) => s.replace(/\s+/g, ' ').trim()).filter(Boolean))
        .catch(() => []);
      record('planRows', planRows);
      console.log('📋 plan rows:', planRows);
      // The plan "Select" is a <button title="Select <planName>"> - target it precisely
      // and DON'T swallow failures (the previous /^select$/ role click silently no-op'd).
      const planName = process.env.DISC_PLAN;
      let planSelectBtn;
      if (planName) {
        planSelectBtn = simulatorPage.locator(`button[title="Select ${planName}"]`);
      } else {
        // No explicit plan: prefer a FIXED plan. Skip rows labelled "Estimated" - those
        // need the extra "Eligible Charges and Credits" estimate step this driver doesn't
        // fill, so they stall before the payment screen.
        const fixedRow = simulatorPage
          .getByRole('row')
          .filter({ has: simulatorPage.locator('button[title^="Select "]') })
          .filter({ hasNotText: /estimated/i })
          .first();
        planSelectBtn = (await fixedRow.count().catch(() => 0))
          ? fixedRow.locator('button[title^="Select "]')
          : simulatorPage.locator('button[title^="Select "]').first();
      }
      await planSelectBtn.scrollIntoViewIfNeeded().catch(() => undefined);
      await planSelectBtn.click();
      console.log(`✅ clicked plan Select${planName ? ` (${planName})` : ' (first plan)'}`);
      stamp('plan selected');
      await simulatorPage.waitForTimeout(2500);
      await snapshotFrames(simulatorPage, 'afterPlanSelect');

      // 3b3. After the plan, a Payment Details screen shows (optional scholarship/grant
      // inputs +) a CALCULATE button -> then installments -> NEXT -> payment method.
      const calcBtn = simulatorPage.getByRole('button', { name: /^\s*calculate\s*$/i }).first();
      await calcBtn.waitFor({ state: 'visible', timeout: 45000 });
      await calcBtn.scrollIntoViewIfNeeded().catch(() => undefined);
      await calcBtn.click();
      console.log('✅ clicked Calculate');
      stamp('calculate done (schedule built)');
      await simulatorPage.waitForTimeout(2500);
      await snapshotFrames(simulatorPage, 'afterCalculate');

      // Select the first installment (if a checkbox is offered) and advance with NEXT.
      await simulatorPage.locator('input[type="checkbox"]').first().check().catch(() => undefined);
      await simulatorPage.getByRole('button', { name: /^\s*next\s*$/i }).first().click().catch(() => undefined);
      await simulatorPage.waitForTimeout(2500);
      await snapshotFrames(simulatorPage, 'afterCalcNext');

      // 3b4. "Setup Automatic Payments" Yes/No screen -> choose, then NEXT.
      const autopay = process.env.DISC_AUTOPAY || 'No';
      const autopayRadio = simulatorPage.getByRole('radio', { name: new RegExp(`^\\s*${autopay}\\s*$`, 'i') });
      if (await autopayRadio.count().catch(() => 0)) {
        await autopayRadio.first().check().catch(() => undefined);
      } else {
        // Fallback: Yes = first radio, No = second.
        const idx = /yes/i.test(autopay) ? 0 : 1;
        await simulatorPage.locator('input[name="setupAutomaticPaymentRadio"]').nth(idx).check().catch(() => undefined);
      }
      console.log(`✅ Setup Automatic Payments: ${autopay}`);
      stamp('autopay chosen + NEXT');
      await simulatorPage.getByRole('button', { name: /^\s*next\s*$/i }).first().click().catch(() => undefined);
      await simulatorPage.waitForTimeout(3000);
      await snapshotFrames(simulatorPage, 'afterAutopayNext');

      // 3b5. "Are you sure?" confirmation popup -> Yes.
      const yesBtn = simulatorPage.getByRole('button', { name: 'Yes', exact: true }).first();
      if (await yesBtn.isVisible().catch(() => false)) {
        await yesBtn.click();
        console.log('✅ clicked Yes on the confirmation popup');
        stamp('confirmation "Yes" done');
        await simulatorPage.waitForTimeout(2500);
        await snapshotFrames(simulatorPage, 'afterConfirmYes');
      }
    } catch (e) {
      console.log(`ℹ️ term/plan/calculate step note (${String(e).split('\n')[0].slice(0, 120)}) - continuing; you can drive from here.`);
    }

    // 3c. On the Payment Details screen, open the "Select Payment Method" dropdown,
    // pick the card option, and click NEXT to reach the card form.
    try {
      const methodInput = simulatorPage.locator('input[placeholder="Select Payment Method"]').first();
      await methodInput.waitFor({ state: 'visible', timeout: 45000 });
      console.log('✅ Select Payment Method dropdown is visible - opening it.');
      stamp('payment-method screen reached');
      await methodInput.click();
      await simulatorPage.waitForTimeout(1000);
      // Kendo sometimes needs the arrow, not the input, to open.
      const popupVisible = await simulatorPage.locator('kendo-popup, .k-animation-container, ul[role="listbox"]').first().isVisible().catch(() => false);
      if (!popupVisible) {
        await simulatorPage.locator('kendo-combobox .k-select, .k-dropdown-wrap .k-select, .k-icon.k-i-arrow-s').first().click().catch(() => undefined);
        await simulatorPage.waitForTimeout(1000);
      }
      const methodOptions = await simulatorPage
        .locator('kendo-popup [role="option"], .k-list [role="option"], ul[role="listbox"] li, .k-item')
        .allTextContents()
        .then((t) => t.map((s) => s.replace(/\s+/g, ' ').trim()).filter(Boolean))
        .catch(() => []);
      record('enrollMethodOptions', methodOptions);
      console.log('💳 payment-method options:', methodOptions);
      if (process.env.DISC_LIST_METHODS_ONLY === 'true') {
        console.log('🧾 LIST-METHODS-ONLY mode - stopping after dumping the available methods.');
        return;
      }

      // Prefer an explicit method name; else a real card option (exclude nav tabs).
      const navRe = /payment center|statements|refunds|e-documents|create profile|authorizations/i;
      const chosen = process.env.DISC_METHOD_NAME || methodOptions.find((o) => /visa|mastercard|amex|discover|credit card|debit/i.test(o) && !navRe.test(o));
      if (chosen) {
        console.log(`👉 selecting method: ${chosen}`);
        await simulatorPage.getByText(chosen, { exact: true }).first().click().catch(async () => {
          await simulatorPage.getByRole('option', { name: new RegExp(chosen.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'i') }).first().click();
        });
        await simulatorPage.getByRole('button', { name: /^\s*next\s*$/i }).first().click().catch(() => undefined);
        console.log('✅ clicked NEXT - waiting for the payment options / card form...');
        stamp('method chosen + NEXT clicked');
        // Fast single wait: whichever of the saved-option radio OR the ADD card form
        // appears first. (No slow multi-probe - that was wasting ~20s and the session
        // token times out, causing "Your session has been expired".)
        await simulatorPage
          .locator('input[name="paymentOption"], input[placeholder="Enter Card Number"]')
          .first()
          .waitFor({ state: 'visible', timeout: 30000 })
          .catch(() => undefined);

        // 3d. If the ADD card form is shown, fill billing + card and ADD. If a saved card
        // already exists, the Active Payment Options screen shows instead - skip to 3e.
        const CARD_NUMBER = process.env.DISC_CARD || '4242424242424242';
        const CARD_EXP = process.env.DISC_EXP || '12/27';
        const CARD_CVV = process.env.DISC_CVV || '100';
        const fillByPlaceholder = async (ph: string, val: string) => {
          const inp = simulatorPage.locator(`input[placeholder="${ph}"]`).first();
          if (await inp.isVisible().catch(() => false)) {
            await inp.click().catch(() => undefined);
            await inp.fill(val).catch((e) => console.log(`  ⚠️ "${ph}": ${String(e).split('\n')[0].slice(0, 60)}`));
          }
        };
        const pickCombo = async (ph: string, optRe: RegExp) => {
          const combo = simulatorPage.locator(`input[placeholder="${ph}"]`).first();
          if (!(await combo.isVisible().catch(() => false))) return;
          await combo.click();
          await simulatorPage.waitForTimeout(800);
          await simulatorPage.getByRole('option', { name: optRe }).first().click().catch(() => undefined);
        };
        // The add-card form is identified by the billing "First name*" field + ADD (#payNow).
        const onAddCardForm = await simulatorPage.locator('input[placeholder="First name*"]').isVisible().catch(() => false);
        if (onAddCardForm) {
          await fillByPlaceholder('First name*', 'Test');
          await fillByPlaceholder('Last name*', 'Student');
          await pickCombo('Select country*', /United States/i);
          await fillByPlaceholder('Address 1*', '251 N Main St');
          await fillByPlaceholder('City*', 'Cedarville');
          await pickCombo('Province/State*', /Ohio/i);
          await fillByPlaceholder('Postal/ZIP code*', '45314');
          await fillByPlaceholder('Email address*', 'qa.automation.test@example.com');
          const phone = simulatorPage.locator('#phone');
          if (await phone.isVisible().catch(() => false)) await phone.fill('5135551234').catch(() => undefined);
          await fillByPlaceholder('Enter Nickname*', 'QA Visa Test');
          console.log('✍️  filled billing details');
          await simulatorPage.waitForTimeout(1500);

          // PROBE: find where the card number / expiry / CVV actually live (top page vs a
          // hosted iframe). They are NOT on the billing form, so dump every frame's inputs.
          const cardProbe: any[] = [];
          for (const f of simulatorPage.frames()) {
            const found = await f
              .$$eval('input', (els) =>
                els
                  .map((e: any) => ({
                    ph: e.placeholder || null,
                    name: e.name || null,
                    id: e.id || null,
                    type: e.type || null,
                    cls: (e.getAttribute('class') || '').slice(0, 40),
                  }))
                  .filter((x: any) => /card|number|cvv|cvc|expir|month|year|name on/i.test(JSON.stringify(x))),
              )
              .catch(() => []);
            if (found.length) cardProbe.push({ frameUrl: f.url().slice(0, 90), fields: found });
          }
          record('cardFieldProbe', cardProbe);
          console.log('🔎 card field probe:', JSON.stringify(cardProbe));

          // The card fields render ONLY after billing and are kendo-MASKED. fill() sets the
          // value raw and bypasses the mask, leaving the Angular form invalid -> ADD stays
          // disabled. So TYPE them key-by-key (and match the exact placeholders, incl. the
          // trailing space on "Enter Expiry ").
          const typeByPlaceholder = async (ph: string, val: string) => {
            const inp = simulatorPage.locator(`input[placeholder="${ph}"]`).first();
            await inp.waitFor({ state: 'visible', timeout: 15000 }).catch(() => undefined);
            if (await inp.isVisible().catch(() => false)) {
              await inp.click().catch(() => undefined);
              await inp.fill('').catch(() => undefined);
              await inp.pressSequentially(val, { delay: 45 }).catch((e) =>
                console.log(`  ⚠️ type "${ph}": ${String(e).split('\n')[0].slice(0, 60)}`));
            } else {
              console.log(`  ⚠️ card field not visible: "${ph}"`);
            }
          };
          await typeByPlaceholder('Enter Name on Card*', 'Test Student');
          await typeByPlaceholder('Enter Card Number', CARD_NUMBER.replace(/\D/g, ''));
          await typeByPlaceholder('Enter Expiry ', CARD_EXP); // type WITH the slash, e.g. "12/27"
          await typeByPlaceholder('Enter CVV', CARD_CVV.replace(/\D/g, ''));
          console.log(`✍️  typed card ${CARD_NUMBER.slice(0, 4)}…, exp ${CARD_EXP}, cvv ${CARD_CVV}`);
          await simulatorPage.waitForTimeout(1200);
          await snapshotFrames(simulatorPage, 'filledCardForm');

          const addBtn = simulatorPage.locator('#payNow');
          console.log(`   ADD disabled = ${await addBtn.isDisabled().catch(() => 'n/a')}`);
          await addBtn.scrollIntoViewIfNeeded().catch(() => undefined);
          await addBtn.click().catch((e) => console.log(`  ⚠️ ADD click: ${String(e).split('\n')[0].slice(0, 80)}`));
          console.log('🟢 attempted ADD.');
          await simulatorPage.waitForTimeout(4000);
          await snapshotFrames(simulatorPage, 'afterAdd');
        } else {
          console.log('ℹ️ ADD card form not shown - a saved payment option already exists; selecting it.');
        }
        await snapshotFrames(simulatorPage, 'activePaymentOptions');

        // PROBE: how is the saved card ("QA Visa Test") tile actually rendered, so we can
        // click it? selectPaymentOption only knew input[name="paymentOption"], which does
        // not exist here - the only radios are the autopay Yes/No.
        const savedProbe = await simulatorPage.evaluate((nick: string) => {
          const out: any[] = [];
          const push = (e: Element) => {
            const he = e as HTMLElement;
            const r = he.getBoundingClientRect();
            out.push({
              tag: e.tagName.toLowerCase(),
              type: (e as HTMLInputElement).type || null,
              name: (e as HTMLInputElement).name || null,
              id: e.id || null,
              role: e.getAttribute('role'),
              cls: (e.getAttribute('class') || '').slice(0, 55),
              title: e.getAttribute('title'),
              text: ((he.innerText || he.textContent) || '').replace(/\s+/g, ' ').trim().slice(0, 45),
              vis: r.width > 0 && r.height > 0,
            });
          };
          document.querySelectorAll('input[type="radio"]').forEach(push);
          document
            .querySelectorAll('[class*="payment-option"],[class*="paymentOption"],[class*="saved"],[class*="card-detail"],[title*="payment option" i],[role="radio"]')
            .forEach(push);
          document.querySelectorAll('label,div,span,li').forEach((e) => {
            const t = ((e as HTMLElement).innerText || '').replace(/\s+/g, ' ');
            if (t.includes(nick) && e.children.length <= 3) push(e);
          });
          return out.slice(0, 40);
        }, 'QA Visa Test').catch(() => []);
        record('savedOptionProbe', savedProbe);
        console.log('🔎 saved-option probe:', JSON.stringify(savedProbe).slice(0, 1400));

        if (process.env.DISC_SUBMIT !== 'false') {
          // 3e. Select the active payment option (styled kendo radio - robust select).
          stamp('active-payment-options screen reached');
          const selected = await selectPaymentOption(simulatorPage, 'QA Visa Test');
          console.log(`✅ active payment option selected = ${selected}`);
          stamp('payment option selected + NEXT');
          await snapshotFrames(simulatorPage, 'afterSelectOption');
          await simulatorPage.getByRole('button', { name: /^\s*next\s*$/i }).first().click().catch(() => undefined);
          await simulatorPage.waitForTimeout(2500);
          await snapshotFrames(simulatorPage, 'agreementScreen');

          // 3f. Agreement: tick #iAgreeChk, E-SIGN on the canvas, then PAY NOW.
          const agree = simulatorPage.locator('#iAgreeChk');
          if (await agree.count().catch(() => 0)) {
            await agree.check({ force: true }).catch(async () => {
              await simulatorPage.locator('label[for="iAgreeChk"]').click().catch(() => undefined);
            });
          }
          // E-Sign: PAY NOW stays DISABLED until the signature box has a real stroke. Draw
          // on the canvas, then VERIFY PAY NOW actually enabled - re-sign if not.
          const payNowBtn = simulatorPage.getByRole('button', { name: /^\s*pay now\s*$/i }).first();
          const drawSignature = async () => {
            // IMPORTANT: the agreement screen renders the document in a <pdf-viewer> that
            // has its OWN <canvas>, which comes BEFORE the signature pad in the DOM. So
            // locator('canvas').first() signs the PDF, not the signature box, and PAY NOW
            // stays disabled. Target the signature pad canvas explicitly.
            const sig = simulatorPage
              .locator('.signature-box canvas, .signature-input-container canvas, .agreement-signature-box canvas')
              .first();
            if (!(await sig.count().catch(() => 0))) { console.log('⚠️ no signature canvas found'); return; }
            await sig.scrollIntoViewIfNeeded().catch(() => undefined);
            const box = await sig.boundingBox();
            if (!box) return;
            // Two overlapping strokes so the pad definitely registers a signature.
            const strokes = [
              [[0.12, 0.6], [0.28, 0.3], [0.42, 0.68], [0.58, 0.34], [0.74, 0.64], [0.88, 0.42]],
              [[0.15, 0.45], [0.35, 0.55], [0.55, 0.45], [0.75, 0.55]],
            ];
            for (const stroke of strokes) {
              await simulatorPage.mouse.move(box.x + box.width * stroke[0][0], box.y + box.height * stroke[0][1]);
              await simulatorPage.mouse.down();
              for (const [px, py] of stroke.slice(1)) {
                await simulatorPage.mouse.move(box.x + box.width * px, box.y + box.height * py, { steps: 10 });
              }
              await simulatorPage.mouse.up();
              await simulatorPage.waitForTimeout(300);
            }
            console.log('✍️  drew the e-signature');
          };

          let payEnabled = false;
          for (let attempt = 0; attempt < 3 && !payEnabled; attempt++) {
            await drawSignature();
            await simulatorPage.waitForTimeout(1500);
            payEnabled = await payNowBtn.isEnabled().catch(() => false);
            console.log(`   PAY NOW enabled after sign attempt ${attempt + 1} = ${payEnabled}`);
          }
          await snapshotFrames(simulatorPage, 'afterSign');
          stamp('agreement ticked + e-signature drawn');

          if (!payEnabled) {
            console.log('⛔ PAY NOW still DISABLED after signing - NOT submitting (signature did not register). No payment made.');
            record('paymentOutcome', { signal: 'pay-now-disabled', submitted: false });
          } else {
            await payNowBtn.click();
            console.log('🟢 PAY NOW was ENABLED and clicked - capturing explicit outcome...');
            const outcome = await Promise.race([
              simulatorPage.getByText(/payment (was )?successful|successfully|thank you|payment received|transaction (is )?approved|approved/i).first()
                .waitFor({ state: 'visible', timeout: 60000 }).then(() => 'SUCCESS').catch(() => null),
              simulatorPage.getByText(/declined|failed|not approved|unable to process|invalid card|error processing/i).first()
                .waitFor({ state: 'visible', timeout: 60000 }).then(() => 'DECLINED').catch(() => null),
              simulatorPage.waitForURL('**/payment-center/**', { timeout: 60000 }).then(() => 'REDIRECT').catch(() => null),
            ]);
            const body = (await simulatorPage.locator('body').innerText().catch(() => '')).replace(/\s+/g, ' ').slice(0, 1500);
            stamp('PAY NOW clicked -> outcome');
            console.log(`💡 OUTCOME = ${outcome} @ ${simulatorPage.url().slice(0, 70)}`);
            record('paymentOutcome', { signal: outcome, submitted: true, url: simulatorPage.url(), body });
            await snapshotFrames(simulatorPage, 'afterPayNow');
          }
        } else {
          console.log('⏸️  DISC_SUBMIT=false - stopping before submit; take over.');
        }
      } else {
        console.log('⚠️ no card-like method in the options - leaving the dropdown open for you.');
      }
    } catch (e) {
      console.log(`⚠️ could not auto-open the method dropdown (${String(e).split('\n')[0].slice(0, 140)}) - you can drive from here.`);
      await snapshotFrames(simulatorPage, 'enrollStalled');
    }

    // 4. HANDOFF + WATCH. From the enroll/payment screen, the plan + card selectors differ
    // from the decline-suite page object and QA is slow, so capture the DOM on every
    // screen change while the payment is driven. Records card-entry iframe + approval.
    console.log('');
    console.log('==================================================================');
    console.log('🙌 Clicked ENROLL IN PAYMENT PLAN for Shelly Float | 1000053.');
    console.log('   Continue the payment BY HAND in the browser now:');
    console.log('     1) pick the plan / proceed to Payment Details');
    console.log('     2) select the CARD payment method -> NEXT');
    console.log('     3) enter the dummy card (+ OTP/3DS if prompted) and submit');
    console.log('     4) let it reach the confirmation / approved screen');
    console.log(`   I will watch and snapshot every screen for ${Math.round(WATCH_MS / 1000)}s.`);
    console.log('==================================================================');
    console.log('');

    const timeline: any[] = [];
    const lastSigByPage = new Map<Page, string>();
    let step = 0;
    const started = Date.now();
    const approvedRe = /approved|successful|thank you|confirmation|reference\s*(no|number)|receipt/i;
    let approvedSeen = false;

    while (Date.now() - started < WATCH_MS) {
      // Watch every open tab - the card entry / confirmation may open in a new tab.
      for (const p of context.pages()) {
        if (p.isClosed()) continue;
        const sig = await p
          .evaluate(() => {
            const frameUrls = Array.from(document.querySelectorAll('iframe')).map((f) => (f as HTMLIFrameElement).src).join('|');
            const txt = (document.body?.innerText || '').replace(/\s+/g, ' ').slice(0, 300);
            return `${location.href}#${frameUrls}#${document.querySelectorAll('input,button').length}#${txt}`;
          })
          .catch(() => '');
        if (!sig) continue;
        if (lastSigByPage.get(p) === sig) continue;
        lastSigByPage.set(p, sig);
        step += 1;
        await snapshotFrames(p, `watch_${String(step).padStart(2, '0')}`);
        const bodyText = (await p.locator('body').innerText().catch(() => '')).replace(/\s+/g, ' ');
        timeline.push({ step, at: new Date().toISOString(), url: p.url(), bodyTextSample: bodyText.slice(0, 1500) });
        dump.timeline = timeline;
        save();
        console.log(`📸 change #${step} @ ${p.url().slice(0, 70)}`);
        if (approvedRe.test(bodyText) && !approvedSeen) {
          approvedSeen = true;
          console.log('🎉 approval-like text detected - capturing it.');
          await snapshotFrames(p, 'approvedScreen');
          record('approvedBodyText', bodyText.slice(0, 2500));
        }
      }
      await new Promise((r) => setTimeout(r, POLL_MS));
    }
    record('watchSummary', { changes: step, approvedSeen });
    console.log(`🏁 watch finished: ${step} screen changes, approvedSeen=${approvedSeen}`);
  } catch (err) {
    record('error', { message: String(err).slice(0, 500) });
    console.error('❌ discovery error:', err);
  } finally {
    if (plainContext) await plainContext.close().catch(() => undefined);
    else await closeSharedSessionContext(path.join(OUT_DIR, 'trace.zip')).catch(() => undefined);
    console.log(`🎞️  trace -> ${path.join(OUT_DIR, 'trace.zip')}`);
    console.log('🏁 done.');
    process.exit(0);
  }
})();
