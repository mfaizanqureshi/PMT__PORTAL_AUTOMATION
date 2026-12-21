import { When, Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';
import { TransactionPage } from '../../../src/ui/pages/TransactionPage';
import { PageHealthMonitor } from '../../../src/utils/pageHealthMonitor';
import monitorConfig from '../../../src/fixtures/payNowMonitor.json';

// Start before CONFIRM so errors while the transaction is created are caught too
When('I start monitoring the page for console and API errors', async function (this: CustomWorld) {
  this.pageHealth = new PageHealthMonitor(this.context!, monitorConfig.ignoredHosts);
  this.pageHealth.start(this.page!);
});

Then('the transaction is created and shows my payment details', async function (this: CustomWorld) {
  this.transactionRef = await new TransactionPage(this.page!).verifyCreated({
    sendAmount: this.payNowSendAmount!,
    amountCad: this.payNowAmount!,
    method: this.payNowMethod!,
  });
  console.log(`🧾 Transaction created — reference ${this.transactionRef}`);
});

When('I click DOWNLOAD INSTRUCTIONS', async function (this: CustomWorld) {
  const result = await new TransactionPage(this.page!).downloadInstructions();
  console.log(`📥 Instructions: ${JSON.stringify(result)}`);
  if (result.kind === 'download') {
    expect(result.bytes, `Downloaded file "${result.name}" is empty`).toBeGreaterThan(0);
  }
});

// Any hit is a bug to report - the message lists each console error / failed API call
Then('there are no console or API errors', async function (this: CustomWorld) {
  const issues = this.pageHealth!.found();
  expect(issues, `Found ${issues.length} console/API error(s):\n${this.pageHealth!.report()}`).toEqual([]);
});
