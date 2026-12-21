import { Page, Locator, expect } from '@playwright/test';
import { BasePage } from './BasePage';

function escapeRegExp(text: string): string {
  return text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

// "$1,426,456.48" / "($5.00)" -> number
export function parseAmount(text: string | null): number {
  const value = Number((text ?? '').replace(/[^0-9.-]/g, ''));
  return /\(.*\)/.test(text ?? '') ? -value : value;
}

// Parts of the admin portal every module shares: the header institution switch,
// the left side menu and the kendo tab strip.
export class AdminShellPage extends BasePage {
  readonly sideMenuToggle: Locator;
  readonly leftNavigationContainer: Locator;
  readonly loadingMask: Locator;

  constructor(page: Page) {
    super(page);
    this.sideMenuToggle = page.locator('button.menuToggleBtn');
    this.leftNavigationContainer = page.locator('div.leftNavigation');
    this.loadingMask = page.locator('.k-loading-panel-mask');
  }

  // The institution dropdown is the kendo-dropdownlist just before the
  // Domestic/International radio (same handling as creditCardStep.ts).
  async selectInstitution(institutionName: string, institutionType: string): Promise<void> {
    const typeRadio = this.page.locator(`input[name="dataViewType"][value="${institutionType}"]`);
    const institutionDropdown = typeRadio.locator('xpath=preceding::kendo-dropdownlist[1]');
    if (await typeRadio.isChecked() && (await institutionDropdown.locator('.k-input').textContent())?.trim() === institutionName) {
      return;
    }
    await this.page.locator('.togleTypeTabItem', { has: typeRadio }).locator('label').click();
    await expect(typeRadio).toBeChecked();
    await institutionDropdown.locator('.k-dropdown-wrap').click();

    const popup = this.page.locator('kendo-popup');
    await popup.waitFor({ state: 'visible' });
    const searchBox = popup.locator('.k-list-filter input, input.k-textbox').first();
    if (await searchBox.isVisible()) {
      await searchBox.fill(institutionName);
    }
    // Some names repeat in the list (e.g. 7 x "A.T. Still University") - take the first.
    await popup.getByRole('option', { name: institutionName, exact: true }).first().click();
    await expect(institutionDropdown.locator('.k-input')).toHaveText(institutionName);
    await this.waitForLoadingDone();
  }

  // The menu re-renders after an institution switch and shows a loading mask that
  // swallows clicks, so wait for it before opening the menu.
  async openFromSideMenu(menuName: string): Promise<void> {
    await this.waitForLoadingDone();
    await this.sideMenuToggle.waitFor({ state: 'visible' });
    await this.sideMenuToggle.evaluate((element) => {
      (element as HTMLElement).click();
    });
    await expect(this.leftNavigationContainer).toHaveClass(/menuOpend/);

    const menuItem = this.page.locator('.menuTitle').filter({ hasText: new RegExp(`^\\s*${escapeRegExp(menuName)}\\s*$`) }).first();
    await menuItem.waitFor({ state: 'visible' });
    await menuItem.evaluate((element) => {
      (element as HTMLElement).click();
    });
    await expect(this.leftNavigationContainer).not.toHaveClass(/menuOpend/);
    await this.waitForLoadingDone();
  }

  // The menu rebuilds a moment after an institution switch (and changes language for
  // French institutions), so the check retries until the item shows up.
  async expectSideMenuToInclude(menuName: string): Promise<void> {
    await this.waitForLoadingDone();
    await this.sideMenuToggle.evaluate((element) => {
      (element as HTMLElement).click();
    });
    await expect(this.leftNavigationContainer).toHaveClass(/menuOpend/);
    await expect(this.page.locator('.menuTitle').filter({ hasText: new RegExp(`^\\s*${escapeRegExp(menuName)}\\s*$`) }).first()).toBeAttached();
    await this.sideMenuToggle.evaluate((element) => {
      (element as HTMLElement).click();
    });
  }

  // Tab titles can carry a count and amount ("21$689.00 Unfunded Payments"), so match on contains.
  async openTab(tabName: string): Promise<void> {
    await this.page.locator('kendo-tabstrip .cmn-boxtab-title, kendo-tabstrip [role="tab"]', { hasText: tabName }).first().click();
    await this.waitForLoadingDone();
  }

  // Matches on the button's own text - "Export" is a kendo dropdown button (role="menu"),
  // so it has no "button" role. A dropdown opens a popup list; its first option is picked.
  async clickButton(name: string): Promise<void> {
    const button = this.page.locator('button').filter({ hasText: new RegExp(`^\\s*${escapeRegExp(name)}\\s*$`) }).locator('visible=true').first();
    await button.click();
    if (await button.getAttribute('aria-haspopup') === 'true') {
      await this.page.locator('kendo-popup li').locator('visible=true').first().click();
    }
  }

  visibleGrid(): Locator {
    return this.page.locator('kendo-grid').locator('visible=true').first();
  }

  gridRows(): Locator {
    return this.visibleGrid().locator('tbody tr[kendogridlogicalrow]');
  }

  // Grids show kendo-skeleton placeholder rows while the data call is running.
  async waitForGridLoaded(): Promise<void> {
    await this.waitForLoadingDone();
    await expect(this.visibleGrid().locator('kendo-skeleton')).toHaveCount(0);
  }

  async expectGridEmpty(): Promise<void> {
    await this.waitForGridLoaded();
    await expect(this.visibleGrid().locator('.k-grid-norecords')).toBeVisible();
  }

  async expectGridHasRows(): Promise<void> {
    await this.waitForGridLoaded();
    await expect(this.gridRows().first(), 'The grid has no rows - check the QA test data for this tab').toBeVisible();
  }

  // The tab panel's own "Search" box (the header one is "Search Student ID/Payment ID").
  async searchGrid(text: string, placeholder = 'Search'): Promise<void> {
    const panel = this.page.locator('[role="tabpanel"]').locator('visible=true').first();
    const scope = (await panel.count()) ? panel : this.page.locator('body');
    await scope.locator(`input[placeholder="${placeholder}"]`).locator('visible=true').first().fill(text);
    await scope.locator('button.btnApply').locator('visible=true').first().click();
    await this.waitForGridLoaded();
  }

  // Cell texts of one column on the current page, found by its header text.
  async columnValues(header: string): Promise<string[]> {
    await this.waitForGridLoaded();
    const headers = (await this.visibleGrid().locator('thead th').allTextContents()).map((text) => text.replace(/\s+/g, ' ').trim());
    const index = headers.findIndex((text) => text.startsWith(header));
    if (index < 0) {
      throw new Error(`Column "${header}" not found. Columns: ${headers.join(' | ')}`);
    }
    return (await this.gridRows().locator(`td[aria-colindex="${index + 1}"]`).allTextContents()).map((text) => text.trim());
  }

  // Same column across every page of the grid, returning to page 1 afterwards.
  async allColumnValues(header: string): Promise<string[]> {
    const values = await this.columnValues(header);
    const next = this.visibleGrid().locator('.k-pager-nav[title*="next" i]').first();
    let pages = 0;
    while (await next.count() && !(await next.getAttribute('class'))?.includes('k-state-disabled')) {
      await next.click();
      values.push(...await this.columnValues(header));
      pages++;
    }
    if (pages) {
      await this.visibleGrid().locator('.k-pager-nav[title*="first" i]').first().click();
      await this.waitForGridLoaded();
    }
    return values;
  }

  // "Total: 17" under the grid.
  async gridTotal(): Promise<number> {
    await this.waitForGridLoaded();
    const text = await this.page.locator('.table-total-counts').locator('visible=true').first().textContent();
    return Number(text?.replace(/\D/g, ''));
  }

  // Count and amount in a tab title, e.g. "17" and "$480.00" for "Unfunded Payments".
  async tabHeader(tabName: string): Promise<{ count: number; amount: number }> {
    const tab = this.page.locator('li[role="tab"]', { has: this.page.locator('.sub-title', { hasText: tabName }) }).first();
    return {
      count: Number(await tab.locator('.count-number').textContent()),
      amount: parseAmount(await tab.locator('.dollar-text').textContent()),
    };
  }

  async waitForLoadingDone(): Promise<void> {
    await expect(this.loadingMask).toHaveCount(0);
  }
}
