import { Given, When, Then } from '@cucumber/cucumber';
import { Download, expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';
import { AdminShellPage } from '../../../src/ui/pages/AdminShellPage';

// Download started by the last "I click" step, read by "a file should download".
// Reset by the world, so kept here (same pattern as departmentalDepositSteps.ts).
let pendingDownload: Promise<Download | null> | undefined;

function getAdminShellPage(world: CustomWorld): AdminShellPage {
  return new AdminShellPage(world.page!);
}

Given('I select the institution {string} of type {string}', async function (this: CustomWorld, institutionName: string, institutionType: string) {
  await getAdminShellPage(this).selectInstitution(institutionName, institutionType);
});

Given('I open {string} from the side menu', async function (this: CustomWorld, menuName: string) {
  await getAdminShellPage(this).openFromSideMenu(menuName);
});

When('I open the {string} tab', async function (this: CustomWorld, tabName: string) {
  await getAdminShellPage(this).openTab(tabName);
});

When('I click {string}', async function (this: CustomWorld, buttonName: string) {
  pendingDownload = this.page!.waitForEvent('download').catch(() => null);
  await getAdminShellPage(this).clickButton(buttonName);
});

Then('a file should download', async function (this: CustomWorld) {
  const download = await pendingDownload;
  expect(download, 'No file was downloaded after the last click').not.toBeNull();
  expect(download!.suggestedFilename()).not.toBe('');
});

Then('the grid should show no records', async function (this: CustomWorld) {
  await getAdminShellPage(this).expectGridEmpty();
});

Then('the header should show {string}', async function (this: CustomWorld, institutionName: string) {
  await expect(this.page!.locator('kendo-dropdownlist .k-input', { hasText: institutionName }).first()).toBeVisible();
});

Then('the side menu should include {string}', async function (this: CustomWorld, menuName: string) {
  await getAdminShellPage(this).expectSideMenuToInclude(menuName);
});
