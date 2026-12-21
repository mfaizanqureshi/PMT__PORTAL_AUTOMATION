import { Given, When, Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';
import { getAuthToken, getTokenClaim } from '../../../src/api/client/authTokens';

// Replaces {{key}} in a path or body with a value saved earlier by
// "I store ... from the API response as ...", so requests can be chained.
function resolvePlaceholders(world: CustomWorld, value: string): string {
	return value.replace(/\{\{(.*?)\}\}/g, (_match, key) => {
		const stored = world.getTestData(key.trim());
		return stored !== undefined ? String(stored) : '';
	});
}

Given('I am authenticated via the API', async function (this: CustomWorld) {
	const token = await getAuthToken(this.api);
	this.api.setToken(token);
	this.setTestData('userId', getTokenClaim(token, 'uid'));
});


When('I use the stored {string} as the auth token', function (this: CustomWorld, key: string) {
	this.api.setToken(this.getTestData(key));
});

When('I send a {word} request to {string}', async function (this: CustomWorld, method: string, path: string) {
	const { response, body } = await this.api.send(method.toUpperCase(), resolvePlaceholders(this, path));
	this.apiResponse = response;
	this.apiResponseBody = body;
});

When(
	'I send a {word} request to {string} with body:',
	async function (this: CustomWorld, method: string, path: string, bodyDocString: string) {
		const { response, body } = await this.api.send(method.toUpperCase(), resolvePlaceholders(this, path), {
			body: JSON.parse(resolvePlaceholders(this, bodyDocString)),
		});
		this.apiResponse = response;
		this.apiResponseBody = body;
	}
);

Then('I store {string} from the API response as {string}', function (this: CustomWorld, fieldPath: string, key: string) {
	const value = fieldPath.split('.').reduce((obj: any, part: string) => obj?.[part], this.apiResponseBody);
	this.setTestData(key, value);
});

Given('I clear the API auth token', function (this: CustomWorld) {
	this.api.setToken(undefined);
});

Given('I use the auth token {string}', function (this: CustomWorld, token: string) {
	this.api.setToken(token);
});

Then('the API response should be successful', function (this: CustomWorld) {
	expect(this.apiResponseBody?.isSucceeded).toBe(true);
	expect(this.apiResponseBody?.errors ?? null).toBeNull();
});

Then('the API response field {string} should not be empty', function (this: CustomWorld, fieldPath: string) {
	const value = fieldPath.split('.').reduce((obj: any, part: string) => obj?.[part], this.apiResponseBody);
	expect(value).toBeTruthy();
	if (Array.isArray(value)) {
		expect(value.length).toBeGreaterThan(0);
	}
});

Then('the API response should contain an error message {string}', function (this: CustomWorld, message: string) {
	const messages = (this.apiResponseBody?.errors ?? []).map((e: any) => e.message);
	expect(messages).toContain(message);
});

// PaymentPlan list/lookup endpoints take their filters as base64-encoded JSON in ?request=
When('I send a GET request to {string} with request:', async function (this: CustomWorld, path: string, requestJson: string) {
	const request = Buffer.from(JSON.stringify(JSON.parse(resolvePlaceholders(this, requestJson)))).toString('base64');
	const { response, body } = await this.api.send('GET', resolvePlaceholders(this, path), { params: { request } });
	this.apiResponse = response;
	this.apiResponseBody = body;
});

Then('the API response field {string} should equal the stored {string}', function (this: CustomWorld, fieldPath: string, key: string) {
	const value = fieldPath.split('.').reduce((obj: any, part: string) => obj?.[part], this.apiResponseBody);
	expect(value).toBe(this.getTestData(key));
});

