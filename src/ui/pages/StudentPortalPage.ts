import { Page , Locator, expect } from '@playwright/test';
import { BasePage } from './BasePage';

export class StudentPortalPage extends BasePage{
    private studentIDInput: Locator
    private continueButton: Locator
    private totalAmountVlaue: Locator
    private paymentCenterTab: Locator
    private enrollbutton: Locator
    private termInput: Locator
    private planRow(planName: string):Locator{
        return this.page.getByRole('row').filter({hasText: planName});
    }
    private detailsPopupTitle: Locator
    private detailsPopupCloseButton: Locator
    private scholarshipAmountInput: Locator
    private grantAmountInput: Locator
    private calculateButton: Locator
    private nextButton: Locator
    private installmentRow(installmentNumber: number):Locator{
        // Matching hasText against the whole row fails: adjacent cells' text gets
        // concatenated with no separator ("Installment 110-12-2026"), so a trailing
        // \b after the number never lands on an actual word boundary. Match the
        // Description cell's own exact text instead, then find its enclosing row.
        return this.page.locator('tr').filter({
            has: this.page.getByText(new RegExp(`^Installment\\s${installmentNumber}$`)),
        });}
    private noButton: Locator
    private yesButton: Locator
    private paymentMethodDropdown: Locator
    private firstNameInput: Locator
    private lastNameInput: Locator
    private provinceStateDropdown: Locator


constructor(page: Page){
    super(page);
    this.studentIDInput = page.getByRole('textbox', { name: 'Enter Student ID' });
    this.continueButton = page.getByRole('button',{name: 'Continue'});
    this.paymentCenterTab = page.locator('[role="tab"]:visible', { hasText: 'PAYMENT CENTER' }).first();
    this.enrollbutton = page.getByRole('button',{name: 'ENROLL IN PAYMENT PLAN'});
    this.totalAmountVlaue = page.getByTestId('TBD');
    this.termInput = page.locator('#SelectTerm input[role="combobox"]');
    this.detailsPopupTitle = page.locator('.modal-title');
    this.detailsPopupCloseButton = page.getByRole('button',{name: 'Close'});
    this.scholarshipAmountInput = page.locator('#maxEstimatedScholarshipAmount input');
    this.grantAmountInput = page.locator('#maxEstimatedGrantAmount input');
    this.calculateButton = page.getByRole('button', { name: 'Calculate' });
    this.nextButton = page.getByRole('button', { name: 'NEXT', exact: true });
    this.noButton = page.getByRole('button',{name: 'No', exact: true});
    this.yesButton = page.getByRole('button',{name: 'Yes', exact: true});
    this.paymentMethodDropdown = page.locator('kendo-combobox[formcontrolname="paymentMethod"] input[role="combobox"]');
    this.firstNameInput = page.locator('#firstName input');
    this.lastNameInput = page.locator('#lastName input');
    this.provinceStateDropdown = page.locator('#payerState input[role = "combobox"]');

}

async enterStudnetID(studentID: string): Promise<void>{
    await this.studentIDInput.fill(studentID);
}

async clickContinue(): Promise<void>{
    await this.continueButton.click();
 }

