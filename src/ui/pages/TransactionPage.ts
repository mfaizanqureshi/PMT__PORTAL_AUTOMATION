import { Page, Download, expect } from '@playwright/test';
import fs from 'fs';
import { BasePage } from './BasePage';

export interface ExpectedTransaction {
  sendAmount: string;   // "8.00 USD" as shown on the review page
  amountCad: string;    // what was typed on step 1
  method: string;
}

export interface DownloadResult {
  kind: 'download' | 'popup';
  name: string;
  bytes?: number;
  url?: string;
}

// Page shown after CONFIRM: /guest-transaction/<token> with the created transaction,
// its reference ID and the DOWNLOAD INSTRUCTIONS button.
export class TransactionPage extends BasePage {
  constructor(page: Page) {
    super(page);
  }

  private async text(): Promise<string> {
    return (await this.page.locator('body').innerText()).replace(/\s+/g, ' ').trim();
  }

  // "8.00 USD" -> "USD 8.00" (this page prints the currency first)
  private static currencyFirst(amount: string): string {
    const [value, currency] = amount.split(' ');
    return `${currency} ${value}`;
  }

  async verifyCreated(expected: ExpectedTransaction): Promise<string> {
    await this.page.waitForURL('**/guest-transaction/**');
    await expect(this.page.getByText('Payment Status', { exact: true })).toBeVisible();
    const text = await this.text();
    const wanted = [
      `Payment method: ${expected.method}`,
      TransactionPage.currencyFirst(expected.sendAmount),
      `CAD ${Number(expected.amountCad).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`,
    ];
    const missing = wanted.filter(w => !text.includes(w));
    expect(missing, `Transaction page is missing: ${missing.join('; ')}\n${text}`).toEqual([]);

    const ref = text.match(/REFERENCE ID\s+([A-Z0-9]+-\d+)/);
    expect(ref, `Reference ID not found\n${text}`).not.toBeNull();
    return ref![1];
  }

  // The button may start a file download or open the instructions in a new tab - handle both,
  // and fail if neither happens or the file is empty.
  async downloadInstructions(): Promise<DownloadResult> {
    const download = this.page.waitForEvent('download').catch(() => undefined);
    const popup = this.page.context().waitForEvent('page').catch(() => undefined);
    await this.page.getByRole('button', { name: /^download instructions$/i }).click();

    const outcome = await Promise.race([
      download.then(d => (d ? { d } : undefined)),
      popup.then(p => (p ? { p } : undefined)),
    ]);
    if (!outcome) {
      throw new Error('DOWNLOAD INSTRUCTIONS did nothing: no file download and no new tab opened.');
    }
    if ('d' in outcome && outcome.d) {
      const file: Download = outcome.d;
      const failure = await file.failure();
      if (failure) throw new Error(`Instructions download failed: ${failure}`);
      const filePath = await file.path();
      const bytes = filePath ? fs.statSync(filePath).size : 0;
      return { kind: 'download', name: file.suggestedFilename(), bytes };
    }
    const tab = (outcome as { p: Page }).p;
    await tab.waitForLoadState('domcontentloaded');
    const result: DownloadResult = { kind: 'popup', name: await tab.title(), url: tab.url() };
    await tab.close();
    return result;
  }
}
