import { Page, Locator, expect } from '@playwright/test';
import { BasePage } from './BasePage';
import { executionConfig } from '../../config/executionConfig';

// Pay Now step 3 "Student Information". Email / first name / last name are read-only
// (carried over from step 2) - only the student ID and the payment information are entered.
// The student ID is validated server-side against the institution's records.
export class StudentInformationPage extends BasePage {
  private readonly studentIdInput: Locator;
  private readonly paymentInfoCombo: Locator;

  constructor(page: Page) {
    super(page);
    this.studentIdInput = page.locator('input[formcontrolname="studentId"], [formcontrolname="studentId"] input').first();
    this.paymentInfoCombo = page.locator('kendo-combobox#PaymentInformation');
  }

  async enterStudentId(studentId: string): Promise<void> {
    await this.studentIdInput.waitFor({ state: 'visible' });
    await this.studentIdInput.fill(studentId);
  }

  // The list can fail to open if the click lands before its options load - retry until it shows
  async selectPaymentInformation(option: string): Promise<void> {
    const options = this.page.locator('kendo-popup').getByRole('option');
    await expect(async () => {
      if (!(await options.first().isVisible())) {
        await this.paymentInfoCombo.locator('.k-select').click();
      }
      await expect(options.first()).toBeVisible();
    }).toPass({ timeout: executionConfig.rowRetryTimeout });
    await options.filter({ hasText: option }).first().click();
    await expect(this.paymentInfoCombo.locator('input[role="combobox"]')).toHaveValue(option);
  }

  // Tries IDs from nextId() until the page accepts one (moves to Confirm & Pay). An ID that was
  // already used for a payment, or does not exist, shows a validation error - skip it and take the
  // next. Returns the accepted ID; throws after maxAttempts rejections.
  async submitFreshStudentId(nextId: () => string, maxAttempts: number, clickNext: () => Promise<void>): Promise<string> {
    const confirmStep = this.page.locator('.k-step-current .stepper-text', { hasText: 'Confirm & Pay' });
    const idError = this.page.locator('kendo-formerror').filter({ hasText: /student id/i });
    const rejected: string[] = [];

    for (let attempt = 1; attempt <= maxAttempts; attempt++) {
      const studentId = nextId();
      await this.enterStudentId(studentId);
      await clickNext();
      const outcome = await Promise.race([
        confirmStep.waitFor({ state: 'visible' }).then(() => 'accepted' as const),
        idError.first().waitFor({ state: 'visible' }).then(() => 'rejected' as const),
      ]);
      if (outcome === 'accepted') {
        return studentId;
      }
      rejected.push(studentId);
    }
    throw new Error(`No student ID was accepted after ${maxAttempts} attempts. Rejected: ${rejected.join(', ')}`);
  }
}
