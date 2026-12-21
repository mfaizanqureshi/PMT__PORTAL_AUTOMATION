import { Given, When, Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';
import { PaymentPlanPage } from '../../../src/ui/pages/PaymentPlanPage';
import { CodeManager } from '../../../src/utils/codeManager';
import bulkPaymentPlans from '../../../src/fixtures/bulkPaymentPlans.json';
import { executionConfig } from '../../../src/config/executionConfig';

// Helper function to lazy-initialize paymentPlanPage on CustomWorld
function getPaymentPlanPage(world: CustomWorld): PaymentPlanPage {
  if (!world.paymentPlanPage) {
    world.paymentPlanPage = new PaymentPlanPage(world.page!);
  }
  return world.paymentPlanPage;
}

interface BulkPaymentPlanRow {
  planName: string;
  termCode: string;
  percCode: string;
  startDate: string;
  endDate: string;
  durationDays: number;
  amount: number;
  installments: number;
  // AR/perc codes live in the fixture rather than being drawn from CodeManager so that
  // parallel workers never share mutable state: getNextPercCode() does an unlocked
  // read-modify-write on codeTracker.json, and getRandomArCombination() makes a run
  // unreproducible. Per row, (arType, arCode) and (lateFeeArType, lateFeeArCode) are
  // guaranteed to differ on both components, which is the app's own constraint.
  arType: string;
  arCode: string;
  lateFeeArType: string;
  lateFeeArCode: string;
  missedTransactionPercCode: string;
}

function findBulkPlanRow(planName: string): BulkPaymentPlanRow {
  const row = (bulkPaymentPlans as BulkPaymentPlanRow[]).find(r => r.planName === planName);
  if (!row) {
    throw new Error(`No bulk payment plan data found for "${planName}" in bulkPaymentPlans.json`);
  }
  return row;
}

// --- Navigation Steps ---

When('I click on the side menu', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickSideMenu();
});

When('I click on "Configuration"', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickConfigurationMenu();
});

When('I click on the "Term Codes" tab', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickTermCodesTabFast();
});

When('I copy the first term code', async function (this: CustomWorld) {
  this.copiedCode = await getPaymentPlanPage(this).getFirstTermCodeFast();
  CodeManager.lastTermCode = this.copiedCode;
  console.log(`📌 Saved Term Code to World: ${this.copiedCode}`);
});

// Reuses the term code copied earlier in the same run (see CodeManager.lastTermCode)
// instead of re-visiting Configuration -> Term Codes tab every scenario. Falls back to
// the full fetch when nothing is cached yet, so each scenario still works standalone.
Given('I have a term code available', async function (this: CustomWorld) {
  if (CodeManager.lastTermCode) {
    this.copiedCode = CodeManager.lastTermCode;
    console.log(`📌 Reusing cached Term Code: ${this.copiedCode}`);
    return;
  }

  const page = getPaymentPlanPage(this);
  await page.clickSideMenu();
  await page.clickConfigurationMenu();
  await page.clickTermCodesTabFast();
  this.copiedCode = await page.getFirstTermCodeFast();
  CodeManager.lastTermCode = this.copiedCode;
  console.log(`📌 Saved Term Code to World: ${this.copiedCode}`);
});

When('I click on "Payment Plan" in the side menu', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickPaymentPlanMenuFast();
});

When('I click on the "Add New" button', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickAddNew();
});

When('I click on the "No" radio item of {string}', async function (this: CustomWorld, _groupLabel: string) {
  await getPaymentPlanPage(this).selectSkipPlanEnrollmentNo();
});

When('I select the Yes radio button of Ignore enrollment criteria and include all students in the payment plan', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).selectSkipPlanEnrollmentYes();
});

When('I click on the Add new button for the Payment Plan Enrollment Criteria*', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickEnrollmentCriteriaAddNew();
});

Then('I should see the Create Payment Plan Enrollment Criteria side panel', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).expectEnrollmentCriteriaPanelVisible();
});

When('I click on the Code Group dropdown', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickCodeGroupDropdown();
});

When('I select the "Attribute" in the dropdown', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).selectEnrollmentCriteriaDropdownOption(0, 'Attribute');
});

When('I select the Code Type dropdown {string}', async function (this: CustomWorld, value: string) {
  await getPaymentPlanPage(this).selectEnrollmentCriteriaDropdownOption(1, value);
});

When('I select the Code Value dropdown value is {string}', async function (this: CustomWorld, value: string) {
  await getPaymentPlanPage(this).selectEnrollmentCriteriaDropdownOption(2, value);
});

When('I click on the Add button', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickEnrollmentCriteriaAdd();
});

When('I click on the delete button of the Payment Plan Enrollment Criteria*', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickEnrollmentCriteriaDeleteButton();
});

When('I click on the edit of the Payment Plan Enrollment Criteria*', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickEnrollmentCriteriaEditButton();
});

Then('I see the Confirmation needed popup', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).expectConfirmationNeededPopupVisible();
});

When('I click on the Yes button of popup', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickConfirmationYesButton();
});

When('I click on the No button of popup', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickConfirmationNoButton();
});

// --- Modal Form Actions ---

When('I enter the Plan Name, Description, Term code, and Perc code', async function (this: CustomWorld) {
  const { name, description, index } = CodeManager.getNextPlanDetails();
  const percCode = CodeManager.getNextPercCode();
  // FORCE_TERM_CODE lets a run pin a specific term (e.g. 26S1) while still using the
  // auto-generated unique perc code; falls back to the dynamically fetched term, then '27'.
  const termCode = process.env.FORCE_TERM_CODE || this.copiedCode || '27';

  // Just the running scenario's own tags (e.g. "@standardpaymentplan @customeCollague")
  // as the description, so a plan created in the QA environment can be traced back to
  // exactly which scenario produced it.
  const descriptionWithTags = this.scenarioTags || description;

  console.log(`📌 Form Submission Details:
    - Name: ${name}
    - Description: ${descriptionWithTags}
    - Term Code: ${termCode}
    - Perc Code: ${percCode}`);

  this.setTestData('planIndex', index);
  this.setTestData('planDescription', descriptionWithTags);
  this.setTestData('planName',name);
  await getPaymentPlanPage(this).fillPaymentPlanForm(name, descriptionWithTags, termCode, percCode);
});

