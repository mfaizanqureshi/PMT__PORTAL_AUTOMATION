// tests/steps/ui/commonSteps.ts

import { Given, When, Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import { expect, Locator } from '@playwright/test';

Given('I open the {string} page', async function(this: CustomWorld, pageName: string) {
  const baseUrl = this.envManager.getUiBaseUrl();
  await this.page?.goto(`${baseUrl}/${pageName.toLowerCase()}`);
});

Given('I navigate to {string}', async function(this: CustomWorld, url: string) {
  await this.page?.goto(url);
});

When('I wait for {int} seconds', async function(this: CustomWorld, seconds: number) {
  await this.page?.waitForTimeout(seconds * 1000);
});

Then('the page title should be {string}', async function(this: CustomWorld, title: string) {
  const pageTitle = await this.page?.title();
  expect(pageTitle).toBe(title);
});

Then('the page URL should contain {string}', async function(this: CustomWorld, text: string) {
  const url = this.page?.url();
  expect(url).toContain(text);
});

Then('I should see the text {string}', async function(this: CustomWorld, text: string) {
  const locator = this.page!.locator(`text=${text}`);
  await expect(locator).toBeVisible();
});

Then('I should see {string} on the page', async function(this: CustomWorld, text: string) {
  const locator = this.page!.locator(`text=${text}`);
  await expect(locator).toBeVisible();
});

Then('I should not see {string} on the page', async function(this: CustomWorld, text: string) {
  const locator = this.page!.locator(`text=${text}`);
  await expect(locator).toBeHidden();
});

Given('I am on the homepage', async function(this: CustomWorld) {
  const baseUrl = this.envManager.getUiBaseUrl();
  await this.page?.goto(baseUrl);
});

// Given('I am on the login page', async function(this: CustomWorld) {
//   const baseUrl = this.envManager.getUiBaseUrl();
//   await this.page?.goto(`${baseUrl}/login`);
// });