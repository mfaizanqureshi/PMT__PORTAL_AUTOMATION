import { Given, When, Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';
import { InstituteSearchPage } from '../../../src/ui/pages/InstituteSearchPage';

let searchPage: InstituteSearchPage;

Given('I open the institute search page', async function (this: CustomWorld) {
  searchPage = new InstituteSearchPage(this.page!);
  await searchPage.open();
});

When('I search for the institute {string}', async function (this: CustomWorld, term: string) {
  await searchPage.search(term);
});

Then('the institute results contain {string}', async function (this: CustomWorld, term: string) {
  const texts = await searchPage.resultTexts(term);
  console.log(`🔎 Results (${texts.length}): ${texts.join(' | ')}`);
  expect(texts.some(t => t.toLowerCase().includes(term.toLowerCase()))).toBeTruthy();
});

When('I select the institute {string}', async function (this: CustomWorld, name: string) {
  await searchPage.selectInstitute(name);
});

When('I click on the country dropdown', async function (this: CustomWorld) {
  await searchPage.openCountryDropdown();
});

Then('the country list is shown', async function (this: CustomWorld) {
  const options = await searchPage.countryOptions();
  console.log(`🌍 Countries (${options.length}): ${options.slice(0, 10).join(' | ')}...`);
  expect(options.length).toBeGreaterThan(0);
});

When('I select the country {string}', async function (this: CustomWorld, country: string) {
  await searchPage.selectCountry(country);
});

When('I click on the Pay now button of the institute', async function (this: CustomWorld) {
  await searchPage.clickPayNow();
});
