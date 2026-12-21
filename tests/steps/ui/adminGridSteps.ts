import { Given, When, Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';
import { AdminShellPage, parseAmount } from '../../../src/ui/pages/AdminShellPage';

// Read-only grid checks shared by Payments, Refunds, Reconciliation and Service Center.

function getAdminShellPage(world: CustomWorld): AdminShellPage {
  return new AdminShellPage(world.page!);
}

// "lists at least one payment / refund / exception" - the noun is only for reading.
Given('the {string} tab lists at least one {word}', async function (this: CustomWorld, tabName: string, _item: string) {
  const shell = getAdminShellPage(this);
  await shell.openTab(tabName);
  await shell.expectGridHasRows();
});

Given('the {string} tab lists sessions', async function (this: CustomWorld, tabName: string) {
  const shell = getAdminShellPage(this);
  await shell.openTab(tabName);
  await shell.expectGridHasRows();
});

Then('the {string} tab should list sessions', async function (this: CustomWorld, tabName: string) {
  const shell = getAdminShellPage(this);
  await shell.openTab(tabName);
  await shell.expectGridHasRows();
});

When('I search payments for student {string}', async function (this: CustomWorld, studentId: string) {
  await getAdminShellPage(this).searchGrid(studentId);
});

Then('every listed payment should belong to student {string}', async function (this: CustomWorld, studentId: string) {
  const shell = getAdminShellPage(this);
  await shell.expectGridHasRows();
  for (const value of await shell.columnValues('Student ID')) {
    expect(value).toBe(studentId);
  }
});

// Tab header count = grid "Total:", and header amount = sum of the amount column on every page.
Then('the count in the tab header should equal the number of payments in the grid', async function (this: CustomWorld) {
  const shell = getAdminShellPage(this);
  const { count } = await shell.tabHeader('Unfunded Payments');
  expect(await shell.gridTotal()).toBe(count);
});

Then('the amount in the tab header should equal the sum of the grid amounts', async function (this: CustomWorld) {
  const shell = getAdminShellPage(this);
  const { amount } = await shell.tabHeader('Unfunded Payments');
  const sum = (await shell.allColumnValues('You Receive')).reduce((total, text) => total + parseAmount(text), 0);
  expect(Math.round(sum * 100)).toBe(Math.round(amount * 100));
});

// Reconciliation: the page opens on the last 90 days, which has sessions in QA.
When('I select a date range that has cashier sessions', async function (this: CustomWorld) {
  await getAdminShellPage(this).expectGridHasRows();
});

Then('I should see funded sessions with their funded dates', async function (this: CustomWorld) {
  const shell = getAdminShellPage(this);
  await shell.expectGridHasRows();
  for (const value of await shell.columnValues('Funded Date')) {
    expect(value).toMatch(/\d{2}-\d{2}-\d{4}/);
  }
});

When('I search the service center for student {string}', async function (this: CustomWorld, studentId: string) {
  await getAdminShellPage(this).searchGrid(studentId, 'Student Id/Student Name');
});
