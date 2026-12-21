import { When, Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';
import { PayerInformationPage, PayerCommon, PayerCountryData } from '../../../src/ui/pages/PayerInformationPage';
import payNowPayer from '../../../src/fixtures/payNowPayer.json';

function payerPage(world: CustomWorld): PayerInformationPage {
  return new PayerInformationPage(world.page!);
}

function countryData(country: string): PayerCountryData {
  const data = (payNowPayer.countries as Record<string, PayerCountryData>)[country];
  if (!data) {
    throw new Error(`No payer data for "${country}" in payNowPayer.json`);
  }
  return data;
}

// Moves from step 1 (Payment Information) to step 2 (Payer Information)
When('I click NEXT on the pay now page', async function (this: CustomWorld) {
  await payerPage(this).clickNext();
  await payerPage(this).verifyStepActive('Payer Information');
});

// Student path: email + Student + Terms -> NEXT -> expanded form -> details -> NEXT
When('I complete the payer information as the student for {string}', async function (this: CustomWorld, country: string) {
  const page = payerPage(this);
  const common = payNowPayer.common as PayerCommon;
  this.payerEmail = PayerInformationPage.emailFor(common.firstName, common.emailDomain);
  this.payNowCountry = country;
  await page.enterEmail(this.payerEmail);
  await page.chooseStudentPayer();
  await page.acceptTerms();
  await page.clickNext();
  await page.fillStudentDetails(common, countryData(country));
  await page.acceptTerms(); // idempotent - covers the box resetting when the form expands
  await page.clickNext();
});

// Someone else path: relationship dropdown first, then the same two-stage form with two ID sections
When('I complete the payer information as someone else, a {string}, for {string}', async function (this: CustomWorld, relationship: string, country: string) {
  const page = payerPage(this);
  const common = payNowPayer.common as PayerCommon;
  this.payerEmail = PayerInformationPage.emailFor(common.firstName, common.emailDomain);
  this.payNowCountry = country;
  await page.enterEmail(this.payerEmail);
  await page.chooseSomeoneElsePayer();
  await page.selectRelationship(relationship);
  await page.acceptTerms();
  await page.clickNext();
  await page.fillSomeoneElseDetails(common, countryData(country));
  await page.acceptTerms(); // idempotent - covers the box resetting when the form expands
  await page.clickNext();
});

Then('I should be on the {string} step', async function (this: CustomWorld, stepName: string) {
  const page = payerPage(this);
  try {
    await page.verifyStepActive(stepName);
  } catch (error) {
    const errors = await page.validationErrors();
    throw new Error(`Not on "${stepName}". Validation errors: ${errors.join(' | ') || 'none'}\n${(error as Error).message}`);
  }
});