// Fixed term/perc code variant for scenarios that need specific, reproducible values
// instead of the dynamically fetched term code / next tracker perc code.
When(/^I enter the Plan Name, Description, Term code\(([^)]+)\), and Perc code\(([^)]+)\)$/, async function (this: CustomWorld, termCode: string, percCode: string) {
  const { name, description, index } = CodeManager.getNextPlanDetails();

  const descriptionWithTags = this.scenarioTags || description;

  console.log(`📌 Form Submission Details:
    - Name: ${name}
    - Description: ${descriptionWithTags}
    - Term Code: ${termCode}
    - Perc Code: ${percCode}`);

  this.setTestData('planIndex', index);
  this.setTestData('planName',name);
  this.setTestData('planDescription', descriptionWithTags);
  await getPaymentPlanPage(this).fillPaymentPlanForm(name, descriptionWithTags, termCode, percCode);
});

// Plan Name/Description only - Term code and Perc code are entered separately via
// "I enter the Term code in the textbox" / "I enter the perc code in the textbox" below,
// each auto-generating its own value rather than taking a hardcoded one from the feature
// file (avoids 55 near-identical scenarios needing 55 distinct hand-picked codes).
When('I enter the Plan Name and Description', async function (this: CustomWorld) {
  const { name, description, index } = CodeManager.getNextPlanDetails();

  const descriptionWithTags = this.scenarioTags || description;

  console.log(`📌 Form Submission Details:
    - Name: ${name}
    - Description: ${descriptionWithTags}`);

  this.setTestData('planName',name);
  this.setTestData('planIndex', index);
  this.setTestData('planDescription', descriptionWithTags);
  await getPaymentPlanPage(this).fillPlanNameAndDescription(name, descriptionWithTags);
});

// Explicit plan name variant for the bulk/data-driven scenarios (customeCollagePP.feature) -
// looks the row up in bulkPaymentPlans.json and stashes it so the Term code/perc
// code/date steps below can pull their values from the same row without needing their
// own parameters in the feature file.
When('I enter the Plan Name {string} and Description', async function (this: CustomWorld, planName: string) {
  // Clone so the shared fixture import isn't mutated. A run can pin term/dates/perc via
  // env (e.g. to land inside term 26S1's enrollment window) without editing the fixture.
  const row = { ...findBulkPlanRow(planName) };
  if (process.env.FORCE_TERM_CODE) row.termCode = process.env.FORCE_TERM_CODE;
  if (process.env.FORCE_START_DATE) row.startDate = process.env.FORCE_START_DATE; // "MM/DD/YYYY"
  if (process.env.FORCE_END_DATE) row.endDate = process.env.FORCE_END_DATE;       // "MM/DD/YYYY"
  if (process.env.FORCE_AUTO_PERC === 'true') row.percCode = CodeManager.getNextPercCode();
// Local time, e.g. "2026-10-14_18-37"
  const stamp = new Date().toLocaleString('sv-SE').slice(0, 16).replace(' ', '_').replace(':', '-');
  const uniqueName = `${planName}_${stamp}`;
  const descriptionWithTags = this.scenarioTags || `Bulk automation plan - ${planName}`;
  this.setTestData('planName', uniqueName);

  this.setTestData('bulkPlanRow', row);
  this.setTestData('planDescription', descriptionWithTags);

  console.log(`📌 Bulk Plan Submission Details:
    - Name: ${uniqueName}
    - Description: ${descriptionWithTags}
    - Term Code: ${row.termCode}
    - Perc Code: ${row.percCode}`);

  await getPaymentPlanPage(this).fillPlanNameAndDescription(uniqueName, descriptionWithTags);
});

When('I enter the Term code in the textbox', async function (this: CustomWorld) {
  const bulkRow: BulkPaymentPlanRow | undefined = this.getTestData('bulkPlanRow');
  // FORCE_TERM_CODE pins a specific term (e.g. 26S1) for this run; else the bulk-row
  // term, then the fetched term, then '27'.
  const termCode = process.env.FORCE_TERM_CODE || bulkRow?.termCode || this.copiedCode || '27';
  await getPaymentPlanPage(this).enterTermCode(termCode);
});

When('I enter the perc code in the textbox', async function (this: CustomWorld) {
  const bulkRow: BulkPaymentPlanRow | undefined = this.getTestData('bulkPlanRow');
  const percCode = bulkRow?.percCode ?? CodeManager.getNextPercCode();
  await getPaymentPlanPage(this).fillPercCode(percCode);
});



// Bulk/data-driven variant of the start/end date step - reads the duration from the
// stashed row (see "I enter the Plan Name ... and Description" above) instead of taking
// literal day-offsets in the feature file, since the Excel source gives fixed calendar
// dates rather than relative ones (see conversation history for why relative offsets
// were chosen over absolute date entry).
// Parses "MM/DD/YYYY" (bulkPaymentPlans.json's format) into a local Date at midnight.
function parseMonthDayYear(dateStr: string): Date {
  const [month, day, year] = dateStr.split('/').map(Number);
  return new Date(year, month - 1, day);
}

// Whole days between two dates, ignoring time-of-day (so DST etc. can't shift the count).
function daysBetween(from: Date, to: Date): number {
  const msPerDay = 24 * 60 * 60 * 1000;
  const fromMidnight = new Date(from.getFullYear(), from.getMonth(), from.getDate());
  const toMidnight = new Date(to.getFullYear(), to.getMonth(), to.getDate());
  return Math.round((toMidnight.getTime() - fromMidnight.getTime()) / msPerDay);
}

// The term code's enrollment dates are a real, server-enforced window (confirmed via a
// failed "plan-general-settings" call: "Term start and end dates must fall within the
// enrollment period") - NOT an arbitrary date range, so the plan's start/end dates must
// land on those exact calendar dates rather than an arbitrary duration offset from today.
// selectStartDate/selectEndDate only take a days-from-today offset (they click through the
// live calendar), so convert the row's absolute dates into that offset here.
When('I select the start date and end date for the plan', async function (this: CustomWorld) {
  const bulkRow: BulkPaymentPlanRow | undefined = this.getTestData('bulkPlanRow');
  if (!bulkRow) {
    throw new Error('No bulk payment plan row found - call "I enter the Plan Name ... and Description" first.');
  }
  const page = getPaymentPlanPage(this);
  const today = new Date();
  const startOffset = Math.max(0, daysBetween(today, parseMonthDayYear(bulkRow.startDate)));
  const endOffset = Math.max(startOffset + 1, daysBetween(today, parseMonthDayYear(bulkRow.endDate)));

  await page.selectStartDate(startOffset);
  await page.selectEndDate(endOffset);
});

