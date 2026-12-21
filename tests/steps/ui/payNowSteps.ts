import { When, Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';
import { PayNowPage } from '../../../src/ui/pages/PayNowPage';
import payNowCountries from '../../../src/fixtures/payNowCountries.json';

interface CountryExpectation {
  country: string;
  currency: string;
  options: string[];
}

function payNowPage(world: CustomWorld): PayNowPage {
  return new PayNowPage(world.page!);
}

When('I enter a random pay now amount', async function (this: CustomWorld) {
  const page = payNowPage(this);
  this.payNowAmount = PayNowPage.randomAmount();
  console.log(`💰 Pay Now amount: ${this.payNowAmount} CAD`);
  await page.enterAmount(this.payNowAmount);
  await page.waitForConvertedAmounts();
});

When('I enter the pay now amount {string}', async function (this: CustomWorld, amount: string) {
  const page = payNowPage(this);
  await page.enterAmount(amount);
  await page.waitForConvertedAmounts();
});

Then('the payment options for {string} match the expected list', async function (this: CustomWorld, country: string) {
  const expected = (payNowCountries as CountryExpectation[]).find(c => c.country === country);
  if (!expected) {
    throw new Error(`No expectation for "${country}" in payNowCountries.json`);
  }
  const actual = await payNowPage(this).optionNames();
  expect(actual).toEqual(expected.options);
});

// Each option ends in its own currency (Pakistan's bank transfer is USD, its cards PKR),
// so check "<number> <3-letter code>" and a non-zero number - not the exact FX-dependent value.
Then('every payment option shows an amount greater than 0 in its currency', async function (this: CustomWorld) {
  const amounts = await payNowPage(this).optionAmounts();
  for (const [name, text] of Object.entries(amounts)) {
    const match = text.match(/^([\d,]+\.\d{2})\s+([A-Z]{3})$/);
    expect(match, `"${name}" amount "${text}"`).not.toBeNull();
    expect(Number(match![1].replace(/,/g, '')), `"${name}" amount`).toBeGreaterThan(0);
  }
});

When('I select the pay now method {string}', async function (this: CustomWorld, method: string) {
  this.payNowMethod = method;
  await payNowPage(this).selectMethod(method);
});

Then('the pay now method {string} is selected and NEXT is enabled', async function (this: CustomWorld, method: string) {
  await payNowPage(this).verifyMethodSelected(method);
});
