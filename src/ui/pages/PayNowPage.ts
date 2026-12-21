import { Page, Locator, expect } from '@playwright/test';
import { BasePage } from './BasePage';
import { executionConfig } from '../../config/executionConfig';

// Pay Now step 1 ("Payment Information") after the country is chosen:
// amount box + the per-country list of payment options.
export class PayNowPage extends BasePage {
  private readonly amountInput: Locator;
  private readonly optionRows: Locator;
  private readonly nextButton: Locator;

  constructor(page: Page) {
    super(page);
    this.amountInput = page.locator('kendo-numerictextbox[formcontrolname="amount"] input');
    this.optionRows = page.locator('.checkbox-container').filter({ has: page.locator('input[name="paymentOption"]') });
    this.nextButton = page.getByRole('button', { name: 'NEXT', exact: true });
  }

  // Random amount with 2 decimals inside the .env range - a fresh one each run so
  // repeated runs never create identical payments.
  static randomAmount(): string {
    const { payNowMinAmount: min, payNowMaxAmount: max } = executionConfig;
    const cents = Math.floor(min * 100 + Math.random() * (max - min) * 100);
    return (cents / 100).toFixed(2);
  }

  // Kendo numeric box commits on blur - Tab out. Amounts convert once committed.
  async enterAmount(amount: string): Promise<void> {
    await this.amountInput.click();
    await this.amountInput.fill(amount);
    await this.amountInput.press('Tab');
  }

  private optionRow(name: string): Locator {
    return this.optionRows.filter({ has: this.page.locator('.click-box-event > span').getByText(name, { exact: true }) });
  }

  async optionNames(): Promise<string[]> {
    await this.optionRows.first().waitFor({ state: 'attached' });
    return (await this.optionRows.locator('.click-box-event > span').allInnerTexts()).map(t => t.trim());
  }

  // "6,336.00 INR" per option, keyed by option name
  async optionAmounts(): Promise<Record<string, string>> {
    const names = await this.optionNames();
    const amounts: Record<string, string> = {};
    for (let i = 0; i < names.length; i++) {
      amounts[names[i]] = (await this.optionRows.nth(i).locator('.amount-title').innerText()).trim();
    }
    return amounts;
  }

  // The amount appears only after the entered value is converted - wait for a non-zero one
  async waitForConvertedAmounts(): Promise<void> {
    await expect(this.optionRows.first().locator('.amount-title')).not.toHaveText(/^\s*0\.00\b/);
  }

  async selectMethod(name: string): Promise<void> {
    const row = this.optionRow(name);
    await row.waitFor({ state: 'visible' });
    // The radio is visually hidden (tabindex -1); the label is the click target
    await row.locator('label').click();
  }

  async verifyMethodSelected(name: string): Promise<void> {
    await expect(this.optionRow(name).locator('input[name="paymentOption"]')).toBeChecked();
    await expect(this.nextButton).toBeEnabled();
  }
}