// Intentionally reuses "BUS" - a Perc Code already used by an earlier payment plan - to
// drive a negative test: the app is expected to reject the duplicate and block the plan
// from being created.
When('I enter the Plan Name, Description, Term code, and duplicate Perc code', async function (this: CustomWorld) {
  const { name, description, index } = CodeManager.getNextPlanDetails();
  const percCode = 'BUS';
  const termCode = '26F';

  const descriptionWithTags = this.scenarioTags || description;

  console.log(`📌 Form Submission Details (duplicate Perc Code test):
    - Name: ${name}
    - Description: ${descriptionWithTags}
    - Term Code: ${termCode}
    - Perc Code (duplicate): ${percCode}`);

  this.setTestData('planIndex', index);
  this.setTestData('planDescription', descriptionWithTags);
  this.setTestData('planName',name);
  await getPaymentPlanPage(this).fillPaymentPlanForm(name, descriptionWithTags, termCode, percCode);
});

When('I click on the Next button expecting the plan creation to fail', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickNextExpectingValidationFailure();
});

When('I enter 250 characters in the Plan Description field', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).enterPlanDescription('D'.repeat(250));
});

Then('I should see the validation text {string}', async function (this: CustomWorld, message: string) {
  await expect(this.page!.getByText(message, { exact: true })).toBeVisible();
});

When('I clear the Plan Description field', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clearPlanDescription();
});

When('I clear the Plan Name field for validation', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clearPlanName();
});

Then('I should see the Plan Name required validation text {string}', async function (this: CustomWorld, message: string) {
  await expect(this.page!.getByText(message, { exact: true })).toBeVisible();
});

When('I clear the Plan Name field', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clearPlanName();
});

When('I enter the payment plan perc code', async function (this: CustomWorld) {
  const percCode = CodeManager.getNextPercCode();
  console.log(`📌 Using Perc Code index-based value: ${percCode}`);
  await getPaymentPlanPage(this).fillPercCode(percCode);
});

When('I select the start date and end date {int} days later', async function (this: CustomWorld, daysToAdd: number) {
  const page = getPaymentPlanPage(this);
  console.log('📅 Selecting Start Date (First Available)...');
  await page.selectStartDate();

  console.log(`📅 Selecting End Date (+${daysToAdd} days)...`);
  await page.selectEndDate(daysToAdd);
});

When('I select the start date {int} days later and end date {int} days later', async function (this: CustomWorld, startDaysToAdd: number, endDaysToAdd: number) {
  const page = getPaymentPlanPage(this);
  console.log(`📅 Selecting Start Date (+${startDaysToAdd} days)...`);
  await page.selectStartDate(startDaysToAdd);

  console.log(`📅 Selecting End Date (+${endDaysToAdd} days)...`);
  await page.selectEndDate(endDaysToAdd);
});

When('I click on the Next button', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickNext();
});

When('I select the setup fee amount', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).selectSetupFeeAmount();
});

Then('I enter the amount {int}', async function (this: CustomWorld, amount: number) {
  await getPaymentPlanPage(this).enterAmount(amount);
});

When('I select the radio button of percentage of starting plan balance', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).selectSetupFeePercentage();
});

When('I select the None radio button for the Setup fee amount:', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).selectSetupFeeNone();
});

// The {int} in the feature file (e.g. "25") is a placeholder only - it's ignored in
// favor of a freshly randomized value each run, so repeat runs don't keep exercising
// the exact same percentage.
When('I enter the percentage {int} %', async function (this: CustomWorld, _placeholderValue: number) {
  const percentage = CodeManager.getRandomPercentage();
  this.setTestData('setupFeePercentage', percentage);
  console.log(`📌 Using random setup fee percentage: ${percentage}%`);
  await getPaymentPlanPage(this).enterSetupFeePercentage(percentage);
});

When('I select the Returned payment charge amount {int}', async function (this: CustomWorld, amount: number) {
  await getPaymentPlanPage(this).selectReturnedPaymentChargeAmount(amount);
});

When('I select the None radio button for the Returned payments:', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).selectReturnedPaymentChargeNone();
});

When('I verify the text {string} And enter the {int} in the Enter returned transaction', async function (this: CustomWorld, expectedText: string, count: number) {
  await expect(this.page!.getByText(expectedText, { exact: true })).toBeVisible();
  await getPaymentPlanPage(this).enterNumberOfReturnedTransactions(count);
});

When('I verify the text {string} and enter the negative perc code {string}', async function (this: CustomWorld, expectedText: string, code: string) {
  await expect(this.page!.getByText(expectedText, { exact: true })).toBeVisible();
  await getPaymentPlanPage(this).enterNegativePercCode(code);
});

When('I enter the same random AR type and AR code for setup fee and returned payment charge', async function (this: CustomWorld) {
  const { arType, arCode } = CodeManager.getRandomArCombination();
  const page = getPaymentPlanPage(this);

  console.log(`Using AR type ${arType} and AR code ${arCode} for both payment charges`);
  this.setTestData('setupFeeArType', arType);
  this.setTestData('setupFeeArCode', arCode);
  await page.enterArTypeForSetupFee(arType);
  await page.enterArCodeForSetupFee(arCode);
  await page.enterArTypeForReturnedPaymentCharge(arType);
  await page.enterArCodeForReturnedPaymentCharge(arCode);
});

// Fixed AR type/code variant for scenarios that need specific, reproducible values
// instead of a random combination.
When(/^I enter the same random AR type\(([^)]+)\) and AR code\(([^)]+)\) for setup fee and returned payment charge$/, async function (this: CustomWorld, arType: string, arCode: string) {
  const page = getPaymentPlanPage(this);

  console.log(`Using AR type ${arType} and AR code ${arCode} for both payment charges`);
  this.setTestData('setupFeeArType', arType);
  this.setTestData('setupFeeArCode', arCode);
  await page.enterArTypeForSetupFee(arType);
  await page.enterArCodeForSetupFee(arCode);
  await page.enterArTypeForReturnedPaymentCharge(arType);
  await page.enterArCodeForReturnedPaymentCharge(arCode);
});

When('I enter the AR type for Setup fee {string}', async function (this: CustomWorld, arType: string) {
  await getPaymentPlanPage(this).enterArTypeForSetupFee(arType);
});

When('I enter the AR code for Setup fee {string}', async function (this: CustomWorld, arCode: string) {
  await getPaymentPlanPage(this).enterArCodeForSetupFee(arCode);
});

When('I enter the AR type for Returned payment charge {string}', async function (this: CustomWorld, arType: string) {
  await getPaymentPlanPage(this).enterArTypeForReturnedPaymentCharge(arType);
});

When('I enter the AR code for Returned payment charge {string}', async function (this: CustomWorld, arCode: string) {
  await getPaymentPlanPage(this).enterArCodeForReturnedPaymentCharge(arCode);
});

// --- Fixture-driven AR / perc code steps (parallel-safe) ---
// These read from the row stashed by "I enter the Plan Name ... and Description" instead
// of CodeManager, so concurrent workers share no mutable state and a given scenario always
// submits the same codes. Prefer these over the random/tracker variants above.

