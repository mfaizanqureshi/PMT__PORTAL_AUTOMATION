import { When } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import { StudentPortalPage } from '../../../src/ui/pages/StudentPortalPage';
import { executionConfig } from '../../../src/config/executionConfig';

// Declares which payment this scenario is for. The After hook writes the line
// (student, term, bank, amount, result) to test-data/studentPaymentRecords.csv.
When('I will record this payment for student {string}, term {string} and bank {string}', async function (this: CustomWorld, studentId: string, term: string, bank: string) {
  this.studentPayment = { studentId, term, bank };
});

// A different amount for every student, inside the range set in .env
When('I enter a random estimated amount', async function (this: CustomWorld) {
  const { studentPaymentMinAmount: min, studentPaymentMaxAmount: max } = executionConfig;
  const amount = (Math.floor(min * 100 + Math.random() * (max - min) * 100) / 100).toFixed(2);
  if (this.studentPayment) {
    this.studentPayment.amount = amount;
  }
  console.log(`💰 Estimated amount: ${amount}`);
  // Same lazily-created page object the other student portal steps use (emulator tab)
  if (!this.studentSimulatorPage) {
    this.studentSimulatorPage = new StudentPortalPage(this.simulatorPage!);
  }
  await this.studentSimulatorPage.enterEstimatedAmount(amount);
});
