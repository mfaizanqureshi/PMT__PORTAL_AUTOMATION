import { Given, When, Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';
import { DepartmentalDepositPage } from '../../../src/ui/pages/DepartmentalDepositPage';
import departmentalDeposit from '../../../src/fixtures/departmentalDeposit.json';

// Deposit created by the first scenario; the approve scenario reuses it. Reset by the
// world, so kept here (same pattern as creditCardStep.ts's shared simulator page).
let lastDepositId: string | undefined;

function getDepartmentalDepositPage(world: CustomWorld): DepartmentalDepositPage {
  return new DepartmentalDepositPage(world.page!);
}

function nonArCode(side: 'debit' | 'credit'): string {
  const code = side === 'debit' ? departmentalDeposit.debitNonArCode : departmentalDeposit.creditNonArCode;
  if (!code) {
    throw new Error(`Set "${side}NonArCode" in src/fixtures/departmentalDeposit.json to a valid Non AR Code.`);
  }
  return code;
}

Given('I select the institution from the departmental deposit data', async function (this: CustomWorld) {
  const page = this.page!;
  const { institutionType, institutionName } = departmentalDeposit;
  // Same header dropdown handling as creditCardStep.ts - the institution dropdown is the
  // kendo-dropdownlist just before the Domestic/International radio.
  const typeRadio = page.locator(`input[name="dataViewType"][value="${institutionType}"]`);
  const institutionDropdown = typeRadio.locator('xpath=preceding::kendo-dropdownlist[1]');
  if ((await institutionDropdown.locator('.k-input').textContent())?.trim() === institutionName) {
    return;
  }
  await page.locator('.togleTypeTabItem', { has: typeRadio }).locator('label').click();
  await expect(typeRadio).toBeChecked();
  await institutionDropdown.locator('.k-dropdown-wrap').click();

  const popup = page.locator('kendo-popup');
  await popup.waitFor({ state: 'visible' });
  const searchBox = popup.locator('.k-list-filter input, input.k-textbox').first();
  if (await searchBox.isVisible()) {
    await searchBox.fill(institutionName);
  }
  await popup.getByRole('option', { name: institutionName, exact: true }).click();
  await expect(institutionDropdown.locator('.k-input')).toHaveText(institutionName);
});

When('I click on "Departmental Deposit\\/Transfer" in the side menu', async function (this: CustomWorld) {
  await getDepartmentalDepositPage(this).openFromSideMenu();
});

When('I open the {string} tab of departmental deposit', async function (this: CustomWorld, tabName: string) {
  await getDepartmentalDepositPage(this).openTab(tabName);
});

When('I click on the Add New Departmental Deposit button', async function (this: CustomWorld) {
  await getDepartmentalDepositPage(this).clickAddNewDeposit();
});

When('I select the One Time Posting option', async function (this: CustomWorld) {
  await getDepartmentalDepositPage(this).selectOneTimePosting();
});

When('I add a debit row with amount {string}', async function (this: CustomWorld, amount: string) {
  const ddPage = getDepartmentalDepositPage(this);
  await ddPage.fillRow(ddPage.debitGrid, nonArCode('debit'), amount);
});

When('I add a credit row with amount {string}', async function (this: CustomWorld, amount: string) {
  const ddPage = getDepartmentalDepositPage(this);
  await ddPage.fillRow(ddPage.creditGrid, nonArCode('credit'), amount);
});

When('I enter the deposit description {string}', async function (this: CustomWorld, description: string) {
  await getDepartmentalDepositPage(this).enterDescription(description);
});

When('I tick Save as template with a unique template name', async function (this: CustomWorld) {
  // Template name is capped at 25 characters by the form.
  const templateName = `Auto${Date.now()}`;
  this.setTestData('depositTemplateName', templateName);
  await getDepartmentalDepositPage(this).saveAsTemplate(templateName);
});

Then('the Debit Amount and Credit Amount totals should both be {string}', async function (this: CustomWorld, amount: string) {
  await getDepartmentalDepositPage(this).expectTotals(amount);
});

When('I validate and make the deposit', async function (this: CustomWorld) {
  await getDepartmentalDepositPage(this).validateAndMakeDeposit();
});

Then('I should see the deposit report with a Deposit ID', async function (this: CustomWorld) {
  lastDepositId = await getDepartmentalDepositPage(this).getDepositId();
  console.log(`📌 Departmental Deposit ID: ${lastDepositId}`);
});

When('I close the deposit report', async function (this: CustomWorld) {
  await getDepartmentalDepositPage(this).closeReport();
});

Then('the new deposit should be listed in the ledger', async function (this: CustomWorld) {
  const ddPage = getDepartmentalDepositPage(this);
  await ddPage.searchLedger(lastDepositId!);
  await expect(ddPage.ledgerRow(lastDepositId!)).toBeVisible();
});

Given('a departmental deposit created by automation exists in the ledger', async function (this: CustomWorld) {
  if (!lastDepositId) {
    throw new Error('No deposit from this run - run @ddOneTimePosting before @ddApprove.');
  }
  const ddPage = getDepartmentalDepositPage(this);
  await ddPage.searchLedger(lastDepositId);
  await expect(ddPage.ledgerRow(lastDepositId)).toBeVisible();
});

When('I click the approve action for that deposit', async function (this: CustomWorld) {
  await getDepartmentalDepositPage(this).clickApprove(lastDepositId!);
});

Then('the deposit status should be APPROVED with its actions disabled', async function (this: CustomWorld) {
  await getDepartmentalDepositPage(this).expectApproved(lastDepositId!);
});

Then('the new template should be listed', async function (this: CustomWorld) {
  await getDepartmentalDepositPage(this).expectTemplateListed(this.getTestData('depositTemplateName'));
});