When('I enter the AR type and code from the plan data for setup fee and returned payment charge', async function (this: CustomWorld) {
  const row = getRequiredBulkPlanRow(this);
  const page = getPaymentPlanPage(this);

  console.log(`📌 AR type ${row.arType} / AR code ${row.arCode} for setup fee and returned payment charge`);
  this.setTestData('setupFeeArType', row.arType);
  this.setTestData('setupFeeArCode', row.arCode);

  await page.enterArTypeForSetupFee(row.arType);
  await page.enterArCodeForSetupFee(row.arCode);
  await page.enterArTypeForReturnedPaymentCharge(row.arType);
  await page.enterArCodeForReturnedPaymentCharge(row.arCode);
});

When('I enter the AR type and code from the plan data for the setup fee', async function (this: CustomWorld) {
  const row = getRequiredBulkPlanRow(this);
  const page = getPaymentPlanPage(this);

  console.log(`📌 AR type ${row.arType} / AR code ${row.arCode} for setup fee`);
  this.setTestData('setupFeeArType', row.arType);
  this.setTestData('setupFeeArCode', row.arCode);

  await page.enterArTypeForSetupFee(row.arType);
  await page.enterArCodeForSetupFee(row.arCode);
});

When('I enter the AR type and code from the plan data for the returned payment charge', async function (this: CustomWorld) {
  const row = getRequiredBulkPlanRow(this);
  const page = getPaymentPlanPage(this);

  console.log(`📌 AR type ${row.arType} / AR code ${row.arCode} for returned payment charge`);
  this.setTestData('setupFeeArType', row.arType);
  this.setTestData('setupFeeArCode', row.arCode);

  await page.enterArTypeForReturnedPaymentCharge(row.arType);
  await page.enterArCodeForReturnedPaymentCharge(row.arCode);
});

// The fixture guarantees this pair differs from (arType, arCode) on both components, so
// the app's "late fee AR must not match the setup fee AR" rule holds without a retry loop.
When('I enter the AR type and code from the plan data for the late payment fee', async function (this: CustomWorld) {
  const row = getRequiredBulkPlanRow(this);

  console.log(`📌 AR type ${row.lateFeeArType} / AR code ${row.lateFeeArCode} for late payment fee`);
  await getPaymentPlanPage(this).enterArTypeAndCodeForLateFee(row.lateFeeArType, row.lateFeeArCode);
});

When('I enter the perc code from the plan data for the missed transactions', async function (this: CustomWorld) {
  const row = getRequiredBulkPlanRow(this);

  console.log(`📌 Perc code ${row.missedTransactionPercCode} for missed transactions`);
  await getPaymentPlanPage(this).enterMissedTransactionsPercCode(row.missedTransactionPercCode);
});

// Installment count and plan amount come from the row too. Previously each scenario
// spelled the count out twice - once in "Number of payments: N" and again in "first
// payment of 1 of N" - so editing one and not the other silently broke the scenario.
// Sourcing both from row.installments makes that class of drift impossible.
When('I enter the Number of payments from the plan data', async function (this: CustomWorld) {
  const row = getRequiredBulkPlanRow(this);

  console.log(`📌 Number of payments: ${row.installments}`);
  await getPaymentPlanPage(this).enterNumberOfPayments(row.installments);
});

When('I select the calander for the first payment from the plan data', async function (this: CustomWorld) {
  const row = getRequiredBulkPlanRow(this);
  const offset = oneWeekAfterEnrollmentStartOffset(row);

  console.log(`📌 First payment of 1 of ${row.installments}, ${offset} days from today`);
  await getPaymentPlanPage(this).selectInstallmentDueDate(1, offset);
});

When('I enter the fixed plan amount from the plan data', async function (this: CustomWorld) {
  const row = getRequiredBulkPlanRow(this);

  console.log(`📌 Fixed payment plan amount: ${row.amount}`);
  await getPaymentPlanPage(this).enterFixedPaymentPlanAmount(row.amount);
});

// The today-relative variant ("N days after the today") cannot reach these dates: the
// fixture's enrollment windows are in 2027+, so the picker opens on the plan's own term
// and clicking forward never lands back on the current month. Anchor to the enrollment
// start like the other fixture-driven date steps.
When('I select the estimated plan release calander from the plan data', async function (this: CustomWorld) {
  const row = getRequiredBulkPlanRow(this);
  const offset = oneWeekAfterEnrollmentStartOffset(row);

  console.log(`📌 Estimated plan release date, ${offset} days from today`);
  await getPaymentPlanPage(this).selectEstimatedPlanReleasedDate(offset);
});

// Financial-aid dates have the same constraint: they must fall inside the plan's own
// enrollment window, which the fixture puts in 2027+. A today-relative offset lands
// before the plan even starts, so the app rejects it and blocks the step's Next.
When('I select the financial aid expiration calander from the plan data', async function (this: CustomWorld) {
  const row = getRequiredBulkPlanRow(this);
  const offset = oneWeekAfterEnrollmentStartOffset(row);

  console.log(`📌 Financial aid expiration date, ${offset} days from today`);
  await getPaymentPlanPage(this).selectExpirationDate(offset);
});

When('I select the financial aid release calander from the plan data', async function (this: CustomWorld) {
  const row = getRequiredBulkPlanRow(this);
  const offset = oneWeekAfterEnrollmentStartOffset(row);

  console.log(`📌 Financial aid estimated release date, ${offset} days from today`);
  await getPaymentPlanPage(this).selectEstimatedReleaseDate(offset);
});

Then('I verify the payment plan name {string}', async function (this: CustomWorld, expectedName: string) {
  const actualName = await getPaymentPlanPage(this).getFixedPaymentPlanHeadingText();
  expect(actualName).toBe(expectedName);
});

When('I select the radio button {string} for the Fixed Payment Plan option', async function (this: CustomWorld, option: string) {
  await getPaymentPlanPage(this).selectFixedPaymentPlanOption(option);
});

When('I select the Yes radio button of fixedpaymentplan', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).selectFixedPaymentPlanOption('Yes');
});

When('I select the Yes radio button of estimatedpaymentplan', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).selectEstimatedPaymentPlanOption('Yes');
});

When('I enter the Estimated Plan Min Amount {int}', async function (this: CustomWorld, amount: number) {
  await getPaymentPlanPage(this).enterEstimatedPlanMinAmount(amount);
});

When('I enter the Estimated Plan Max Amount {int}', async function (this: CustomWorld, amount: number) {
  await getPaymentPlanPage(this).enterEstimatedPlanMaxAmount(amount);
});

