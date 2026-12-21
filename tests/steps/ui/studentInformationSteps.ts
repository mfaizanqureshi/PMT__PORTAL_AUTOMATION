import { When, Then } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
import { StudentInformationPage } from '../../../src/ui/pages/StudentInformationPage';
import { PayerInformationPage, PayerCommon } from '../../../src/ui/pages/PayerInformationPage';
import { ConfirmPayPage } from '../../../src/ui/pages/ConfirmPayPage';
import { executionConfig } from '../../../src/config/executionConfig';
import { nextStudentId } from '../../../src/utils/studentIdCounter';
import payNowPayer from '../../../src/fixtures/payNowPayer.json';

When('I complete the student information', async function (this: CustomWorld) {
  const student = payNowPayer.student;
  const page = new StudentInformationPage(this.page!);
  // Payment information first - it stays selected while IDs are retried
  await page.selectPaymentInformation(student.paymentInformation);
  this.studentId = await page.submitFreshStudentId(
    () => nextStudentId(student.firstStudentId),
    executionConfig.studentIdMaxAttempts,
    () => new PayerInformationPage(this.page!).clickNext(),
  );
  console.log(`🎓 Student ID accepted: ${this.studentId}`);
});

// Review page: everything entered earlier is shown back, and the amount to send is positive
Then('the confirm and pay review shows my payment details', async function (this: CustomWorld) {
  const common = payNowPayer.common as PayerCommon;
  const page = new ConfirmPayPage(this.page!);
  await page.verifyReview({
    amountCad: this.payNowAmount!,
    country: this.payNowCountry!,
    method: this.payNowMethod!,
    payerName: `${common.firstName} ${common.lastName}`,
    payerEmail: this.payerEmail!,
    studentId: this.studentId!,
    paymentInformation: payNowPayer.student.paymentInformation,
  });
  const send = await page.amountToSend();
  this.payNowSendAmount = send;
  console.log(`🧾 Review OK — you will send ${send} for ${this.payNowAmount} CAD`);
});

When('I click CONFIRM on the pay now review', async function (this: CustomWorld) {
  await new ConfirmPayPage(this.page!).clickConfirm();
});
