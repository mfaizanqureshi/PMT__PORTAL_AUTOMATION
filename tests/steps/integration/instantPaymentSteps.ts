import { Given, When, Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { request, APIRequestContext } from '@playwright/test';
import { randomUUID } from 'crypto';
import fs from 'fs';
import path from 'path';
import { CustomWorld } from '../../support/world';
import { InstantPaymentPage } from '../../../src/ui/pages/InstantPaymentPage';
import fixture from '../../../src/fixtures/instantPayment.json';

const BASE_URL = fixture.baseUrl;

function getInstantPaymentPage(world: CustomWorld): InstantPaymentPage {
  return new InstantPaymentPage(world.page!);
}

// Hits the signature API for a given payload and returns the auth headers it mints.
async function requestSignature(ctx: APIRequestContext, payload: object) {
  const response = await ctx.fetch(`${BASE_URL}${fixture.signatureEndpoint}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    data: payload,
  });
  const body = await response.json();
  expect(response.status(), `Signature API failed: ${JSON.stringify(body)}`).toBe(200);
  // "signature" already holds the full "V2-HMAC-SHA256, Signature: ..." string.
  return { signature: body.signature as string, xLogin: body.x_LOGIN as string, xDate: body.x_DATE as string };
}

// Hits the transaction API with the signed headers and returns the response + payment link.
async function createTransaction(ctx: APIRequestContext, payload: object, sig: { signature: string; xLogin: string; xDate: string }) {
  const response = await ctx.fetch(`${BASE_URL}${fixture.transactionEndpoint}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'AUTHORIZATION': sig.signature,
      'X_LOGIN': sig.xLogin,
      'X_TRANS_KEY': fixture.xTransKey,
      'X_DATE': sig.xDate,
    },
    data: payload,
  });
  const body = await response.json();
  return { response, body, link: body.data?.url as string | undefined };
}

// Step 1 — Hit the signature API and capture x_DATE, x_LOGIN, signature
Given('I generate a signature for the instant payment API', async function (this: CustomWorld) {
  const ctx = await request.newContext();
  try {
    const sig = await requestSignature(ctx, fixture.payload);
    this.setTestData('signature', sig.signature);
    this.setTestData('xLogin', sig.xLogin);
    this.setTestData('xDate', sig.xDate);
    console.log(`Signature generated (x_LOGIN=${sig.xLogin}, x_DATE=${sig.xDate})`);
  } finally {
    await ctx.dispose();
  }
});

// Step 2 — Hit the transaction API with the signature headers; capture the payment link
When('I create an instant payment transaction', async function (this: CustomWorld) {
  const sig = {
    signature: this.getTestData('signature'),
    xLogin: this.getTestData('xLogin'),
    xDate: this.getTestData('xDate'),
  };
  expect(sig.signature, 'Signature must be available from the previous step').toBeTruthy();

  const ctx = await request.newContext();
  try {
    const { response, body, link } = await createTransaction(ctx, fixture.payload, sig);
    this.apiResponse = response;
    this.apiResponseBody = body;
    console.log(`Transaction API status: ${response.status()}`);
    console.log(`Transaction response: ${JSON.stringify(body)}`);
    this.setTestData('paymentLink', link);
  } finally {
    await ctx.dispose();
  }
});

// Incremental run — create N transactions for a given institute ref, each with a fresh
// OrderId. Signs and submits each one; asserts every one returns 200 with a payment link.
When(
  'I create {int} instant payment transactions with institute ref {string}',
  async function (this: CustomWorld, count: number, externalInstituteRef: string) {
    const ctx = await request.newContext();
    try {
      for (let i = 1; i <= count; i++) {
        const payload = { ...fixture.payload, ExternalInstituteRef: externalInstituteRef, OrderId: randomUUID() };

        const sig = await requestSignature(ctx, payload);
        const { response, body, link } = await createTransaction(ctx, payload, sig);

        expect(response.status(), `Transaction ${i} for ${externalInstituteRef} failed: ${JSON.stringify(body)}`).toBe(200);
        expect(link, `Transaction ${i} for ${externalInstituteRef} returned no link`).toBeTruthy();

        // The transaction id is the dataPostGuid carried in the generated payment link.
        const transactionId = new URL(link!).searchParams.get('dataPostGuid') ?? '';
        console.log(`[${externalInstituteRef}] #${i}/${count} status=${response.status()} orderId=${payload.OrderId} txnId=${transactionId}`);

        this.instantTransactions.push({ externalInstituteRef, orderId: payload.OrderId, transactionId, link: link! });
      }
    } finally {
      await ctx.dispose();
    }
  }
);

// Builds a map of institute ref -> list of transaction ids, logs it, and writes it to
// test-data/instantTransactions.json for the next steps / inspection.
Then('I build the transaction ID map by institute', function (this: CustomWorld) {
  expect(this.instantTransactions.length, 'No transactions were created').toBeGreaterThan(0);

  const map: Record<string, string[]> = {};
  for (const txn of this.instantTransactions) {
    (map[txn.externalInstituteRef] ??= []).push(txn.transactionId);
  }

  const outDir = path.join(process.cwd(), 'test-data');
  fs.mkdirSync(outDir, { recursive: true });
  const outPath = path.join(outDir, 'instantTransactions.json');
  fs.writeFileSync(outPath, JSON.stringify(map, null, 2));

  console.log('Transaction ID map by institute:');
  console.log(JSON.stringify(map, null, 2));
  console.log(`Saved to ${outPath}`);

  this.setTestData('instantTransactionMap', map);
});