When('I select the calander {int} days after the today', async function (this: CustomWorld, daysToAdd: number) {
  await getPaymentPlanPage(this).selectEstimatedPlanReleasedDate(daysToAdd);
});

When('I enter the amount {int} in amount text box', async function (this: CustomWorld, amount: number) {
  await getPaymentPlanPage(this).enterFixedPaymentPlanAmount(amount);
});

When('I enter the amount {int} in the textbox', async function (this: CustomWorld, amount: number) {
  await getPaymentPlanPage(this).enterMinEnrollmentAmount(amount);
});

When('I enter the amount {int} in the textbox of deny enrollment', async function (this: CustomWorld, amount: number) {
  await getPaymentPlanPage(this).enterMaxPreviousBalance(amount);
});

When('I click on the Yes radio button of the Previous Balance Option', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).selectPreviousBalanceYes();
});

When('I select the radio button of the {string}', async function (this: CustomWorld, label: string) {
  const trimmedLabel = label.trim();

  if (trimmedLabel === 'Apply previous balance to first installment?') {
    await getPaymentPlanPage(this).selectPrevBalanceFirstInstallment();
    return;
  }

  if (trimmedLabel === 'Apply previous balance evenly to all installments?') {
    await getPaymentPlanPage(this).selectPrevBalanceEvenly();
    return;
  }

  // .includes() rather than exact equality - the feature file's copy of this label has a
  // trailing zero-width space (copied from the DOM) that trim() doesn't strip.
  if (trimmedLabel.includes('Missed payments due at signup?')) {
    await getPaymentPlanPage(this).selectMissedPmtsDueAtSignupYes();
    return;
  }

  if (trimmedLabel.includes('Enroll in remaining scheduled payments?')) {
    await getPaymentPlanPage(this).selectMissedPmtsDueAtSignupNo();
    return;
  }

  throw new Error(`Unknown radio button label "${label}"`);
});

When('I click the radio button of the {string}', async function (this: CustomWorld, label: string) {
  const trimmedLabel = label.trim();

  if (trimmedLabel === 'Apply additional charges to upcoming installment?') {
    await getPaymentPlanPage(this).clickChargesUpcomingInstallmentRadio();
    return;
  }

  if (trimmedLabel === 'Apply additional charges evenly to all installments?') {
    await getPaymentPlanPage(this).clickChargesEvenlyAllInstallmentsRadio();
    return;
  }

  if (trimmedLabel === 'Apply additional financial aid to upcoming installment?') {
    await getPaymentPlanPage(this).clickFinAidUpcomingInstallmentRadio();
    return;
  }

  if (trimmedLabel === 'Apply additional financial aid evenly to all installment?') {
    await getPaymentPlanPage(this).clickFinAidEvenlyAllInstallmentRadio();
    return;
  }

  throw new Error(`Unknown radio button label "${label}"`);
});

When('I select the {string} from the dropdown of the term code', async function (this: CustomWorld, value: string) {
  await getPaymentPlanPage(this).selectUnpaidBalancesTermOption(value);
});

When('I click on the radio button {string}', async function (this: CustomWorld, option: string) {
  await getPaymentPlanPage(this).clickFinancialAidRadio(option);
});

When('I click on the radio button {string} for the Estimation option', async function (this: CustomWorld, option: string) {
  await getPaymentPlanPage(this).clickAllowEstimationRadio(option);
});

Then('I verify the radio button {string} is selected by default for the Fixed Payment Plan option', async function (this: CustomWorld, option: string) {
  const isSelected = await getPaymentPlanPage(this).isFixedPaymentPlanOptionSelected(option);
  expect(isSelected).toBe(true);
});

Then('I verify the two text {string} and {string} are displayed', async function (this: CustomWorld, firstText: string, secondText: string) {
  await expect(this.page!.getByText(firstText, { exact: true })).toBeVisible();
  await expect(this.page!.getByText(secondText, { exact: true })).toBeVisible();
});

When('I enter the amount {int} in the text box of {string}', async function (this: CustomWorld, amount: number, fieldLabel: string) {
  await getPaymentPlanPage(this).enterAmountInTextBoxByLabel(fieldLabel, amount);
});

When('I enter the loan amount {int}', async function (this: CustomWorld, amount: number) {
  await getPaymentPlanPage(this).enterAmountInTextBoxByLabel('Loans', amount);
});

// Parentheses in the step text are cucumber-expression syntax for optional text, so this
// one needs a regex step definition instead (same reasoning as the Term code(...)/Perc
// code(...) step above).
When(/^I enter the Other\(Sponsor Payments, Contracts etc\.\) (\d+) amount$/, async function (this: CustomWorld, amount: string) {
  await getPaymentPlanPage(this).enterAmountInTextBoxByLabel('Other', parseInt(amount, 10));
});

When('select the calander of expiration date and select the date {int} days later', async function (this: CustomWorld, days: number) {
  await getPaymentPlanPage(this).selectExpirationDate(days);
});

When('select the calander of Estimated Release Date and select the date {int} days later', async function (this: CustomWorld, days: number) {
  await getPaymentPlanPage(this).selectEstimatedReleaseDate(days);
});

Then('I verify the text {string}', async function (this: CustomWorld, expectedText: string) {
  await expect(this.page!.getByText(expectedText, { exact: true })).toBeVisible();
});

When('I click on the {string}', async function (this: CustomWorld, linkText: string) {
  await this.page!.getByText(linkText, { exact: true }).click();
});

Then('After that Righ side panel should be displayed', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).expectSidePanelVisible();
});

When('I click on the Search box and Search for code {string}', async function (this: CustomWorld, code: string) {
  this.setTestData('searchedCategoryCode', code);
  await getPaymentPlanPage(this).searchCategoryCode(code);
});

When('I click on the checkbox of the first code in the search result', async function (this: CustomWorld) {
  const code = this.getTestData('searchedCategoryCode');
  await getPaymentPlanPage(this).checkSearchResultCodeCheckbox(code);
});

When('I click on the checkbox to select the add courses', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).selectAllCoursesViaHeaderCheckbox();
});

When('I click on the right add button {int} time to add all the four codes to the left side', async function (this: CustomWorld, times: number) {
  await getPaymentPlanPage(this).clickSingleRightAddButton(times);
});

When('I click on the bulk add button', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickBulkAddButton();
});

Then('select the first and second value', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).selectFirstAndSecondExcludeValue();
});

Then('click on the add button', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickLeftAddButton();
});

When('I click on the save button', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickSaveButton();
});

Then('I verify the code {string} is saved', async function (this: CustomWorld, code: string) {
  await getPaymentPlanPage(this).verifyCodeSavedInGrid(code);
});

