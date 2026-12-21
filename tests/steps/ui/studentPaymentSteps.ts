import { When, Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import { CreditCardPage } from '../../../src/ui/pages/CreditCardPage';
import { StudentPaymentPage } from '../../../src/ui/pages/StudentPaymentPage';

// Shares the CreditCardPage on the world so charge-row state set by the
// granular steps (creditCardStep.ts) and these composite steps stays consistent.
function getStudentPaymentPage(world: CustomWorld): StudentPaymentPage {
  if (!world.creditCardPage) {
    world.creditCardPage = new CreditCardPage(world.simulatorPage!);
  }
  return new StudentPaymentPage(world.simulatorPage!, world.creditCardPage);
}

When(
  'I pay {string} toward {string} using method {string} and option {string}',
  async function (this: CustomWorld, amount: string, chargeLabel: string, paymentMethod: string, paymentOption: string) {
    await getStudentPaymentPage(this).makePayment({ chargeLabel, amount, paymentMethod, paymentOption });
  }
);

Then('the student payment is approved', async function (this: CustomWorld) {
  const confirmation = await getStudentPaymentPage(this).verifyApproved();
  if (confirmation) {
    console.log(`✅ Payment approved — ${confirmation}`);
  }
});
