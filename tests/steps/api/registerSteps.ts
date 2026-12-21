import { Given, When, Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import apiEndpoints from '../../../src/fixtures/apiEndpoints.json';
import { CustomWorld } from '../../support/world';
import {RegisterRequest } from '../../../src/types/account';

const DB_ERROR_SIGNATURES = [
	'sql',
	'syntax error',
	'ORA-',
	'SqlException',
	'unclosed quotation',
	'database error',
	'stack trace',
];

Given('I have a valid registration payload', function (this: CustomWorld) {
		const registrationPayload: RegisterRequest = {
		...apiEndpoints.account.register.body,
		email: `qa.automation.${Date.now()}@paymytuition.com`,
	};
	this.setTestData('registrationPayload', registrationPayload);
});

Given('I set the registration field {string} to {string}', function (this: CustomWorld, field: string, value: string) {
	this.getTestData('registrationPayload')[field] = value;
});

When('I send the register API request', async function (this: CustomWorld) {
	const { response, body } = await this.api.send('POST', apiEndpoints.account.register.path, {
		body: this.getTestData('registrationPayload'),
	});
	this.apiResponse = response;
	this.apiResponseBody = body;
});

Then('the API response status should be {int}', function (this: CustomWorld, statusCode: number) {
	expect(this.apiResponse.status()).toBe(statusCode);
});

Then('the API response status should be a client error', function (this: CustomWorld) {
	expect(this.apiResponse.status()).toBeGreaterThanOrEqual(400);
	expect(this.apiResponse.status()).toBeLessThan(500);
});

Then('the API response should not contain a success token', function (this: CustomWorld) {
	expect(this.apiResponseBody?.data?.jwToken).toBeFalsy();
	expect(this.apiResponseBody?.isSucceeded).not.toBe(true);
});

Then('the API response should not expose a database error', function (this: CustomWorld) {
	const bodyText = JSON.stringify(this.apiResponseBody).toLowerCase();
	for (const signature of DB_ERROR_SIGNATURES) {
		expect(bodyText).not.toContain(signature.toLowerCase());
	}
});