When('I Enter the text {string}', async function (this: CustomWorld, baseText: string) {
  const planIndex = this.getTestData('planIndex');
// Bulk/matrix plans don't set planIndex; fall back to no suffix instead of "undefined".
  const value = planIndex !== undefined ? `${baseText} ${planIndex}` : baseText;

  console.log(`📌 Entering Charge Name: ${value}`);
  await getPaymentPlanPage(this).enterChargeName(value);
});

// --- Installments Step ---

When('I select the yes radio button of the down payment at signup option', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).selectDownPaymentAtSignupYes();
});

When('I select the No radio button of the down payment at signup option', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).selectDownPaymentAtSignupNo();
});

When('I select the radio button {string}', async function (this: CustomWorld, label: string) {
  const trimmedLabel = label.trim();
  if (trimmedLabel === 'Down payment amount:') {
    await getPaymentPlanPage(this).selectDownPaymentAmountRadio();
    return;
  }
  if (trimmedLabel === 'Down payment percentage:') {
    await getPaymentPlanPage(this).selectDownPaymentPercentageRadio();
    return;
  }
  throw new Error(`Unknown radio button label "${label}"`);
});

When('I enter the amount {int} for down payment amount', async function (this: CustomWorld, amount: number) {
  await getPaymentPlanPage(this).enterDownPaymentAmount(amount);
});

When('I enter the percentage {float} in the percentage box', async function (this: CustomWorld, value: number) {
  await getPaymentPlanPage(this).enterDownPaymentPercentage(value);
});

When('I select the {string} radio button for the first installment', async function (this: CustomWorld, option: string) {
  await getPaymentPlanPage(this).selectRadioForFirstInstallment(option);
});

When('I select the {string} radio button for the prior payments to payment plan installments', async function (this: CustomWorld, option: string) {
  await getPaymentPlanPage(this).selectPriorPaymentsUpwardRadio(option);
});

When('I click on the Yes radio button', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickFirstInstallmentDueAtSignupYes();
});

When('I click on the No radio button', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickFirstInstallmentDueAtSignupNo();
});

// Same underlying field as "I select the {string} radio button for the first
// installment" (formcontrolname="isPmtSchedulingEnabled") - only the label passed by the
// feature file differs, so this reuses selectRadioForFirstInstallment rather than adding
// a duplicate locator.
// Two distinct radio groups on the Installments page share this step text, so dispatch on
// the label: "Allow scheduled payments..." is formcontrolname="isPmtSchedulingEnabled",
// "Should first installment due at sign up?" is its own control.
async function clickInstallmentRadio(world: CustomWorld, label: string, choice: 'Yes' | 'No') {
  const page = getPaymentPlanPage(world);
  switch (label.trim()) {
    case 'Allow scheduled payments for installment?':
      return page.selectRadioForFirstInstallment(choice);
    case 'Should first installment due at sign up?':
      return choice === 'Yes'
        ? page.clickFirstInstallmentDueAtSignupYes()
        : page.clickFirstInstallmentDueAtSignupNo();
    default:
      throw new Error(`Unknown radio button group "${label}"`);
  }
}

When('I click on the Yes radio button of {string}', async function (this: CustomWorld, label: string) {
  await clickInstallmentRadio(this, label, 'Yes');
});

When('I click on the No radio button of {string}', async function (this: CustomWorld, label: string) {
  await clickInstallmentRadio(this, label, 'No');
});

When('I check the checkbox for the Scheduled payments are required?', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).checkScheduledPaymentsRequired();
});

// This step is shared by several distinct checkboxes - the label text is what
// disambiguates which one to check. Existing callers pass labels with leading/trailing
// whitespace (e.g. " Restrict enrollment... "), so trim before matching.
When('I check the checkbox of the {string}', async function (this: CustomWorld, label: string) {
  const trimmedLabel = label.trim();

  if (trimmedLabel === 'Remove student from payment plan for any returned payment') {
    await getPaymentPlanPage(this).checkRemoveStudentOnReturnedPayment();
    return;
  }

  if (trimmedLabel === 'Scheduled payments are required?') {
    await getPaymentPlanPage(this).checkScheduledPaymentsRequired();
    return;
  }

  if (trimmedLabel === 'Setup fee is waived for scheduling payments at signup?') {
    await getPaymentPlanPage(this).checkSetupFeeWaived();
    return;
  }

  if (trimmedLabel === 'Deny enrollment if unpaid balance from previous term(s) exceeds: $') {
    await getPaymentPlanPage(this).checkDenyEnrollmentCheckbox();
    return;
  }

  if (trimmedLabel === 'Should remaining installments adjust if new charges are added to the student account?') {
    await getPaymentPlanPage(this).checkRecalEnabled();
    return;
  }

  if (trimmedLabel === 'Stop recalculating installments that are due in') {
    await getPaymentPlanPage(this).checkRecalDueDaysLimit();
    return;
  }

  if (trimmedLabel === 'All remaining charges should be applied to the final installment; disregard recalculation days.') {
    await getPaymentPlanPage(this).checkExcludeLastInstallmentForRecal();
    return;
  }

  if (trimmedLabel === 'Ignore missed payment fee') {
    await getPaymentPlanPage(this).checkIgnoreMissedPaymentFee();
    return;
  }

  if (trimmedLabel === 'Ignore Grace Days') {
    await getPaymentPlanPage(this).checkIgnoreGraceDays();
    return;
  }

  await getPaymentPlanPage(this).checkRestrictEnrollmentMinAmount();
});

When('I enter the {int} days', async function (this: CustomWorld, days: number) {
  await getPaymentPlanPage(this).enterRecalDueDaysLimit(days);
});

When('I select the Yes radio button of the {string}', async function (this: CustomWorld, label: string) {
  const trimmedLabel = label.trim();

  if (trimmedLabel === 'Is this a pre-collect payment plan?') {
    await getPaymentPlanPage(this).selectPreCollectYes();
    return;
  }

  if (trimmedLabel === 'Post set up fee at enrollment:') {
    await getPaymentPlanPage(this).selectPostSetupFeeAtEnrollmentYes();
    return;
  }

  if (trimmedLabel === 'Schedule payments for new plan if scheduled in original plan:') {
    await getPaymentPlanPage(this).selectSchedulePaymentsForNewPlanYes();
    return;
  }

  throw new Error(`Unknown radio button group "${label}"`);
});

