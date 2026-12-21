import { Given, When, Then } from '@cucumber/cucumber';
import { Page, expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';
import { CreditCardPage } from '../../../src/ui/pages/CreditCardPage';
import { LoginPage } from '../../../src/ui/pages/LoginPage';
import { PaymentPlanPage } from '../../../src/ui/pages/PaymentPlanPage';
import { StudentPortalPage } from '../../../src/ui/pages/StudentPortalPage';
import { executionConfig } from '../../../src/config/executionConfig';
import creditCardErrors from '../../../src/fixtures/creditCardErrors.json';

// Student Emulator tab opened by the first row; later rows reuse it instead of
// logging in and opening a new tab each time. Reset by the world, so kept here.
let sharedSimulatorPage: Page | undefined;
let sharedSimulatorKey: string | undefined;

// Credit card flow runs inside the Student Emulator tab
function getCreditCardPage(world: CustomWorld): CreditCardPage {
  if (!world.creditCardPage) {
    world.creditCardPage = new CreditCardPage(world.simulatorPage!);
  }
  return world.creditCardPage;
}

interface CreditCardErrorRow {
  scenarioName: string;
  targetAmount: string;
  enteredAmount: string;
  responseCode: string;
  result: 'approved' | 'declined';
  // Code has no sandbox trigger - the response is replayed (paymentResponseMockStep.ts)
  mocked?: boolean;
}

function findCreditCardRow(processor: string, scenarioName: string): CreditCardErrorRow {
  const rows = (creditCardErrors as Record<string, CreditCardErrorRow[]>)[processor];
  const row = rows?.find(r => r.scenarioName === scenarioName);
  if (!row) {
    throw new Error(`No data found for "${scenarioName}" of "${processor}" in creditCardErrors.json`);
  }
  return row;
}

Given('the student portal is open for student {string} with {string} institution {string}', async function (this: CustomWorld, studentId: string, institutionType: string, institutionName: string) {
  // Reuse only for the same student + institution - another feature file may use a different one
  const simulatorKey = `${studentId}|${institutionType}|${institutionName}`;
  if (sharedSimulatorPage && !sharedSimulatorPage.isClosed() && sharedSimulatorKey === simulatorKey) {
    this.simulatorPage = sharedSimulatorPage;
    // A failed row can leave a modal or another screen open - reset so the next row starts clean
    await getCreditCardPage(this).openPaymentCenter();
    return;
  }

  const email = process.env.TEST_USERNAME;
  const password = process.env.TEST_PASSWORD;
  if (!email || !password) {
    throw new Error('TEST_USERNAME and TEST_PASSWORD must be configured.');
  }

  const loginPage = new LoginPage(this.page!);
  await loginPage.goto();
  if (loginPage.isOnLoginForm()) {
    await loginPage.login(email, password);
  }
  await this.page!.waitForURL('**/payments*', { waitUntil: 'domcontentloaded' });

  // Dashboard: pick the institution type, then the institution, before opening the emulator.
  // This header toggle is NOT always rendered (some users/dashboards don't show the
  // Domestic/International selector at all - the Student Emulator is still reachable via the
  // side menu). So treat the whole selection as OPTIONAL: if the toggle isn't present within
  // the row-retry budget, skip it and continue instead of hanging the step.
  const typeRadio = this.page!.locator(`input[name="dataViewType"][value="${institutionType}"]`);
  const typeToggle = this.page!.locator('.togleTypeTabItem', { has: typeRadio });
  const toggleVisible = await typeToggle
    .waitFor({ state: 'visible', timeout: executionConfig.rowRetryTimeout })
    .then(() => true)
    .catch(() => false);
  if (toggleVisible) {
    const institutionDropdown = typeRadio.locator('xpath=preceding::kendo-dropdownlist[1]');
    await typeToggle.locator('label').click();
    await expect(typeRadio).toBeChecked();
    await institutionDropdown.locator('.k-dropdown-wrap').click();

    const popup = this.page!.locator('kendo-popup');
    await popup.waitFor({ state: 'visible' });
    const searchBox = popup.locator('.k-list-filter input, input.k-textbox').first();
    if (await searchBox.isVisible()) {
      await searchBox.fill(institutionName);
    }
    await popup.getByRole('option', { name: institutionName, exact: true }).click();
    await expect(institutionDropdown.locator('.k-input')).toHaveText(institutionName);
  } else {
    console.log('ℹ️ Domestic/International toggle not present - skipping institution selection; opening the emulator via the side menu.');
  }

  await new PaymentPlanPage(this.page!).clickSideMenu();
  await this.page!.getByText('Service Center', { exact: true }).click();
  await this.page!.getByText('Student Emulator', { exact: true }).click();

  const studentPortalPage = new StudentPortalPage(this.page!);
  await studentPortalPage.enterStudnetID(studentId);
  const [simulatorPage] = await Promise.all([
    this.context!.waitForEvent('page'),
    studentPortalPage.clickContinue(),
  ]);
  // 'domcontentloaded' not the default 'load' - the LiveChat iframe can hold the full load
  // event pending for minutes on QA, hanging this step on an already-usable page.
  await simulatorPage.waitForLoadState('domcontentloaded');
  // Ready when the Payment Center has rendered. Don't rely on a strict [role="tab"] match -
  // on the std simulator the "PAYMENT CENTER" label is a heading/tab-text, not role=tab -
  // so wait for that label (any element) to be visible instead.
  await simulatorPage.getByText('PAYMENT CENTER', { exact: false }).first().waitFor({ state: 'visible' });

  sharedSimulatorPage = simulatorPage;
  sharedSimulatorKey = simulatorKey;
  this.simulatorPage = simulatorPage;
});

When('I enter the amount of {string} of {string}', async function (this: CustomWorld, scenarioName: string, processor: string) {
  await getCreditCardPage(this).enterChargeAmount(findCreditCardRow(processor, scenarioName).enteredAmount);
});

Then('I should see the payment approved', async function (this: CustomWorld) {
  const creditCardPage = getCreditCardPage(this);
  await creditCardPage.verifyPaymentApproved();
  const confirmation = await creditCardPage.getConfirmationNumber();
  if (confirmation) {
    console.log(`✅ Payment approved — ${confirmation}`);
  }
});

Then('the PAY NOW button should be disabled', async function (this: CustomWorld) {
  await getCreditCardPage(this).verifyPayNowDisabled();
});

Then('the NEXT button should be disabled', async function (this: CustomWorld) {
  await getCreditCardPage(this).verifyNextDisabled();
});

Then('I should see the card is rejected', async function (this: CustomWorld) {
  const message = await getCreditCardPage(this).verifyCardRejected();
  console.log(`🚫 Card rejected — ${message}`);
});

// Each row must end on the Payment Center so the next row's MAKE PAYMENT click works.
When('I return to the Payment Center', async function (this: CustomWorld) {
  await getCreditCardPage(this).openPaymentCenter();
});

When('I click on the MAKE PAYMENT button', async function (this: CustomWorld) {
  await getCreditCardPage(this).clickMakePayment();
});

When('I Select the checbox of {string}', async function (this: CustomWorld, chargeName: string) {
  await getCreditCardPage(this).selectChargeCheckbox(chargeName);
});

When('I enter the amount {string}', async function (this: CustomWorld, amount: string) {
  await getCreditCardPage(this).enterChargeAmount(amount);
});

When('I click on the button PAY NOW', async function (this: CustomWorld) {
  await getCreditCardPage(this).clickPayNow();
});

When('I click on the PAY NOW', async function (this: CustomWorld) {
  await getCreditCardPage(this).clickPayNow();
});

When('I click on the dropdown of the Select Payment method', async function (this: CustomWorld) {
  await getCreditCardPage(this).clickPaymentMethodDropdown();
});

When('I select the payment method {string}', async function (this: CustomWorld, method: string) {
  await getCreditCardPage(this).selectPaymentMethod(method);
});

When('I select the default payment option', async function (this: CustomWorld) {
  await getCreditCardPage(this).selectDefaultPaymentOption();
});

When('I select the payment option {string}', async function (this: CustomWorld, name: string) {
  await getCreditCardPage(this).selectPaymentOption(name);
});

// --- Payment options management ---

When('I delete all saved payment options', async function (this: CustomWorld) {
  await getCreditCardPage(this).deleteAllSavedPaymentOptions();
});

When('I click on the ADD NEW button', async function (this: CustomWorld) {
  await getCreditCardPage(this).clickAddNewPaymentOption();
});

When('I select the card type {string}', async function (this: CustomWorld, cardType: string) {
  await getCreditCardPage(this).selectCardType(cardType);
});

// --- Enroll-flow: add a new card, sign the agreement, pay ---

When('I fill the card billing details', async function (this: CustomWorld) {
  await getCreditCardPage(this).fillCardBillingDetails();
});

When('I enter the card details number {string} expiry {string} cvv {string}', async function (this: CustomWorld, cardNumber: string, expiry: string, cvv: string) {
  await getCreditCardPage(this).enterCardDetails(cardNumber, expiry, cvv);
});

When('I click on the ADD button to save the card', async function (this: CustomWorld) {
  await getCreditCardPage(this).clickAddPaymentMethod();
});

When('I accept the plan agreement and sign', async function (this: CustomWorld) {
  await getCreditCardPage(this).acceptAgreementAndSign();
});

Then('I verify the error message {string}', async function (this: CustomWorld, expectedError: string) {
  await getCreditCardPage(this).verifyErrorMessage(expectedError);
});
