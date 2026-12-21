import { Page, Locator, expect } from '@playwright/test';
import path from 'path';
import { BasePage } from './BasePage';

export interface PayerCommon {
  emailDomain: string;
  firstName: string;
  lastName: string;
  address1: string;
  identificationType: string;
  identificationNumber: string;
  identificationImage: string;
  identificationExpiryMonths: number; // expiry = today + N months
}

export interface PayerCountryData {
  state: string;
  city: string;
  postal: string;
  phone: string; // international format - the national format is rejected
}

// Pay Now step 2 "Payer Information", Student path.
// Two stages on the same step: (1) email + payer type + Terms, NEXT; (2) the form then
// expands with name/address/phone/ID fields, NEXT again to reach "Student Information".
export class PayerInformationPage extends BasePage {
  private readonly nextButton: Locator;
  private readonly currentStep: Locator;

  constructor(page: Page) {
    super(page);
    this.nextButton = page.getByRole('button', { name: 'NEXT', exact: true });
    this.currentStep = page.locator('.k-step-current .stepper-text');
  }

  // formcontrolname sits on the kendo wrapper for some controls and on the input for others
  private field(name: string): Locator {
    return this.page
      .locator(`input[formcontrolname="${name}"], [formcontrolname="${name}"] input`)
      .first();
  }

  async clickNext(): Promise<void> {
    await this.nextButton.click();
  }

  // Email built from the first name + a unique suffix, on a reserved domain (nothing is delivered)
  static emailFor(firstName: string, domain: string): string {
    return `${firstName.toLowerCase()}.${Date.now()}@${domain}`;
  }

  async enterEmail(email: string): Promise<void> {
    await this.field('email').fill(email);
  }

  async chooseStudentPayer(): Promise<void> {
    await this.page.locator('input[name="payerRadio"][value="student"]').check({ force: true });
  }

  async chooseSomeoneElsePayer(): Promise<void> {
    await this.page.locator('input[name="payerRadio"][value="other"]').check({ force: true });
  }

  // Parent / Family member / Friend / Other
  async selectRelationship(relationship: string): Promise<void> {
    await this.page.locator('kendo-combobox#payer .k-select').click();
    await this.page.locator('kendo-popup').getByRole('option', { name: relationship, exact: true }).click();
  }

  async acceptTerms(): Promise<void> {
    await this.page.locator('#checkbox_2').check({ force: true });
  }

  // Expiration is a masked MM-DD-YYYY box: type digits, fill() with separators does not take.
  // Computed from today so the data never goes stale.
  private expiryDigits(months: number): string {
    const d = new Date();
    d.setMonth(d.getMonth() + months);
    const mm = String(d.getMonth() + 1).padStart(2, '0');
    const dd = String(d.getDate()).padStart(2, '0');
    return `${mm}${dd}${d.getFullYear()}`;
  }

  // Name / address / phone shared by both payer types
  private async fillContactDetails(common: PayerCommon, country: PayerCountryData): Promise<void> {
    // The expanded form appears after the first NEXT
    await this.field('firstName').waitFor({ state: 'visible' });
    await this.field('firstName').fill(common.firstName);
    await this.field('lastName').fill(common.lastName);
    await this.field('address1').fill(common.address1);
    await this.field('payerState').fill(country.state);
    await this.field('payerCity').fill(country.city);
    await this.field('payerPostalZipCode').fill(country.postal);
    await this.page.locator('input#phone').fill(country.phone);
  }

  // "Identification of Student" (studentIdentfication) / "Identification of Payer" (payerIdentfication).
  // Ids such as #identficationType repeat across the two groups, so always scope to the group.
  private async fillIdentification(group: 'studentIdentfication' | 'payerIdentfication', common: PayerCommon): Promise<void> {
    const section = this.page.locator(`[formgroupname="${group}"]`);
    await section.locator('kendo-combobox .k-select').click();
    await this.page.locator('kendo-popup').getByRole('option', { name: common.identificationType, exact: true }).click();

    const expiry = section.locator('kendo-datepicker input');
    await expiry.click();
    await expiry.pressSequentially(this.expiryDigits(common.identificationExpiryMonths));
    await expiry.press('Tab');

    await section.locator('[formcontrolname="identificationNumber"] input, input[formcontrolname="identificationNumber"]').first().fill(common.identificationNumber);
    await section.locator('input[type="file"]').setInputFiles(path.resolve(common.identificationImage));
  }

  async fillStudentDetails(common: PayerCommon, country: PayerCountryData): Promise<void> {
    await this.fillContactDetails(common, country);
    await this.fillIdentification('studentIdentfication', common);
  }

  // Someone else paying: contact details are the payer's; both IDs are required
  async fillSomeoneElseDetails(common: PayerCommon, country: PayerCountryData): Promise<void> {
    await this.fillContactDetails(common, country);
    await this.fillIdentification('studentIdentfication', common);
    await this.fillIdentification('payerIdentfication', common);
  }

  // Active step in the stepper (Payment Information / Payer Information / Student Information / Confirm & Pay)
  async verifyStepActive(stepName: string): Promise<void> {
    await expect(this.currentStep).toHaveText(stepName);
  }

  async validationErrors(): Promise<string[]> {
    return (await this.page.locator('kendo-formerror').allInnerTexts()).map(t => t.trim()).filter(Boolean);
  }
}