 async getTotalAmount(): Promise<string>{
    return await this.totalAmountVlaue.innerText();
 }
async getPaymentCenterTabHeading(): Promise<string>{
    return (await this.paymentCenterTab.innerText()).trim();
}

async isPaymentCenterTabSelected(): Promise<boolean>{
    return (await this.paymentCenterTab.getAttribute('aria-selected')) === 'true';
}
async waitForPaymentDetailsVisible(): Promise<void>{
    await this.paymentCenterTab.waitFor({state: 'visible'});
}
async clickEnrollButton(): Promise<void> {
    await this.enrollbutton.click();
}
async selectTerm(termName: string): Promise<void> {
  await this.termInput.click();
  await this.termInput.fill(termName);
  await this.page.getByRole('option', { name: termName }).click();
}

async isPlanListed(planName: string): Promise<boolean>{
    return await this.planRow(planName)
      .waitFor({ state: 'visible' })
      .then(() => true)
      .catch(() => false);
}

async clickSelectButtonForPlan(planName: string): Promise<void> {
  await this.planRow(planName).getByRole('button', { name: 'Select' }).click();
}

async clickDetailsButtonForPlan(planName: string): Promise<void> {
  await this.planRow(planName).getByRole('button', { name: 'Details' }).click();
}

async getDetailsPopupTitle(): Promise<string>{
    return (await this.detailsPopupTitle.textContent()??'').trim();
}
async closeDetailsPopup(): Promise<void>{
    await this.detailsPopupCloseButton.click();
}
async enterScholarshipAmount(amount: string): Promise<void>{
    await this.scholarshipAmountInput.fill(amount);
}
async enterGrantAmount(amount: string): Promise<void>{
    await this.grantAmountInput.fill(amount);
}
// Min/max Estimated plans require an "Estimated Amount" (between the plan's min and max)
// before Calculate. Target the input tied to the "Estimated Amount" label so it doesn't hit
// the Setup fee / Down payment boxes (all three share the "$0.00" placeholder).
async enterEstimatedAmount(amount: string): Promise<void>{
    const input = this.page
        .getByText('Estimated Amount', { exact: false })
        .first()
        .locator('xpath=following::input[1]');
    await input.scrollIntoViewIfNeeded().catch(() => undefined);
    await input.click();
    await input.fill(amount);
    await input.press('Tab');
}
async clickCalculate(): Promise<void>{
await this.calculateButton.click();
}
async checkInstallmentCheckbox(installmentNumber: number): Promise<void> {
  const row = this.installmentRow(installmentNumber);
  await row.waitFor({ state: 'visible' });
  const checkbox = row.locator('input[type="checkbox"]').first();
  if (await checkbox.isChecked().catch(() => false)) return;
  // Styled kendo checkbox: the real <input> is visually hidden, so a plain .check() hangs
  // on the actionability (visible/stable) wait. Force it, and fall back to clicking the
  // associated label/wrapper if the force-check didn't toggle it.
  await checkbox.check({ force: true }).catch(() => undefined);
  if (!(await checkbox.isChecked().catch(() => false))) {
    const id = await checkbox.getAttribute('id');
    if (id) {
      await row.locator(`label[for="${id}"]`).first().click().catch(() => undefined);
    } else {
      await row.locator('.k-checkbox-label, label').first().click().catch(() => undefined);
    }
  }
}

async clickNext(): Promise<void> {
  // Case-insensitive ("NEXT"), first visible match, and wait for it to render/enable -
  // the wizard re-renders between steps, so a bare strict click can race or clash.
  const next = this.page.getByRole('button', { name: /^\s*next\s*$/i }).first();
  await next.waitFor({ state: 'visible' });
  await next.click();
}

async verifyTextVisible(expectedText: string): Promise<void> {
  await expect(this.page.getByText(expectedText, { exact: true })).toBeVisible();
}

async selectYesRadioFor(label: string): Promise<void>{
    await this.page.getByRole('radio',{ name: label }).click();
}

async clickNoButton(): Promise<void>{
    await this.noButton.click();
}

async clickYesButton(): Promise<void>{
    // The "Are you sure?" confirmation modal animates in and its button reads "YES".
    // Wait for a VISIBLE, case-insensitive Yes (first match) before clicking, so the click
    // doesn't race the popup or miss on exact-case "Yes" vs "YES".
    const yes = this.page.getByRole('button', { name: /^\s*yes\s*$/i }).first();
    await yes.waitFor({ state: 'visible' });
    await yes.click();
}
async clickPaymentMethodDropdown(): Promise<void>{
    // The "Select Payment Method" dropdown is a kendo widget whose exact component varies by
    // screen. Open it via its placeholder input; if the list doesn't open, click the arrow.
    const byPlaceholder = this.page.locator('input[placeholder="Select Payment Method"]').first();
    if (await byPlaceholder.isVisible().catch(() => false)) {
        await byPlaceholder.click();
    } else {
        await this.paymentMethodDropdown.click();
    }
    await this.page.waitForTimeout(500);
    const listOpen = await this.page
        .locator('kendo-popup, .k-animation-container, ul[role="listbox"]')
        .first()
        .isVisible()
        .catch(() => false);
    if (!listOpen) {
        await this.page
            .locator('kendo-combobox .k-select, kendo-dropdownlist .k-select, .k-dropdown-wrap .k-select, .k-icon.k-i-arrow-s')
            .first()
            .click()
            .catch(() => undefined);
    }
}

async selectPaymentMethodValue(value: string): Promise<void> {
  const option = this.page.getByRole('option', { name: value }).first();
  await option.waitFor({ state: 'visible' });
  await option.click();
}

async enterFirstName(firstName: string): Promise<void>{
    await this.firstNameInput.fill(firstName);
}

async waitForPopupVisible(): Promise<void> {
  await this.detailsPopupTitle.waitFor({ state: 'visible' });
}

async enterLastName(lastName: string): Promise<void>{
    await this.lastNameInput.fill(lastName)
}

async clickProvinceStateDropdown(): Promise<void> {
  await this.provinceStateDropdown.click();
}
}