When('I select the No radio button of the {string}', async function (this: CustomWorld, label: string) {
  const trimmedLabel = label.trim();

  if (trimmedLabel === 'Is this a pre-collect payment plan?') {
    await getPaymentPlanPage(this).selectPreCollectNo();
    return;
  }

  if (trimmedLabel === 'Post set up fee at enrollment:') {
    await getPaymentPlanPage(this).selectPostSetupFeeAtEnrollmentNo();
    return;
  }

  if (trimmedLabel === 'Schedule payments for new plan if scheduled in original plan:') {
    await getPaymentPlanPage(this).selectSchedulePaymentsForNewPlanNo();
    return;
  }

  throw new Error(`Unknown radio button group "${label}"`);
});

When('I select the radio button of {string}', async function (this: CustomWorld, label: string) {
  const trimmedLabel = label.trim();

  if (trimmedLabel === 'Missed payment due on next scheduled payment') {
    await getPaymentPlanPage(this).selectMissedPmtDueOnNextSchedule();
    return;
  }

  if (trimmedLabel === 'Missed payment processed across remaining scheduled payment') {
    await getPaymentPlanPage(this).selectMissedPmtProcessedAcrossRemaining();
    return;
  }

  throw new Error(`Unknown radio button label "${label}"`);
});

When('I select the Yes radio button of {string}', async function (this: CustomWorld, label: string) {
  if (label.trim() !== 'Remove Student from Payment Plan:') {
    throw new Error(`Unknown radio button group "${label}"`);
  }
  await getPaymentPlanPage(this).selectRemoveStudentOnMissedInstallmentYes();
});

When('I select the No radio button of {string}', async function (this: CustomWorld, label: string) {
  if (label.trim() !== 'Remove Student from Payment Plan:') {
    throw new Error(`Unknown radio button group "${label}"`);
  }
  await getPaymentPlanPage(this).selectRemoveStudentOnMissedInstallmentNo();
});

When('I enter the {int} for the {string}', async function (this: CustomWorld, count: number, label: string) {
  if (label.trim() !== 'Number of missed transactions') {
    throw new Error(`Unknown field label "${label}"`);
  }
  await getPaymentPlanPage(this).enterMissedTransactionsCount(count);
});

// The feature line has no explicit code value - only the (mislabeled - this is really
// the Perc Code field next to "Number of missed transactions") field label - so a code
// is generated the same way the main Perc Code field's is, rather than left blank.
When('I enter the percode of the {string}', async function (this: CustomWorld, label: string) {
  if (label.trim() !== 'Number of missed transactions') {
    throw new Error(`Unknown field label "${label}"`);
  }
  const code = CodeManager.getNextPercCode();
  console.log(`📌 Using perc code for missed transactions: ${code}`);
  await getPaymentPlanPage(this).enterMissedTransactionsPercCode(code);
});

When('I select the {string} radio button for the payment frequency', async function (this: CustomWorld, option: string) {
  await getPaymentPlanPage(this).selectPaymentFrequency(option);
});

When('I select the {string} radio button for the installment partition', async function (this: CustomWorld, option: string) {
  await getPaymentPlanPage(this).selectInstallmentPartition(option);
});

When('I select the calander of the {string} and the date should be calculated {int} days later', async function (this: CustomWorld, label: string, days: number) {
  if (label !== 'Admin Enroll/Bulk Upload Release Date') {
    throw new Error(`Unknown date field label "${label}"`);
  }
  await getPaymentPlanPage(this).selectAdminEnrollBulkUploadReleaseDate(days);
});

// Shared by every bulk/data-driven date field that must land after the plan's own
// enrollment start date (not "today"): start date + 1 week, clamped to stay before the
// enrollment end date too (defensive: protects against a future row with an unusually
// short enrollment window, though none of the current data is anywhere close to 7 days).
// Returns a days-from-today offset, ready for the existing calendar-click methods.
function oneWeekAfterEnrollmentStartOffset(bulkRow: BulkPaymentPlanRow): number {
  const enrollmentStart = parseMonthDayYear(bulkRow.startDate);
  const enrollmentEnd = parseMonthDayYear(bulkRow.endDate);

  const oneWeekAfterStart = new Date(enrollmentStart);
  oneWeekAfterStart.setDate(oneWeekAfterStart.getDate() + 7);

  const oneDayBeforeEnd = new Date(enrollmentEnd);
  oneDayBeforeEnd.setDate(oneDayBeforeEnd.getDate() - 1);

  const targetDate = oneWeekAfterStart < oneDayBeforeEnd ? oneWeekAfterStart : oneDayBeforeEnd;
  return daysBetween(new Date(), targetDate);
}

function getRequiredBulkPlanRow(world: CustomWorld): BulkPaymentPlanRow {
  const bulkRow: BulkPaymentPlanRow | undefined = world.getTestData('bulkPlanRow');
  if (!bulkRow) {
    throw new Error('No bulk payment plan row found - call "I enter the Plan Name ... and Description" first.');
  }
  return bulkRow;
}

When('I select the calander of the {string} and the date should be calculated 1 week after the enrollment start date', async function (this: CustomWorld, label: string) {
  if (label !== 'Admin Enroll/Bulk Upload Release Date') {
    throw new Error(`Unknown date field label "${label}"`);
  }

  const offset = oneWeekAfterEnrollmentStartOffset(getRequiredBulkPlanRow(this));
  await getPaymentPlanPage(this).selectAdminEnrollBulkUploadReleaseDate(offset);
});

When('I enter the Number of payments: {int} in the text box of {string}', async function (this: CustomWorld, count: number, _fieldLabel: string) {
  await getPaymentPlanPage(this).enterNumberOfPayments(count);
});

When('I click on the Build button', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickBuildButton();
});

When('I select the calander for the first payment of {int} of {int} and select the date {int} days later', async function (this: CustomWorld, paymentIndex: number, _totalPayments: number, days: number) {
  await getPaymentPlanPage(this).selectInstallmentDueDate(paymentIndex, days);
});

// Bulk/data-driven variant - same fix as the Admin Enroll date above: relative to the
// plan's own enrollment start date, not "today".
When('I select the calander for the first payment of {int} of {int} and select the date 1 week after the enrollment start date', async function (this: CustomWorld, paymentIndex: number, _totalPayments: number) {
  const offset = oneWeekAfterEnrollmentStartOffset(getRequiredBulkPlanRow(this));
  await getPaymentPlanPage(this).selectInstallmentDueDate(paymentIndex, offset);
});

// Retries for up to ALL_ROWS_RETRY_TIMEOUT to outlast this page's idle-timer re-render
// wiping filled rows; that budget is kept below STEP_TIMEOUT, so no per-step override.
When('I select the calander for all the payments and select the date {int} days later', async function (this: CustomWorld, days: number) {
  await getPaymentPlanPage(this).selectAllInstallmentDueDates(days);
});

// --- Late Fees & Plan Migration Step ---

