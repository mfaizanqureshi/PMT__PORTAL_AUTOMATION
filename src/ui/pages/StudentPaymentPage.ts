import { Page } from '@playwright/test';
import { BasePage } from './BasePage';
import { CreditCardPage } from './CreditCardPage';

export interface StudentPayment {
  chargeLabel: string;
  amount: string;
  paymentMethod: string;
  paymentOption: string;
}

// One approved student payment from the Student Emulator, for Domestic and
// International institutions alike. Composes CreditCardPage so the locators
// live in one place; this class only owns the sequence.
export class StudentPaymentPage extends BasePage {
  private readonly card: CreditCardPage;

  constructor(page: Page, card?: CreditCardPage) {
    super(page);
    this.card = card ?? new CreditCardPage(page);
  }

  get creditCardPage(): CreditCardPage {
    return this.card;
  }

  // MAKE PAYMENT -> pick charge + amount -> PAY NOW -> method + saved option -> Next -> PAY NOW
  async makePayment(payment: StudentPayment): Promise<void> {
    await this.card.clickMakePayment();
    await this.card.selectChargeCheckbox(payment.chargeLabel);
    await this.card.enterChargeAmount(payment.amount);
    await this.card.clickPayNow();
    await this.card.clickPaymentMethodDropdown();
    await this.card.selectPaymentMethod(payment.paymentMethod);
    await this.card.selectPaymentOption(payment.paymentOption);
  }

  async verifyApproved(): Promise<string> {
    await this.card.verifyPaymentApproved();
    return this.card.getConfirmationNumber();
  }

  async backToPaymentCenter(): Promise<void> {
    await this.card.openPaymentCenter();
  }
}
