import { setWorldConstructor, World, IWorldOptions } from '@cucumber/cucumber';
import { BrowserContext, Page } from '@playwright/test';
import { envManager } from '../../src/utils/envManager';
import { LoginPage } from '../../src/ui/pages/LoginPage';
import { PaymentPlanPage } from '../../src/ui/pages/PaymentPlanPage'; // ✅ Standardized import path
import { ApiClient } from '../../src/api/client/apiClient';
import { StudentPortalPage } from '../../src/ui/pages/StudentPortalPage';
import { PageHealthMonitor } from '../../src/utils/pageHealthMonitor';
import { CreditCardPage } from '../../src/ui/pages/CreditCardPage';
export class CustomWorld extends World {
  context?: BrowserContext;
  page?: Page;
  loginPage?: LoginPage;
  paymentPlanPage?: PaymentPlanPage; // ✅ Added PaymentPlanPage property
  studentPortalPage?: StudentPortalPage;

  studentSimulatorPage?: StudentPortalPage;
  simulatorPage?: Page;
  creditCardPage?: CreditCardPage;
  payNowAmount?: string;
  payNowCountry?: string;
  payNowMethod?: string;
  payerEmail?: string;
  payNowSendAmount?: string;
  transactionRef?: string;
  studentId?: string;
  studentPayment?: { studentId: string; term: string; bank: string; amount?: string };
  pageHealth?: PageHealthMonitor; // random amount entered on the Pay Now page, kept for later steps
  // State variables across step definitions
  copiedCode?: string;
  consoleResults: Map<string, any> = new Map();
  testData: any = {};
  envManager = envManager;
  result?: { status?: 'PASSED' | 'FAILED' | 'SKIPPED' | 'UNDEFINED' | 'AMBIGUOUS' };
  isSharedSession?: boolean;
  scenarioTags?: string;
  apiResponse?: any;
  api = new ApiClient();
  // Plans created through the API this scenario; the After hook deletes any still listed.
  createdPaymentPlanIds: string[] = [];
  apiResponseBody?: any;
  // Rows returned by the most recent DB query step.
  dbRows?: any[];
  // Instant-payment transactions created this scenario (incremental runs).
  instantTransactions: { externalInstituteRef: string; orderId: string; transactionId: string; link: string; referenceId?: string }[] = [];

  constructor(options: IWorldOptions) {
    super(options);
  }

  reset() {
    this.consoleResults.clear();
    this.testData = {};
    this.loginPage = undefined;
    this.paymentPlanPage = undefined; // ✅ Cleared on scenario reset
    this.copiedCode = undefined;
    this.scenarioTags = undefined;
    this.apiResponse = undefined;
    this.apiResponseBody = undefined;
    this.dbRows = undefined;
    this.instantTransactions = [];
    this.simulatorPage = undefined;
    this.studentSimulatorPage = undefined;
    this.creditCardPage = undefined;
    this.payNowAmount = undefined;
    this.payNowCountry = undefined;
    this.payNowMethod = undefined;
    this.payerEmail = undefined;
    this.payNowSendAmount = undefined;
    this.transactionRef = undefined;
    this.studentId = undefined;
    this.studentPayment = undefined;
    this.pageHealth = undefined;
  }

  setConsoleResult(key: string, value: any) {
    this.consoleResults.set(key, value);
  }

  getConsoleResult(key: string) {
    return this.consoleResults.get(key);
  }

  setTestData(key: string, value: any) {
    this.testData[key] = value;
  }

  getTestData(key: string) {
    return this.testData[key];
  }

  clearConsoleResults() {
    this.consoleResults.clear();
  }
}

setWorldConstructor(CustomWorld);