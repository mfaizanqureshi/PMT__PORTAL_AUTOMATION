import { Page, Locator, expect } from '@playwright/test';
import { BasePage } from './BasePage';

export interface ExpectedReview {
  amountCad: string;      // "Institution will receive" - what was typed on step 1
  country: string;
  method: string;         // "You selected ..."
  payerName: string;
  payerEmail: string;
  studentId: string;
  paymentInformation: string;
}

// Pay Now step 4 "Confirm & Pay": read-only review of everything entered, then CONFIRM.
// Reviews the data, then clickConfirm() submits the payment request.
export class ConfirmPayPage extends BasePage {
  private readonly review: Locator;

  constructor(page: Page) {
    super(page);
    this.review = page.locator('.all-pages-space');
  }

  async waitUntilVisible(): Promise<void> {
    await expect(this.page.locator('.k-step-current .stepper-text')).toHaveText('Confirm & Pay');
    await expect(this.page.getByRole('button', { name: /^confirm$/i })).toBeVisible();
  }

  async reviewText(): Promise<string> {
    return (await this.review.innerText()).replace(/\s+/g, ' ').trim();
  }

  // 1234.5 -> "1,234.50" as the page prints it
  static formatAmount(amount: string): string {
    return Number(amount).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  }

  // Every value entered earlier must appear on the review page
  async verifyReview(expected: ExpectedReview): Promise<void> {
    await this.waitUntilVisible();
    const text = await this.reviewText();
    const checks: [string, string][] = [
      ['institution amount', `${ConfirmPayPage.formatAmount(expected.amountCad)} CAD`],
      ['country', expected.country],
      ['payment method', expected.method],
      ['payer name', expected.payerName],
      ['payer email', expected.payerEmail],
      ['student ID', expected.studentId],
      ['payment information', expected.paymentInformation],
    ];
    const missing = checks.filter(([, value]) => !text.includes(value)).map(([label, value]) => `${label} "${value}"`);
    expect(missing, `Review page is missing: ${missing.join('; ')}\n${text}`).toEqual([]);
  }

  // "You will send 78.00 USD" - must be a positive amount
  async amountToSend(): Promise<string> {
    const match = (await this.reviewText()).match(/You will send\s+([\d,]+\.\d{2}\s+[A-Z]{3})/);
    if (!match) {
      throw new Error('"You will send" amount not found on the review page');
    }
    return match[1];
  }

  async clickConfirm(): Promise<void> {
    await this.page.getByRole('button', { name: /^confirm$/i }).click();
  }
}
