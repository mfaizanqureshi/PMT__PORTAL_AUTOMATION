import { When, Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';
import { createTestPaymentPlan, deletePaymentPlan } from '../../../src/api/paymentPlanApi';

When('I create a test payment plan', async function (this: CustomWorld) {
	const { result, plan } = await createTestPaymentPlan(this.api);
	this.apiResponse = result.response;
	this.apiResponseBody = result.body;

	if (plan) {
		this.createdPaymentPlanIds.push(plan.paymentPlanId);
		this.setTestData('planId', plan.paymentPlanId);
		this.setTestData('planName', plan.planName);
	}
});

When('I delete the test payment plan', async function (this: CustomWorld) {
	const planId = this.getTestData('planId');
	const result = await deletePaymentPlan(this.api, planId);
	this.apiResponse = result.response;
	this.apiResponseBody = result.body;
	this.createdPaymentPlanIds = this.createdPaymentPlanIds.filter((id) => id !== planId);
});

When('I open the test payment plan', async function (this: CustomWorld) {
	const { response, body } = await this.api.send('GET', `/v2/PaymentPlan/plan-general-settings?Id=${this.getTestData('planId')}`);
	this.apiResponse = response;
	this.apiResponseBody = body;
});

Then('the request should succeed', function (this: CustomWorld) {
	expect(this.apiResponse.status()).toBe(200);
	expect(this.apiResponseBody?.isSucceeded).toBe(true);
});

Then('the plan should show the name it was created with', function (this: CustomWorld) {
	expect(this.apiResponseBody?.data?.planName).toBe(this.getTestData('planName'));
});

// Deleted plans still answer 200, but with no plan data (soft delete).
Then('the plan should no longer exist', function (this: CustomWorld) {
	expect(this.apiResponseBody?.data ?? null).toBeNull();
});
