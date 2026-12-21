import { Given, When , Then } from '@cucumber/cucumber';
import { expect, Expect } from '@playwright/test';
import { CustomWorld } from '../../support/world';
import { StudentPortalPage } from '../../../src/ui/pages/StudentPortalPage';

function getStudentPortalPage(world: CustomWorld): StudentPortalPage{
    if(!world.studentPortalPage){
        world.studentPortalPage = new StudentPortalPage(world.page!);
    }
    return world.studentPortalPage;
}

function getStudentSimulatorPage(world: CustomWorld): StudentPortalPage {
  if (!world.studentSimulatorPage) {
    world.studentSimulatorPage = new StudentPortalPage(world.simulatorPage!);
  }
  return world.studentSimulatorPage;
}

Given('I have the student id {string}',function (this: CustomWorld, studentId: string){
  this.setTestData('studentId',studentId);
});

When('I enter the student id in the textbox of Studnet ID',async function (this: CustomWorld) {
  const studentId = this.getTestData('studentId')  
  await getStudentPortalPage(this).enterStudnetID(studentId);
});

When('I click on the continue button', async function (this: CustomWorld) {
  const [simulatorPage] = await Promise.all([
    this.context!.waitForEvent('page'),
    getStudentPortalPage(this).clickContinue(),
  ]);
  await simulatorPage.waitForLoadState();
  this.simulatorPage = simulatorPage;
  });

Then('New Tab open and the details of payment is shown', async function (this: CustomWorld) {
  await getStudentSimulatorPage(this).waitForPaymentDetailsVisible();
});

Then('In new tab I verify the heading {string}', async function (this: CustomWorld, expectedHeading: string) {
  const heading = await getStudentSimulatorPage(this).getPaymentCenterTabHeading();
  expect(heading).toBe(expectedHeading);
});

Then('the {string} is by default is selected', async function (this: CustomWorld, tabName: string) {
  const isSelected = await getStudentSimulatorPage(this).isPaymentCenterTabSelected();
  expect(isSelected).toBe(true);
});

When('I click on the " ENROLL IN PAYMENT PLAN " button',async function (this:CustomWorld) {
  await getStudentSimulatorPage(this).clickEnrollButton();  
});

When('I click on the dropdown and select the {string}',async function (this: CustomWorld, term: string) {
  await getStudentSimulatorPage(this).selectTerm(term);
});

Then('I Verify the text of payment plan {string}', async function (this: CustomWorld, planName: string) {
  this.setTestData('planName',planName);
  const isListed = await getStudentSimulatorPage(this).isPlanListed(planName);
  expect(isListed).toBe(true);
});

When('I click on the select button', async function (this: CustomWorld) {
  const planName = this.getTestData('planName');
  await getStudentSimulatorPage(this).clickSelectButtonForPlan(planName);
});

When('I click on the details button', async function (this: CustomWorld) {
  const planName = this.getTestData('planName');
  await getStudentSimulatorPage(this).clickDetailsButtonForPlan(planName);
});

Then('I verify the popup open title of the payment plan {string}', async function (this: CustomWorld, planName: string) {
  const title = await getStudentSimulatorPage(this).getDetailsPopupTitle();
  expect(title.toUpperCase()).toBe(planName.toUpperCase());
});

When('I close the popup of details', async function (this: CustomWorld) {
  await getStudentSimulatorPage(this).closeDetailsPopup();
});

When('I enter the Amount {string} in Estimated Scholarship Amount:', async function (this: CustomWorld, amount: string) {
  await getStudentSimulatorPage(this).enterScholarshipAmount(amount);
});

When('I enter the Amount {string} in Estimated Grant Amount:', async function (this: CustomWorld, amount: string) {
  await getStudentSimulatorPage(this).enterGrantAmount(amount);
});

When('I enter the estimated amount {string}', async function (this: CustomWorld, amount: string) {
  await getStudentSimulatorPage(this).enterEstimatedAmount(amount);
});
When('I click on the button Calculate', async function (this:CustomWorld) {
  await getStudentSimulatorPage(this).clickCalculate();
});

When('I check the checkbox of the Installment {int}', async function (this: CustomWorld, installmentNumber: number) {
  await getStudentSimulatorPage(this).checkInstallmentCheckbox(installmentNumber);
});

When('I click on the Next button in the new tab', async function (this: CustomWorld) {
  await getStudentSimulatorPage(this).clickNext();
});

Then('In new tab I verify the text {string}', async function (this: CustomWorld, expectedText: string) {
  await getStudentSimulatorPage(this).verifyTextVisible(expectedText);
});

When('I select the Yes radio button for {string}', async function (this: CustomWorld, label: string) {
  await getStudentSimulatorPage(this).selectYesRadioFor(label);
});

Then('I see the popup for Conformation verify the text {string}',async function (this: CustomWorld, expectedText: string) {
  await getStudentSimulatorPage(this).verifyTextVisible(expectedText);
});

When('I click on the "No" button of the popup',async function (this:CustomWorld) {
  await getStudentSimulatorPage(this).clickNoButton();  
});

When('I select the No radio button for {string}', async function (this: CustomWorld, label: string) {
  await getStudentSimulatorPage(this).selectYesRadioFor(label);
});

When('I click on the "Yes" button of the conformation popup',async function(this: CustomWorld){
  await getStudentSimulatorPage(this).clickYesButton();
});

When('I click dropdown for the {string}', async function (this: CustomWorld, dropdownLabel: string) {
  await getStudentSimulatorPage(this).clickPaymentMethodDropdown();
});

When('I select the value {string}', async function(this: CustomWorld, value: string){
  await getStudentSimulatorPage(this).selectPaymentMethodValue(value);
});

When('I enter the first name {string}', async function(this: CustomWorld,firstName: string){
  await getStudentSimulatorPage(this).enterFirstName(firstName);
});

Then('payment method popup appears', async function (this: CustomWorld) {
  await getStudentSimulatorPage(this).waitForPopupVisible();
});

When('I enter the last name {string}', async function (this: CustomWorld,lastName: string){
  await getStudentSimulatorPage(this).enterLastName(lastName);
});

When('I click on dropdown of the Province/State', async function (this: CustomWorld) {
  await getStudentSimulatorPage(this).clickProvinceStateDropdown();
});
