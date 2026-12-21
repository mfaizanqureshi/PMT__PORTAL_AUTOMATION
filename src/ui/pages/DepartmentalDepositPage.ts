import { Page, Locator, expect } from '@playwright/test';
import { BasePage } from './BasePage';

// Departmental Deposit/Transfer: Ledger + Template tabs, and the add-deposit side panel.
export class DepartmentalDepositPage extends BasePage {
  readonly menuItem: Locator;
  readonly leftNavigationContainer: Locator;
  readonly addNewDepositButton: Locator;
  readonly sidePanel: Locator;
  readonly debitGrid: Locator;
  readonly creditGrid: Locator;
  readonly depositDescription: Locator;
  readonly saveAsTemplateCheckbox: Locator;
  readonly templateNameInput: Locator;
  readonly validateButton: Locator;
  readonly makeDepositButton: Locator;
  readonly successMessage: Locator;
  readonly reportTitle: Locator;
  readonly closeButton: Locator;
  readonly ledgerSearch: Locator;
  readonly applyButton: Locator;

  constructor(page: Page) {
    super(page);
    this.menuItem = page.locator('.menuTitle', { hasText: 'Departmental Deposit/Transfer' });
    this.leftNavigationContainer = page.locator('div.leftNavigation');
    this.addNewDepositButton = page.locator('button.k-outline-green-add');
    this.sidePanel = page.locator('.side-panel-content');
    // formArrayName stays in the DOM as a plain attribute, so it tells the two grids apart.
    this.debitGrid = this.sidePanel.locator('kendo-grid[formarrayname="debit"]');
    this.creditGrid = this.sidePanel.locator('kendo-grid[formarrayname="credit"]');
    this.depositDescription = this.sidePanel.locator('kendo-textbox[formcontrolname="depositTemplateDescription"] input');
    this.saveAsTemplateCheckbox = this.sidePanel.locator('input[formcontrolname="RememberMe"]');
    this.templateNameInput = this.sidePanel.locator('kendo-textbox[formcontrolname="depositTemplateName"] input');
    this.validateButton = this.sidePanel.getByRole('button', { name: 'Validate', exact: true });
    this.makeDepositButton = this.sidePanel.getByRole('button', { name: 'Make Deposit', exact: true });
    this.successMessage = this.sidePanel.locator('.succsessDeposit');
    this.reportTitle = this.sidePanel.locator('.detailReportCard .column.fs18');
    this.closeButton = this.sidePanel.getByRole('button', { name: 'Close', exact: true });
    this.ledgerSearch = page.locator('kendo-textbox input[placeholder="Search"]').first();
    this.applyButton = page.getByRole('button', { name: 'Apply', exact: true }).first();
  }

  async openFromSideMenu(): Promise<void> {
    await this.menuItem.waitFor({ state: 'visible' });
    await this.menuItem.evaluate((element) => {
      (element as HTMLElement).click();
    });
    await expect(this.leftNavigationContainer).not.toHaveClass(/menuOpend/);
  }

  async openTab(tabName: string): Promise<void> {
    await this.page.locator('kendo-tabstrip .cmn-boxtab-title', { hasText: tabName }).first().click();
  }

  async clickAddNewDeposit(): Promise<void> {
    await this.addNewDepositButton.click();
    await this.sidePanel.waitFor({ state: 'visible' });
  }

  async selectOneTimePosting(): Promise<void> {
    await this.sidePanel.locator('label[for="card1"]').click();
    await this.debitGrid.waitFor({ state: 'visible' });
  }

  async fillRow(grid: Locator, nonArCode: string, amount: string): Promise<void> {
    const row = grid.locator('tbody tr').first();
    await row.locator('kendo-textbox input').first().fill(nonArCode);
    await row.locator('kendo-numerictextbox input').fill(amount);
    // Blur so the panel recalculates its totals (valueChange fires on commit).
    await row.locator('kendo-numerictextbox input').press('Tab');
  }

  async enterDescription(text: string): Promise<void> {
    await this.depositDescription.fill(text);
  }

  async saveAsTemplate(templateName: string): Promise<void> {
    await this.saveAsTemplateCheckbox.check();
    await this.templateNameInput.fill(templateName);
  }

  async expectTotals(amount: string): Promise<void> {
    await expect(this.sidePanel.locator('.credit-amount')).toHaveText(amount);
    await expect(this.sidePanel.locator('.debit-amount')).toHaveText(amount);
  }

  async validateAndMakeDeposit(): Promise<void> {
    await expect(this.validateButton).toBeEnabled();
    await this.validateButton.click();
    await expect(this.makeDepositButton).toBeEnabled();
    await this.makeDepositButton.click();
    await expect(this.successMessage).toBeVisible();
  }

  // "Report for Deposit #<prefix>" - the prefix is the Deposit ID shown in the ledger.
  async getDepositId(): Promise<string> {
    const text = (await this.reportTitle.textContent()) ?? '';
    const match = text.match(/#\s*(\S+)/);
    if (!match) {
      throw new Error(`Could not read the Deposit ID from "${text.trim()}"`);
    }
    return match[1];
  }

  async closeReport(): Promise<void> {
    await this.closeButton.click();
    await this.sidePanel.waitFor({ state: 'hidden' });
  }

  async searchLedger(text: string): Promise<void> {
    await this.ledgerSearch.fill(text);
    await this.applyButton.click();
  }

  ledgerRow(depositId: string): Locator {
    return this.page.locator('kendo-grid tbody tr', { has: this.page.locator('a.link-text', { hasText: depositId }) });
  }

  // Approve is the first green action button in the row (askRecConfirmation).
  async clickApprove(depositId: string): Promise<void> {
    await this.ledgerRow(depositId).locator('button.greeIconBtn').first().click();
  }

  async expectApproved(depositId: string): Promise<void> {
    const row = this.ledgerRow(depositId);
    await expect(row).toContainText('APPROVED');
    for (const button of await row.locator('td.td-action button').all()) {
      await expect(button).toBeDisabled();
    }
  }

  async expectTemplateListed(templateName: string): Promise<void> {
    await expect(this.page.locator('kendo-grid tbody tr', { hasText: templateName })).toBeVisible();
  }
}
