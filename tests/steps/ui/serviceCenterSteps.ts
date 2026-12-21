import { Given, When, Then } from '@cucumber/cucumber';
import { Page, expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';
import { AdminShellPage } from '../../../src/ui/pages/AdminShellPage';
import { executionConfig } from '../../../src/config/executionConfig';

// Student Emulator (Service Center). Continue calls POST v2/ServiceCenter/redirect-link and
// opens the returned student portal link (payment-center/<slug>?dataPostGuid=...) - slowly
// on a cold QA cache, and either in a new tab or the same one, so both are watched.

function isStudentPortal(page: Page): boolean {
  return page.url().includes('-std.');
}

async function emulateStudent(world: CustomWorld, studentId: string): Promise<void> {
  const shell = new AdminShellPage(world.page!);
  await shell.openTab('Student Emulator');
  await world.page!.getByPlaceholder('Enter Student ID').fill(studentId);
  await shell.clickButton('Continue');
}

async function waitForStudentPortal(world: CustomWorld): Promise<Page> {
  let studentPage: Page | undefined;
  await expect.poll(() => {
    studentPage = world.context!.pages().find(isStudentPortal);
    return !!studentPage;
  }, { message: 'The student portal did not open after Continue', timeout: executionConfig.stepTimeout }).toBe(true);
  await studentPage!.waitForLoadState('domcontentloaded');
  return studentPage!;
}

When('I emulate student {string}', async function (this: CustomWorld, studentId: string) {
  await emulateStudent(this, studentId);
});

When('I emulate student {string} for {string}', async function (this: CustomWorld, studentId: string, institutionName: string) {
  const shell = new AdminShellPage(this.page!);
  await shell.selectInstitution(institutionName, 'Domestic');
  await shell.openFromSideMenu('Service Center');
  await emulateStudent(this, studentId);
  this.simulatorPage = await waitForStudentPortal(this);
});

Given('I open the student portal for student {string}', { timeout: executionConfig.stepTimeout * 3 }, async function (this: CustomWorld, studentId: string) {
  await new AdminShellPage(this.page!).openFromSideMenu('Service Center');
  await emulateStudent(this, studentId);
  this.simulatorPage = await waitForStudentPortal(this);
});

Then('the student portal should open on the payment center', { timeout: executionConfig.stepTimeout * 2 }, async function (this: CustomWorld) {
  this.simulatorPage = await waitForStudentPortal(this);
  await expect(this.simulatorPage).toHaveURL(/\/payment-center\//);
});

// The payment center shows "<name> | <student id>" above the account information.
Then('it should show student {string}', async function (this: CustomWorld, studentId: string) {
  await expect(this.simulatorPage!.getByText(new RegExp(`\\|\\s*${studentId}\\b`)).first()).toBeVisible();
});

Then('I should see the message {string}', async function (this: CustomWorld, message: string) {
  await expect(this.page!.getByText(message, { exact: false }).first()).toBeVisible();
});
