import { Given, When, Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { envManager } from '../../../src/utils/envManager';
import apiEndpoints from '../../../src/fixtures/apiEndpoints.json';
import { CustomWorld } from '../../support/world';
import { LoginRequest } from '../../../src/types/account';

Given('I have a valid login payload', function (this: CustomWorld) {
	const email = process.env.TEST_USERNAME;
	const password = process.env.TEST_PASSWORD;

	if (!email || !password) {
		throw new Error('TEST_USERNAME and TEST_PASSWORD must be configured before running API tests.');
	}
	const loginPayload: LoginRequest = {
		userEmail: email,
		password,
		c: envManager.getCaptchaToken(),
	};
	this.setTestData('loginPayload', loginPayload);
});


Given('I set the login field {string} to {string}', function (this: CustomWorld, field: string, value: string) {
	this.getTestData('loginPayload')[field] = value;
});

When('I send the login API request', async function (this: CustomWorld) {
	const {response, body} = await this.api.send('POST', apiEndpoints.account.login.path,{
		body: this.getTestData('loginPayload'),
	});
	this.apiResponse = response;
	this.apiResponseBody = body;
});

Then('the API response should contain a success token or message', function (this: CustomWorld) {
	expect(this.apiResponseBody?.isSucceeded).toBe(true);
	expect(this.apiResponseBody?.data?.type).toBe('Token');
	expect(this.apiResponseBody?.data?.message).toBe('Authenticated');
	expect(this.apiResponseBody?.data?.email).toBe(this.getTestData('loginPayload').userEmail);
	expect(this.apiResponseBody?.data?.jwToken).toBeTruthy();
	expect(Array.isArray(this.apiResponseBody?.data?.roles)).toBe(true);
});
