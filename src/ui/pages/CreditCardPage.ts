import { Page, Locator, expect } from '@playwright/test';
import { BasePage } from './BasePage';
import { executionConfig } from '../../config/executionConfig';

export class CreditCardPage extends BasePage {
    private makePaymentButton: Locator
    private payNowButton: Locator
    private paymentMethodDropdown: Locator
    private selectedChargeLabel?: string

constructor(page: Page) {
    super(page);
    this.makePaymentButton = page.getByRole('button', { name: 'Make Payment', exact: true });
    this.payNowButton = page.getByRole('button', { name: 'PAY NOW', exact: true });
    this.paymentMethodDropdown = page.locator('kendo-combobox[formcontrolname="paymentMethod"] input[role="combobox"]');
}

// After a payment response the next row starts from the PAYMENT CENTER tab.
// If the DEBIT CARD modal is still open (e.g. after a gateway rejection), close it first.
async openPaymentCenter(): Promise<void> {
    const overlay = this.page.locator('.k-overlay');
    if (await overlay.isVisible().catch(() => false)) {
        const cancelBtn = this.page.locator('kendo-dialog-actions button:has-text("Cancel"), kendo-dialog button:has-text("Cancel")').first();
        const closeBtn = this.page.locator('kendo-dialog .k-dialog-close, kendo-dialog [aria-label="Close"]').first();
        if (await cancelBtn.isVisible().catch(() => false)) {
            await cancelBtn.click();
        } else if (await closeBtn.isVisible().catch(() => false)) {
            await closeBtn.click();
        }
        await overlay.waitFor({ state: 'hidden' }).catch(() => {});
    }
    await this.page.locator('h1.tabing-text', { hasText: 'PAYMENT CENTER' }).click();
    // Mid-flow screens (e.g. Make Payment with PAY NOW disabled) ignore the tab click - reload instead
    const ready = await this.makePaymentButton
        .waitFor({ state: 'visible', timeout: executionConfig.rowRetryTimeout })
        .then(() => true)
        .catch(() => false);
    if (!ready) {
        await this.page.reload({ waitUntil: 'domcontentloaded' });
        await this.page.locator('h1.tabing-text', { hasText: 'PAYMENT CENTER' }).click();
        await this.makePaymentButton.waitFor({ state: 'visible' });
    }
}

async verifyPayNowDisabled(): Promise<void> {
    await expect(this.payNowButton).toBeDisabled();
}

async verifyNextDisabled(): Promise<void> {
    await expect(this.page.getByRole('button', { name: /^\s*next\s*$/i }).first()).toBeDisabled();
}

async clickMakePayment(): Promise<void> {
    await this.makePaymentButton.click();
}

// Every balance line is its own row with a checkbox (left) and an "Enter Amount" box
// (right) - always scope to the row, the page has many of both.
private chargeRow(labelText: string): Locator {
    return this.page.getByRole('row').filter({ hasText: labelText });
}

async selectChargeCheckbox(labelText: string): Promise<void> {
    const row = this.chargeRow(labelText);
    await row.waitFor({ state: 'visible' });
    const checkbox = row.locator('input[type="checkbox"]');
    await checkbox.check();
    await expect(checkbox).toBeChecked();
    this.selectedChargeLabel = labelText;
}

// Kendo numeric box - commits the typed value on blur, so Tab out after filling.
// Targets the row ticked by selectChargeCheckbox().
async enterChargeAmount(amount: string): Promise<void> {
    if (!this.selectedChargeLabel) {
        throw new Error('Select a charge checkbox before entering the amount.');
    }
    const amountInput = this.chargeRow(this.selectedChargeLabel).getByRole('spinbutton');
    await amountInput.click();
    await amountInput.fill(amount);
    await amountInput.press('Tab');
}

async clickPayNow(): Promise<void> {
    await this.payNowButton.click();
}

// Kendo combobox opens reliably from its arrow, not from a click in the text input
async clickPaymentMethodDropdown(): Promise<void> {
    await this.page.locator('kendo-combobox[formcontrolname="paymentMethod"] .k-select').click();
}

// Items read "<method> (<fee>)", e.g. "Credit Card - Moneris (10% FEE)", and
// "Credit Card (2.5% FEE)" shares a prefix - so match the name exactly with only
// an optional fee suffix allowed.
async selectPaymentMethod(method: string): Promise<void> {
    const escaped = method.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    await this.page.getByRole('option', { name: new RegExp(`^\\s*${escaped}\\s*(\\(.*\\))?\\s*$`) }).click();
    // Value can carry non-breaking spaces - compare with whitespace normalized
    const normalize = (text: string) => text.replace(/\s+/g, ' ').trim();
    await expect.poll(async () => normalize(await this.paymentMethodDropdown.inputValue())).toBe(normalize(method));
}

// Saved payment option by its name - the radio's title is "Select payment option <name>"
async selectPaymentOption(name: string): Promise<void> {
    const radio = this.page.locator(`input[name="paymentOption"][title="Select payment option ${name}"]`).first();
    await radio.check();
    await expect(radio).toBeChecked();
}

// Saved payment options are cards; the default one carries a "default" badge
async selectDefaultPaymentOption(): Promise<void> {
    const defaultCard = this.page.locator('kendo-card').filter({ has: this.page.locator('.defaultBedge') });
    const radio = defaultCard.locator('input[name="paymentOption"]');
    await radio.check();
    await expect(radio).toBeChecked();
}

// PAY NOW processes for a few seconds before the decline shows. Don't wait for the
// Make Payment page here - it can sit on its loader until PAYMENT CENTER is clicked
// (openPaymentCenter). waitFor() uses the context timeout from .env, unlike
// expect()'s fixed 5s default.
async verifyErrorMessage(expectedError: string): Promise<void> {
    await this.page.getByText(expectedError).first().waitFor({ state: 'visible' });
}

// Success screen shown after an approved PAY NOW. waitFor() uses the context timeout
// from .env (same reasoning as verifyErrorMessage), no hardcoded wait.
// PROVISIONAL LOCATOR: confirm/replace the success text and confirmation-number locator
// from one real approved payment before trusting this at scale (see plan verification).
async verifyPaymentApproved(): Promise<void> {
    const success = this.page.getByText(
        /transaction created successfully|payment (was )?successful|successfully processed|transaction (is )?approved|payment approved|thank you for your payment/i
    ).first();
    // Fail fast with the gateway's own message instead of waiting out the timeout
    const errorToast = this.page.locator('#toast-container .toast-error').first();
    await success.or(errorToast).first().waitFor({ state: 'visible' });
    if (await errorToast.isVisible()) {
        throw new Error(`Payment was not approved: "${(await errorToast.innerText()).trim()}"`);
    }
}

// Invalid card: ADD must not save it - the dialog stays open with a field error or an error toast.
async verifyCardRejected(): Promise<string> {
    const fieldError = this.page.locator('kendo-dialog span.errorMsg').filter({ hasText: /\S/ }).first();
    const errorToast = this.page.locator('#toast-container .toast-error').first();
    const shown = fieldError.or(errorToast).first();
    await shown.waitFor({ state: 'visible' });
    await expect(this.page.locator('kendo-dialog').first()).toBeVisible();
    return (await shown.innerText()).trim();
}

// ---------------------------------------------------------------------------
// Payment Options management: delete all saved cards so the ADD NEW form
// always appears, ensuring every scenario starts with a clean slate.
// ---------------------------------------------------------------------------

async deleteAllSavedPaymentOptions(): Promise<void> {
    const deleteButtons = this.page.locator('kendo-card button[title*="Delete"], kendo-card .fa-trash, kendo-card .k-i-trash, kendo-card button:has(.fa-trash-alt), kendo-card button:has(img[alt*="delete"]), kendo-card button:has(span.trash-icon)');
    // Broader fallback: any bin/trash button inside the Active Payment Options section
    const trashButtons = this.page.locator('.active-payment-options button, kendo-card button').filter({
        has: this.page.locator('img[src*="trash"], img[src*="delete"], .fa-trash, .fa-trash-alt, .k-i-trash, span[class*="trash"]')
    });
    const allTrash = (await deleteButtons.count()) > 0 ? deleteButtons : trashButtons;
    let count = await allTrash.count();
    while (count > 0) {
        await allTrash.first().click();
        const yesButton = this.page.getByRole('button', { name: /^\s*yes\s*$/i }).first();
        await yesButton.waitFor({ state: 'visible' });
        await yesButton.click();
        await this.page.waitForTimeout(500);
        count = await allTrash.count();
    }
}

async clickAddNewPaymentOption(): Promise<void> {
    const addNew = this.page.getByRole('button', { name: 'ADD NEW' });
    await addNew.waitFor({ state: 'visible' });
    await addNew.click();
}

async selectCardType(cardType: string): Promise<void> {
    const option = this.page.locator('.modal-body, .k-dialog, [role="dialog"]')
        .getByText(cardType, { exact: true }).first();
    await option.waitFor({ state: 'visible' });
    await option.click();
}

// ---------------------------------------------------------------------------
// Enroll-flow card payment: when a student has NO saved card, picking a card
// method opens an "Add Payment Method" form (billing first, then card fields
// render). These address the kendo inputs by their exact placeholders.
// ---------------------------------------------------------------------------

// Billing renders as soon as the card method is chosen. Required fields are marked *.
async fillCardBillingDetails(): Promise<void> {
    // When the student already has a saved card, selecting the method shows the saved option
    // directly - NO add-card modal. Detect that and skip (the saved option is selected later).
    const firstName = this.page.locator('input[placeholder="First name*"]');
    const onAddForm = await firstName
        .waitFor({ state: 'visible', timeout: executionConfig.rowRetryTimeout })
        .then(() => true)
        .catch(() => false);
    if (!onAddForm) {
        console.log('ℹ️ Add-card form not shown (card already saved) - skipping billing fill.');
        return;
    }
    const fill = async (placeholder: string, value: string) => {
        const input = this.page.locator(`input[placeholder="${placeholder}"]`).first();
        await input.click();
        await input.fill(value);
    };
    const pickCombo = async (placeholder: string, option: RegExp) => {
        const combo = this.page.locator(`input[placeholder="${placeholder}"]`).first();
        await combo.click();
        await this.page.getByRole('option', { name: option }).first().click();
    };
    await fill('First name*', 'Test');
    await fill('Last name*', 'Student');
    await pickCombo('Select country*', /United States/i);
    await fill('Address 1*', '251 N Main St');
    await fill('City*', 'Cedarville');
    await pickCombo('Province/State*', /Ohio/i);
    await fill('Postal/ZIP code*', '45314');
    await fill('Email address*', 'qa.automation.test@example.com');
    const phone = this.page.locator('#phone');
    if (await phone.isVisible()) {
        await phone.fill('5135551234');
    }
    await fill('Enter Nickname*', 'QA Visa Test');
}

// NMI card fields (number, expiry, CVV) live inside cross-origin CollectJS iframes
// from secure.networkmerchants.com. Only "Name on Card" is a regular page input.
// Moneris fields are regular kendo-masked inputs on the page itself.
async enterCardDetails(cardNumber: string, expiry: string, cvv: string): Promise<void> {
    // Card Details section loads AFTER billing/personal details. The first signal
    // that it's ready is the "Name on Card" field (#nameOnCard) becoming visible.
    const nameField = this.page.locator('#nameOnCard input.k-input').first();
    const nameVisible = await nameField
        .waitFor({ state: 'visible', timeout: executionConfig.allRowsRetryTimeout })
        .then(() => true)
        .catch(() => false);
    if (!nameVisible) {
        console.log('ℹ️ Card fields not shown (card already saved) - skipping card entry.');
        return;
    }

    // Fill Name on Card first
    await nameField.click();
    await nameField.fill('');
    await nameField.pressSequentially('Test Student', { delay: 45 });

    // Detect NMI (CollectJS iframes) vs Moneris (kendo masked inputs).
    // The iframes load a few seconds after Name on Card appears — wait for them.
    const nmiIframe = this.page.locator('#CollectJSInlineccnumber');
    const kendobox = this.page.locator('input[placeholder="Enter Card Number"]');
    const isNmi = await nmiIframe
        .waitFor({ state: 'attached', timeout: executionConfig.allRowsRetryTimeout })
        .then(() => true)
        .catch(() => false);
    const isMoneris = !isNmi && await kendobox.count().then(c => c > 0);

    if (isNmi) {
        // Wait for ALL three CollectJS iframes and their inner inputs to be ready
        const iframeIds = ['CollectJSInlineccnumber', 'CollectJSInlineccexp', 'CollectJSInlinecvv'];
        for (const id of iframeIds) {
            await this.page.locator(`#${id}`).waitFor({ state: 'attached', timeout: executionConfig.allRowsRetryTimeout });
        }
        for (const id of iframeIds) {
            const input = this.page.frameLocator(`#${id}`).locator('input').first();
            await input.waitFor({ state: 'visible', timeout: executionConfig.allRowsRetryTimeout });
        }
        // All iframe inputs ready — scroll card section into view and type
        const ccnumberDiv = this.page.locator('#ccnumber');
        await ccnumberDiv.scrollIntoViewIfNeeded();

        const typeInIframe = async (iframeId: string, value: string) => {
            const frame = this.page.frameLocator(`#${iframeId}`);
            const input = frame.locator('input').first();
            await input.click();
            await input.pressSequentially(value, { delay: 50 });
        };
        await typeInIframe('CollectJSInlineccnumber', cardNumber.replace(/\D/g, ''));
        await typeInIframe('CollectJSInlineccexp', expiry);
        await typeInIframe('CollectJSInlinecvv', cvv.replace(/\D/g, ''));
    } else {
        // Moneris kendo-masked inputs on the parent page
        const type = async (placeholder: string, value: string) => {
            const input = this.page.locator(`input[placeholder="${placeholder}"]`).first();
            await input.waitFor({ state: 'visible' });
            await input.click();
            await input.fill('');
            await input.pressSequentially(value, { delay: 45 });
        };
        await type('Enter Card Number', cardNumber.replace(/\D/g, ''));
        await type('Enter Expiry ', expiry);
        await type('Enter CVV', cvv.replace(/\D/g, ''));
    }
}

// "ADD" saves the typed card as a selectable payment option; it stays
// disabled until every required billing + card field is valid.
async clickAddPaymentMethod(): Promise<void> {
    // The ADD button inside the DEBIT CARD dialog has id="payNow".
    // Scope to the dialog to avoid hitting "ADD NEW" outside the popup.
    const addButton = this.page.locator('kendo-dialog-actions #payNow, kendo-dialog #payNow, #payNow').first();
    const present = await addButton
        .waitFor({ state: 'visible', timeout: executionConfig.rowRetryTimeout })
        .then(() => true)
        .catch(() => false);
    if (!present) {
        console.log('ℹ️ ADD button not shown (card already saved) - skipping add.');
        return;
    }
    await addButton.scrollIntoViewIfNeeded();
    await expect(addButton).toBeEnabled();
    await addButton.click();
    // On success the modal closes (overlay disappears).
    // On failure the modal stays open and an error shows (the gateway toast
    // disappears after a few seconds) — stop waiting as soon as either happens.
    const closed = this.page.locator('.k-overlay').waitFor({ state: 'hidden', timeout: executionConfig.allRowsRetryTimeout });
    const errorShown = this.page.locator('kendo-dialog span.errorMsg').filter({ hasText: /\S/ }).first()
        .or(this.page.locator('#toast-container .toast-error').first()).first()
        .waitFor({ state: 'visible', timeout: executionConfig.allRowsRetryTimeout });
    await Promise.race([closed.catch(() => {}), errorShown.catch(() => {})]);
}

// Agreement before PAY NOW: tick "I agree", then sign the pad. The agreement document
// renders in a <pdf-viewer> that has its OWN <canvas> BEFORE the signature pad, so target
// the signature-box canvas specifically (canvas.first() would sign the PDF). PAY NOW stays
// disabled until the stroke registers, so re-sign until it enables.
async acceptAgreementAndSign(): Promise<void> {
    // 1) Tick "I agree to the Terms and Conditions". It's a kendo checkbox (#iAgreeChk) - a
    //    force-check on the hidden input does NOT update the Angular form, so CLICK ITS LABEL.
    const agreeLabel = this.page.locator('label[for="iAgreeChk"]');
    if (await agreeLabel.count().catch(() => 0)) {
        await agreeLabel.click().catch(() => undefined);
    } else {
        await this.page.locator('#iAgreeChk').check({ force: true }).catch(() => undefined);
    }

    // 2) Sign the e-signature pad (present on this plan's agreement). The agreement renders the
    //    document in a <pdf-viewer> whose own <canvas> precedes the pad, so target the
    //    signature-box canvas specifically. Wait generously (it renders slowly on cold cache),
    //    scroll it into view, and re-sign until PAY NOW enables.
    const signature = this.page
        .locator('.agreement-signature-box canvas, .signature-box canvas, .signature-input-container canvas, [class*="signature"] canvas')
        .first();
    const hasSignature = await signature
        .waitFor({ state: 'visible', timeout: executionConfig.allRowsRetryTimeout })
        .then(() => true)
        .catch(() => false);
    const strokes = [
        [[0.12, 0.6], [0.28, 0.3], [0.42, 0.68], [0.58, 0.34], [0.74, 0.64], [0.88, 0.42]],
        [[0.15, 0.45], [0.35, 0.55], [0.55, 0.45], [0.75, 0.55]],
    ];
    for (let attempt = 0; attempt < 4; attempt++) {
        if (hasSignature) {
            await signature.scrollIntoViewIfNeeded().catch(() => undefined);
            const box = await signature.boundingBox();
            if (box) {
                for (const stroke of strokes) {
                    await this.page.mouse.move(box.x + box.width * stroke[0][0], box.y + box.height * stroke[0][1]);
                    await this.page.mouse.down();
                    for (const [px, py] of stroke.slice(1)) {
                        await this.page.mouse.move(box.x + box.width * px, box.y + box.height * py, { steps: 10 });
                    }
                    await this.page.mouse.up();
                    await this.page.waitForTimeout(150);
                }
            }
        }
        if (await this.payNowButton.isEnabled().catch(() => false)) {
            return;
        }
        await this.page.waitForTimeout(700);
    }
    await expect(this.payNowButton).toBeEnabled();
}

// Returns the confirmation/receipt/reference text from the success screen, or '' if the
// panel isn't found. PROVISIONAL LOCATOR: confirm from a real receipt.
async getConfirmationNumber(): Promise<string> {
    const panel = this.page.getByText(/confirmation|receipt|reference/i).first();
    if (!(await panel.isVisible().catch(() => false))) {
        return '';
    }
    return ((await panel.textContent()) ?? '').trim();
}
}
