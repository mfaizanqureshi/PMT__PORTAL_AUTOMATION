import { Page, Locator, expect } from '@playwright/test';
import { BasePage } from './BasePage';

// The instant-pay page (i-pay.paymytuition.com) uses Kendo comboboxes/textboxes for
// most fields and Paysafe HOSTED fields for the card number, expiry and CVV — each a
// cross-origin iframe inside the parent divs #card-number, #expiry-date and #cvv.
export class InstantPaymentPage extends BasePage {
  private countryInput: Locator;
  private paymentMethodInput: Locator;
  private nameOnCardInput: Locator;
  private payNowButton: Locator;
  private cancelButton: Locator;

  constructor(page: Page) {
    super(page);
    this.countryInput = page.locator('#country input[role="combobox"]');
    this.paymentMethodInput = page.locator('#paymentMethod input[role="combobox"]');
    this.nameOnCardInput = page.locator('#name-on-card input.k-input-inner');
    this.payNowButton = page.getByRole('button', { name: 'Pay Now' });
    this.cancelButton = page.getByRole('button', { name: 'Cancel' });
  }

  // Selects a value from a Kendo combobox: click to open, then pick the matching item.
  private async selectFromCombobox(input: Locator, value: string): Promise<void> {
    await input.click();
    await input.fill(value);
    const option = this.page.locator('kendo-popup li.k-list-item', { hasText: value }).first();
    await option.waitFor({ state: 'visible' });
    await option.click();
  }

  // Country can be pre-defaulted per institute (e.g. moderncampus defaults to Canada).
  // Only pick one when the field is empty, and tolerate the desired option not existing.
  async selectCountry(country: string): Promise<void> {
    const current = (await this.countryInput.inputValue().catch(() => '')).trim();
    if (current) {
      console.log(`Country already set to "${current}" - keeping it.`);
      return;
    }
    await this.selectFromCombobox(this.countryInput, country).catch(() => {
      console.log(`Could not select country "${country}" - leaving the default.`);
    });
  }

  // Some institutes (e.g. gbcinstant) show multiple payment tabs — CARD PRESENT,
  // DEBIT / CREDIT CARD, EFT — and open on CARD PRESENT ("unavailable"). Click the
  // DEBIT / CREDIT CARD tab so the card form + method combobox render. Single-method
  // institutes have no such tab, so this is a no-op there.
  async ensureCardPaymentTab(): Promise<void> {
    // Card form already shown (single-method institutes like moderncampus / CR-ELL).
    if (await this.paymentMethodInput.isVisible().catch(() => false)) {
      return;
    }
    // Otherwise click the "Debit / Credit Card" tab/tile to reveal the card form.
    const tab = this.page.getByText(/Debit\s*\/\s*Credit Card/i).first();
    if ((await tab.count()) > 0) {
      await tab.click();
    }
    await this.paymentMethodInput.waitFor({ state: 'visible', timeout: 30000 });
  }

  // Payment method is also often pre-defaulted. Keep it if it already names a card
  // type (contains the desired keyword); otherwise pick the requested one.
  async selectPaymentMethod(method: string): Promise<void> {
    await this.ensureCardPaymentTab();
    const current = (await this.paymentMethodInput.inputValue().catch(() => '')).trim();
    if (current && current.toLowerCase().includes(method.toLowerCase())) {
      console.log(`Payment method already set to "${current}" - keeping it.`);
      return;
    }
    await this.selectFromCombobox(this.paymentMethodInput, method);
  }

  // Types into one Paysafe hosted iframe (card number / expiry / cvv). Selecting the
  // payment method re-initialises Paysafe, which can leave a stale (hidden) iframe
  // beside the live one — so always target the VISIBLE iframe in the container.
  private async typeInPaysafeField(containerId: string, value: string): Promise<void> {
    const iframeEl = this.page.locator(`#${containerId} iframe`).filter({ visible: true }).last();
    await iframeEl.waitFor({ state: 'visible' });
    const input = iframeEl.contentFrame().locator('input').first();
    await input.waitFor({ state: 'visible' });
    await input.click();
    await input.fill('');
    await input.pressSequentially(value, { delay: 60 });
  }

  async fillCardDetails(name: string, cardNumber: string, expiry: string, cvv: string): Promise<void> {
    await this.nameOnCardInput.waitFor({ state: 'visible' });
    await this.nameOnCardInput.click();
    await this.nameOnCardInput.fill(name);

    // Let Paysafe finish re-initialising its hosted fields after the method change.
    await this.page.locator('#card-number iframe').filter({ visible: true }).last().waitFor({ state: 'visible' });
    await this.page.waitForTimeout(1500);

    await this.typeInPaysafeField('card-number', cardNumber.replace(/\s/g, ''));
    await this.typeInPaysafeField('expiry-date', expiry);
    await this.typeInPaysafeField('cvv', cvv.replace(/\D/g, ''));
  }

  // Fills a Kendo textbox located by its input placeholder.
  private async fillByPlaceholder(placeholder: string, value: string): Promise<void> {
    const input = this.page.locator(`input[placeholder="${placeholder}"]`).first();
    await input.waitFor({ state: 'visible' });
    await input.click();
    await input.fill(value);
  }

  async fillPayerDetails(payer: {
    firstName: string;
    lastName: string;
    email: string;
    phone: string;
    address: string;
    postal: string;
    state: string;
  }): Promise<void> {
    await this.fillByPlaceholder('Enter First Name', payer.firstName);
    await this.fillByPlaceholder('Enter Last Name', payer.lastName);
    await this.fillByPlaceholder('Enter Email', payer.email);
    await this.fillByPlaceholder('Enter Phone No', payer.phone);
    await this.fillByPlaceholder('Enter Address', payer.address);
    await this.fillByPlaceholder('Enter Zip/Postal Code', payer.postal);
    await this.fillByPlaceholder('Enter State/Province', payer.state);
  }

  async clickPayNow(): Promise<void> {
    // Give the hosted card fields a moment to finish validating after the last keystroke.
    await this.page.waitForTimeout(1000);
    await this.payNowButton.scrollIntoViewIfNeeded();
    await expect(this.payNowButton).toBeEnabled();
    await this.payNowButton.click();
  }

  // After Pay Now a confirmation popup appears with a "Confirm" submit button.
  async confirmPayment(): Promise<void> {
    const confirmButton = this.page.getByRole('button', { name: 'Confirm' }).first();
    await confirmButton.waitFor({ state: 'visible' });
    await confirmButton.scrollIntoViewIfNeeded();
    await confirmButton.click();
  }

  // Reads the "REFERENCE ID" value (e.g. "CRE-5158385") from the receipt page.
  // The receipt shows the ID while "Payment Processing..." then redirects to the
  // SuccessCallBckURL — so poll fast and grab the ID inside that window, before the
  // redirect navigates away.
  async getReferenceId(timeoutMs = 90000): Promise<string> {
    const deadline = Date.now() + timeoutMs;
    while (Date.now() < deadline) {
      const bodyText = await this.page.locator('body').innerText().catch(() => '');
      const match = bodyText.match(/REFERENCE ID\s*\n\s*([A-Za-z0-9-]+)/i);
      if (match) {
        return match[1].trim();
      }
      await this.page.waitForTimeout(250);
    }
    throw new Error('Could not read REFERENCE ID from the receipt page before it redirected.');
  }
}
