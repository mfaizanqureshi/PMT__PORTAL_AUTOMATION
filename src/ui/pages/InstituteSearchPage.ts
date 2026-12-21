import { Page, Locator, expect } from '@playwright/test';
import { BasePage } from './BasePage';

// Public "Search institute" autocomplete (kendo-autocomplete, formcontrolname=SearchUniversity).
export class InstituteSearchPage extends BasePage {
  private readonly searchInput: Locator;
  private readonly resultCards: Locator;
  private readonly countryCombo: Locator;
  private selectedInstitute?: string;

  constructor(page: Page) {
    super(page);
    this.searchInput = page.locator('kendo-autocomplete[formcontrolname="SearchUniversity"] input[role="combobox"]');
    this.countryCombo = page.locator('kendo-combobox[formcontrolname="country"]');
    this.resultCards = page.locator('.card-content', { has: page.locator('h2.card-heading') });
  }

  // URL comes from TEST_ENV via envManager (relative path -> base URL prepended)
  async open(): Promise<void> {
    await this.navigate('/');
    await this.page.waitForLoadState('domcontentloaded');
    await this.searchInput.waitFor({ state: 'visible' });
  }

  // fill() triggers the autocomplete's input event; no per-key delay needed
  async search(term: string): Promise<void> {
    await this.searchInput.click();
    await this.searchInput.fill(term);
  }

  // The unfiltered list renders first - wait for a card matching the term, then read the list
  async resultTexts(term: string): Promise<string[]> {
    await this.resultCards.filter({ hasText: new RegExp(term, 'i') }).first().waitFor({ state: 'visible' });
    return (await this.resultCards.locator('h2.card-heading').allInnerTexts()).map(t => t.trim());
  }

  async selectInstitute(name: string): Promise<void> {
    const card = this.resultCards.filter({
      has: this.page.locator('h2.card-heading').getByText(name, { exact: true }),
    });
    await card.first().waitFor({ state: 'visible' });
    await card.first().click();
    this.selectedInstitute = name;
  }

  // Institute page's "Pay now" button (title "Make a payment at <institute>") - leads to the country form
  async clickPayNow(): Promise<void> {
    if (!this.selectedInstitute) {
      throw new Error('Select an institute before clicking Pay now.');
    }
    // #PayNowBtn is duplicated across the institute cards - the title is unique per institute
    await this.page.getByRole('button', { name: 'Pay now' }).and(
      this.page.locator(`[title="Make a payment at ${this.selectedInstitute}"]`)
    ).click();
  }

  // "What country are you paying from?" kendo-combobox - opens from its arrow, not the text input
  async openCountryDropdown(): Promise<void> {
    await this.countryCombo.locator('.k-select').click();
    await expect(this.countryCombo.locator('input[role="combobox"]')).toHaveAttribute('aria-expanded', 'true');
  }

  async countryOptions(): Promise<string[]> {
    const options = this.page.locator('kendo-popup').getByRole('option');
    await options.first().waitFor({ state: 'visible' });
    return (await options.allInnerTexts()).map(t => t.trim());
  }

  async selectCountry(country: string): Promise<void> {
    await this.page.locator('kendo-popup').getByRole('option', { name: country, exact: true }).click();
    await expect(this.countryCombo.locator('input[role="combobox"]')).toHaveValue(country);
  }
}
