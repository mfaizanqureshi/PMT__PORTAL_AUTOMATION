import { Given, When, Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';
import { query } from '../../../src/db/dbClient';

// Replaces {{key}} in the SQL with a value stored earlier (same helper idea as the API steps),
// so a DB query can use data fetched by an earlier API/DB/UI step.
function resolvePlaceholders(world: CustomWorld, text: string): string {
  return text.replace(/\{\{(.*?)\}\}/g, (_m, key) => {
    const stored = world.getTestData(key.trim());
    return stored !== undefined ? String(stored) : '';
  });
}

// Runs a query given as a Gherkin doc string. Use named @params via the "with parameters" variant.
When('I run the SQL query:', async function (this: CustomWorld, sqlText: string) {
  this.dbRows = await query(resolvePlaceholders(this, sqlText));
  console.log(`DB query returned ${this.dbRows.length} row(s)`);
});

Then('the DB query should return at least {int} row(s)', function (this: CustomWorld, min: number) {
  expect(this.dbRows, 'No query has been run yet').toBeDefined();
  expect(this.dbRows!.length).toBeGreaterThanOrEqual(min);
});

Then('the DB query should return no rows', function (this: CustomWorld) {
  expect(this.dbRows ?? []).toHaveLength(0);
});

// Saves a column from the first returned row under a key, so later steps can use it
// (as {{key}} in SQL/paths, or via getTestData in page/step code).
When('I store DB field {string} from the first row as {string}', function (this: CustomWorld, column: string, key: string) {
  expect(this.dbRows && this.dbRows.length > 0, 'The query returned no rows to store from').toBeTruthy();
  const value = this.dbRows![0][column];
  expect(value, `Column "${column}" is not present in the first row`).toBeDefined();
  this.setTestData(key, value);
  console.log(`Stored DB field ${column} as ${key} = ${value}`);
});

Then('the DB field {string} in the first row should equal {string}', function (this: CustomWorld, column: string, expected: string) {
  expect(this.dbRows && this.dbRows.length > 0, 'The query returned no rows').toBeTruthy();
  expect(String(this.dbRows![0][column])).toBe(expected);
});
