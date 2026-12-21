import { Given, When, Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import { LoginPage } from '../../../src/ui/pages/LoginPage';
import { expect } from '@playwright/test';

Given('I am on the login page', async function (this: CustomWorld) {
  this.loginPage = new LoginPage(this.page!);
  await this.loginPage.goto();
});

When('I login with email {string} and password {string}', async function (this: CustomWorld, email: string, password: string) {
  this.loginPage = new LoginPage(this.page!);
  await this.loginPage.login(email, password);
});

When('I login with configured test credentials', async function (this: CustomWorld) {
  const email = process.env.TEST_USERNAME;
  const password = process.env.TEST_PASSWORD;

  if (!email || !password) {
    throw new Error('TEST_USERNAME and TEST_PASSWORD must be configured.');
  }

  this.loginPage = new LoginPage(this.page!);

  if (!this.loginPage.isOnLoginForm()) {
    console.log('📌 Already authenticated in shared session — skipping login form.');
    return;
  }

  await this.loginPage.login(email, password);
});

When('I login with email {string} and configured test password', async function (this: CustomWorld, email: string) {
  const password = process.env.TEST_PASSWORD;

  if (!password) {
    throw new Error('TEST_PASSWORD must be configured.');
  }

  this.loginPage = new LoginPage(this.page!);
  await this.loginPage.login(email, password);
});

When('I login with configured test email and password {string}', async function (this: CustomWorld, password: string) {
  const email = process.env.TEST_USERNAME;

  if (!email) {
    throw new Error('TEST_USERNAME must be configured.');
  }

  this.loginPage = new LoginPage(this.page!);
  await this.loginPage.login(email, password);
});

When('I click on the logout button', async function (this: CustomWorld) {
  this.loginPage = new LoginPage(this.page!);
  await this.loginPage.clickLogout();
});

Then('I should see the payment page', async function (this: CustomWorld) {
  await this.page!.waitForURL('**/payments*', { waitUntil: 'domcontentloaded' });
  expect(this.page!.url()).toContain('/payments');
});

Then('I should be redirected to the login page', async function (this: CustomWorld) {
  await this.page!.waitForURL('**/login', { waitUntil: 'domcontentloaded' });
  expect(this.page!.url()).toContain('/login');
});

Then('I should see a login error', async function (this: CustomWorld) {
  this.loginPage = new LoginPage(this.page!);
  const isVisible = await this.loginPage.isErrorMessageVisible();
  expect(isVisible).toBe(true);
});

Then('I should see a login error with message {string}', async function (this: CustomWorld, expectedMessage: string) {
  this.loginPage = new LoginPage(this.page!);
  const hasError = await this.loginPage.isErrorMessageVisible();
  expect(hasError).toBe(true);

  const errorText = await this.loginPage.getErrorMessageText();
  expect(errorText.toLowerCase()).toContain(expectedMessage.toLowerCase());
});

Then('I should remain on the login page', async function (this: CustomWorld) {
  await this.page!.waitForURL('**/login', { waitUntil: 'domcontentloaded' });
  expect(this.page!.url()).toContain('/login');
});

Then('I should not be logged in', async function (this: CustomWorld) {
  const url = this.page!.url();
  expect(url).toContain('/login');
  const isErrorVisible = await this.page!.locator('.error-message').isVisible().catch(() => false);
  expect(isErrorVisible || url.includes('/login')).toBeTruthy();
});