When('I verify the text {string} and enter the day {int}', async function (this: CustomWorld, expectedText: string, days: number) {
  await expect(this.page!.getByText(expectedText, { exact: true })).toBeVisible();
  await getPaymentPlanPage(this).enterLateFeeDueDays(days);
});

When('I verify the text {string} and enter the amount {int}', async function (this: CustomWorld, expectedText: string, amount: number) {
  await expect(this.page!.getByText(expectedText, { exact: true })).toBeVisible();
  await getPaymentPlanPage(this).enterMinAmountForLateFee(amount);
});

When('I verify the text {string} and enable the toggle of plan migration?', async function (this: CustomWorld, expectedText: string) {
  await expect(this.page!.getByText(expectedText, { exact: true })).toBeVisible();
  await getPaymentPlanPage(this).enablePlanMigrationToggle();
});

When('I click on the dropdown and in the dropdown search for the plan name {string}', async function (this: CustomWorld, planName: string) {
  await getPaymentPlanPage(this).selectMigrationPlanByName(planName);
});

When('I click on the dropdown for selecting the payment plan', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickRolloverPlanDropdown();
});

Then('dropdown open I search for the plan', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).expectRolloverPlanDropdownOpen();
});

When('plan name is {string}', async function (this: CustomWorld, planName: string) {
  await getPaymentPlanPage(this).searchRolloverPlanByName(planName);
});

When('I select the payment plan', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).selectFirstRolloverPlanOption();
});

When('I (will )enter the random AR type and AR code for the late payment fee and that is not same as the setup fee and returned payment charge', async function (this: CustomWorld) {
  const excludeArType = this.getTestData('setupFeeArType');
  const excludeArCode = this.getTestData('setupFeeArCode');
  const { arType, arCode } = CodeManager.getRandomArCombinationExcluding(excludeArType, excludeArCode);

  console.log(`Using AR type ${arType} and AR code ${arCode} for late payment fee`);
  await getPaymentPlanPage(this).enterArTypeAndCodeForLateFee(arType, arCode);
});

// --- Validate & Activate Step ---

When('I check the checkbox of the Credit card', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).checkPaymentMethodCheckbox('Credit Card');
});

When('I select the checkbox of the {string}', async function (this: CustomWorld, label: string) {
  await getPaymentPlanPage(this).checkPaymentMethodCheckbox(label);
});

When('I select the {string} from the dropdown of {string}', async function (this: CustomWorld, value: string, _dropdownLabel: string) {
  await getPaymentPlanPage(this).selectPaymentMethodTypeDropdown(value);
});

When('I check on the eye button of the payment plan agreement and verify the text {string}', async function (this: CustomWorld, expectedText: string) {
  await getPaymentPlanPage(this).clickEyeButtonAndVerifyText(expectedText);
});

When('I check on the close button of the terms and conditions', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickCloseTermsAndConditionsButton();
});

// --- Payment Plan List Page ---

Then('I should redirect to payment plan page verify the url contains {string}', async function (this: CustomWorld, path: string) {
  await getPaymentPlanPage(this).verifyRedirectedToPaymentPlansPage(path);
});

When('I click on the cross button of the online filter', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickStatusFilterTagCloseIcon();
});

When('I click in the filter field', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickStatusFilter();
});

Then('drop down should be displayed and I select the {string} from the dropdown', async function (this: CustomWorld, value: string) {
  await getPaymentPlanPage(this).selectStatusFilterOption(value);
});

When('I click on the Apply button', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickApplyFilterButton();
});

When('I verify the payment plan name {string} is displayed in the table', async function (this: CustomWorld, _planName: string) {
  // The literal from the feature step ("Automation Plan Charges") is the Worksheet Items
  // charge name, not what's shown in this grid. The grid's Plan Description column instead
  // carries "Automation Plan Description {index}" — use the exact value stored at creation
  // time so this run's row is matched uniquely, since old runs leave same-prefix rows behind.
  const planName = this.getTestData('planName');
  await getPaymentPlanPage(this).verifyPlanNameDisplayedInTable(planName);
});

When('I active the switch button to active the payment plan', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).activateSwitchForVerifiedPlan();
});

Then('I click on the cross button in the filter', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickStatusFilterTagCloseIcon();
});

When('I click in the filter', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickStatusFilter();
});

When('I select the online from the dropdown', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).selectStatusFilterOption('Online');
});

Then('I verify the status of the payment plan is {string}', async function (this: CustomWorld, expectedStatus: string) {
  await getPaymentPlanPage(this).verifyStatusOfVerifiedPlan(expectedStatus);
});

// Same sequence as the 12-step activation block in Tier A, collapsed into one step.
When('I activate the payment plan and verify it is {string}', async function (this: CustomWorld, expectedStatus: string) {
  const paymentPlanPage = getPaymentPlanPage(this);
  const planName = this.getTestData('planName');

  await paymentPlanPage.clickStatusFilterTagCloseIcon();
  await paymentPlanPage.clickStatusFilter();
  await paymentPlanPage.selectStatusFilterOption('Offline ');
  await paymentPlanPage.clickApplyFilterButton();
  await paymentPlanPage.verifyPlanNameDisplayedInTable(planName);
  await paymentPlanPage.activateSwitchForVerifiedPlan();

  await paymentPlanPage.clickStatusFilterTagCloseIcon();
  await paymentPlanPage.clickStatusFilter();
  await paymentPlanPage.selectStatusFilterOption('Online');
  await paymentPlanPage.clickApplyFilterButton();
  await paymentPlanPage.verifyPlanNameDisplayedInTable(planName);
  await paymentPlanPage.verifyStatusOfVerifiedPlan(expectedStatus);
});

When('I click on the submit button', async function (this: CustomWorld) {
  await getPaymentPlanPage(this).clickSubmitButton();
});

// --- Cleanup steps (used by cleanupPaymentPlans.feature) ---

When('I filter the payment plans by {string}', async function (this: CustomWorld, status: string) {
  await getPaymentPlanPage(this).applyStatusFilter(status);
});

When('I select the {string} from the status filter dropdown', async function (this: CustomWorld, status: string) {
  const page = getPaymentPlanPage(this);
  // Clear any existing filter tags before selecting a new one
  while (await page.isStatusFilterTagVisible()) {
    await page.clickStatusFilterTagCloseIcon();
  }
  await page.clickStatusFilter();
  await page.selectStatusFilterOption(status);
});

When('I delete all plans starting with {string}', { timeout: executionConfig.defaultTimeout * 20 }, async function (this: CustomWorld, prefix: string) {
  await getPaymentPlanPage(this).deleteAllPlansMatchingPrefix(prefix);
});