// Step 3 — Open the generated payment link in the browser
When('I open the generated payment link in the browser', async function (this: CustomWorld) {
  const link = this.getTestData('paymentLink');
  expect(link, 'Transaction response must contain a payment link').toBeTruthy();

  console.log(`Opening payment link: ${link}`);
  await this.page!.goto(link, { waitUntil: 'load' });
  // Wait for the page to fully settle (Angular + Paysafe hosted fields) before filling.
  await this.page!.waitForLoadState('networkidle');
  await this.page!.getByRole('button', { name: 'Pay Now' }).waitFor({ state: 'visible' });
});

// Step 4 — Select the payment method and add the card details
When('I add the card payment method', async function (this: CustomWorld) {
  const page = getInstantPaymentPage(this);
  const card = fixture.card;

  await page.selectPaymentMethod(card.method);
  await page.fillCardDetails(card.name, card.number, card.expiry, card.cvv);
});

// Step 5 — Fill the required payer details (and country)
When('I fill the payer details', async function (this: CustomWorld) {
  const page = getInstantPaymentPage(this);
  const p = fixture.payload;

  await page.selectCountry(p.payerCountry);
  await page.fillPayerDetails({
    firstName: p.PayerFirstName,
    lastName: p.PayerLastName,
    email: p.PayerEmail,
    phone: p.PayerTelephoneNumber,
    address: p.PayerAddress1,
    postal: p.PayerPostal,
    state: p.PayerState,
  });
});

// Step 6 — Submit the payment
When('I click on the Pay Now button', async function (this: CustomWorld) {
  await getInstantPaymentPage(this).clickPayNow();
});

// Step 7 — Confirm on the popup
When('I click on the Confirm button in the popup', async function (this: CustomWorld) {
  await getInstantPaymentPage(this).confirmPayment();
});

// Reads the REFERENCE ID off the receipt page and records it against the last transaction.
Then('I capture the reference ID from the receipt', async function (this: CustomWorld) {
  const referenceId = await getInstantPaymentPage(this).getReferenceId();
  console.log(`Reference ID: ${referenceId}`);
  this.setTestData('referenceId', referenceId);
  const last = this.instantTransactions[this.instantTransactions.length - 1];
  if (last) {
    last.referenceId = referenceId;
  }
});

// Full incremental run: for a given institute ref, create + pay + confirm N transactions
// end to end, capturing each receipt's REFERENCE ID. ~30-60s per payment, so the step
// gets a generous timeout.
When(
  'I complete {int} instant payments and capture reference IDs for institute ref {string}',
  { timeout: 20 * 60 * 1000 },
  async function (this: CustomWorld, count: number, externalInstituteRef: string) {
    const page = getInstantPaymentPage(this);
    const card = fixture.card;
    const p = fixture.payload;
    const ctx = await request.newContext();
    try {
      for (let i = 1; i <= count; i++) {
        const payload = { ...fixture.payload, ExternalInstituteRef: externalInstituteRef, OrderId: randomUUID() };

        const sig = await requestSignature(ctx, payload);
        const { response, link } = await createTransaction(ctx, payload, sig);
        expect(response.status(), `Transaction ${i} for ${externalInstituteRef} failed`).toBe(200);
        expect(link, `Transaction ${i} for ${externalInstituteRef} returned no link`).toBeTruthy();
        const transactionId = new URL(link!).searchParams.get('dataPostGuid') ?? '';

        // Complete the payment in the browser.
        await this.page!.goto(link!, { waitUntil: 'load' });
        await this.page!.waitForLoadState('networkidle');
        await this.page!.getByRole('button', { name: 'Pay Now' }).waitFor({ state: 'visible' });

        await page.selectCountry(p.payerCountry);
        await page.fillPayerDetails({
          firstName: p.PayerFirstName, lastName: p.PayerLastName, email: p.PayerEmail,
          phone: p.PayerTelephoneNumber, address: p.PayerAddress1, postal: p.PayerPostal, state: p.PayerState,
        });
        await page.selectPaymentMethod(card.method);
        await page.fillCardDetails(card.name, card.number, card.expiry, card.cvv);
        await page.clickPayNow();
        await page.confirmPayment();

        const referenceId = await page.getReferenceId();
        console.log(`[${externalInstituteRef}] #${i}/${count} orderId=${payload.OrderId} referenceId=${referenceId}`);
        this.instantTransactions.push({ externalInstituteRef, orderId: payload.OrderId, transactionId, link: link!, referenceId });
      }
    } finally {
      await ctx.dispose();
    }
  }
);

// Builds a map of institute ref -> list of receipt REFERENCE IDs, logs it and saves it.
Then('I build the reference ID map by institute', function (this: CustomWorld) {
  expect(this.instantTransactions.length, 'No transactions were completed').toBeGreaterThan(0);

  const map: Record<string, string[]> = {};
  for (const txn of this.instantTransactions) {
    (map[txn.externalInstituteRef] ??= []).push(txn.referenceId ?? txn.transactionId);
  }

  const outDir = path.join(process.cwd(), 'test-data');
  fs.mkdirSync(outDir, { recursive: true });
  const outPath = path.join(outDir, 'instantReferenceIds.json');
  fs.writeFileSync(outPath, JSON.stringify(map, null, 2));

  console.log('Reference ID map by institute:');
  console.log(JSON.stringify(map, null, 2));
  console.log(`Saved to ${outPath}`);
  this.setTestData('instantReferenceMap', map);
});
