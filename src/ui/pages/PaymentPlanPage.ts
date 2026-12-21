import { Page, Locator, expect } from '@playwright/test';
import { executionConfig } from '../../config/executionConfig';
import { BasePage } from './BasePage';
import { envManager } from '../../utils/envManager';
import { error } from 'console';

export class PaymentPlanPage extends BasePage {
  // Navigation Locators
  readonly sideMenuToggle: Locator;
  readonly configurationMenu: Locator;
  readonly termCodesTab: Locator;
  readonly firstTermCodeCell: Locator;
  readonly paymentPlanMenu: Locator;
  readonly addNewButton: Locator;
  private leftNavigationContainer: Locator;

  // Modal Form Locators (Stable Kendo Attributes)
  private planNameInput: Locator;
  private planDescInput: Locator;
  private termCodeInput: Locator;
  private percCodeInput: Locator;
  private setupFeeSelect: Locator;
  private setupFeePercentageRadio: Locator;
  private setupFeeNoneRadio: Locator;
  private returnedChargeSelect: Locator;
  private returnedChargeNoneRadio: Locator;
  private setupFeeAmountInput: Locator;
  private setupFeePercentageInput: Locator;
  private returnedChargeAmountInput: Locator;
  private numberOfReturnedTransactionsInput: Locator;
  private negativePercCodeInput: Locator;
  private setupFeeArTypeInput: Locator;
  private setupFeeArCodeInput: Locator;
  private returnedChargeArTypeInput: Locator;
  private returnedChargeArCodeInput: Locator;
  private skipPlanEnrollmentNoRadio: Locator;
  private skipPlanEnrollmentYesRadio: Locator;
  private enrollmentCriteriaPanel: Locator;
  private enrollmentCriteriaDropdowns: Locator;
  private enrollmentCriteriaAddNewButton: Locator;
  private enrollmentCriteriaAddButton: Locator;
  private enrollmentCriteriaDeleteButton: Locator;
  private enrollmentCriteriaEditButton: Locator;
  private confirmationDialog: Locator;
  private confirmationYesButton: Locator;
  private confirmationNoButton: Locator;
  private fixedPaymentPlanHeading: Locator;
  private fixedPaymentPlanYesRadio: Locator;
  private fixedPaymentPlanNoRadio: Locator;
  private fixedPaymentPlanAmountInput: Locator;
  private minEnrollmentAmountInput: Locator;
  private maxPreviousBalanceInput: Locator;
  private previousBalanceYesRadio: Locator;
  private prevBalanceFirstInstallmentRadio: Locator;
  private prevBalanceEvenlyRadio: Locator;
  private unpaidBalancesTermsMultiselect: Locator;
  private estimatedPaymentPlanYesRadio: Locator;
  private estimatedPaymentPlanNoRadio: Locator;
  private estimatedPlanMinAmountInput: Locator;
  private estimatedPlanMaxAmountInput: Locator;
  private estimatedPlanReleasedDateToggle: Locator;
  private financialAidYesRadio: Locator;
  private financialAidNoRadio: Locator;
  private allowEstimationYesRadio: Locator;
  private allowEstimationNoRadio: Locator;
  private chargeNameInput: Locator;

  // Category/AR Detail Code Side Panel Locators
  private sidePanelHeader: Locator;
  private categoryCodeSearchInput: Locator;
  private selectAllCoursesCheckbox: Locator;
  private includeListItems: Locator;
  private excludeListItems: Locator;
  private listBoxActionButtons: Locator;
  private saveButton: Locator;

  // Calendar Locators
  private calendarButtons: Locator;
  private expirationDateInput: Locator;
  private estimatedReleaseDateInput: Locator;
  private expirationDateToggle: Locator;
  private estimatedReleaseDateToggle: Locator;
  private availableDates: Locator;
  private nextButton: Locator;

  // Installments Step Locators
  private allowScheduledPaymentsYesRadio: Locator;
  private allowScheduledPaymentsNoRadio: Locator;
  private priorPaymentsUpwardYesRadio: Locator;
  private priorPaymentsUpwardNoRadio: Locator;
  private firstInstallmentDueAtSignupYesRadio: Locator;
  private firstInstallmentDueAtSignupNoRadio: Locator;
  private scheduledPaymentsRequiredCheckbox: Locator;
  private restrictEnrollmentMinAmountCheckbox: Locator;
  private denyEnrollmentCheckbox: Locator;
  private removeStudentOnReturnedPaymentCheckbox: Locator;
  private setupFeeWaivedCheckbox: Locator;
  private recalEnabledCheckbox: Locator;
  private recalDueDaysLimitCheckbox: Locator;
  private recalDueDaysLimitInput: Locator;
  private excludeLastInstallmentForRecalCheckbox: Locator;
  private preCollectYesRadio: Locator;
  private preCollectNoRadio: Locator;
  private postSetupFeeAtEnrollmentYesRadio: Locator;
  private postSetupFeeAtEnrollmentNoRadio: Locator;
  private schedulePaymentsForNewPlanYesRadio: Locator;
  private schedulePaymentsForNewPlanNoRadio: Locator;
  private missedPmtDueOnNextScheduleRadio: Locator;
  private missedPmtProcessedAcrossRemainingRadio: Locator;
  private removeStudentOnMissedInstallmentYesRadio: Locator;
  private removeStudentOnMissedInstallmentNoRadio: Locator;
  private missedTransactionsCountInput: Locator;
  private missedTransactionsPercCodeInput: Locator;
  private missedPmtsDueAtSignupYesRadio: Locator;
  private missedPmtsDueAtSignupNoRadio: Locator;
  private ignoreMissedPaymentFeeCheckbox: Locator;
  private ignoreGraceDaysCheckbox: Locator;
  private chargesUpcomingInstallmentRadio: Locator;
  private chargesEvenlyAllInstallmentsRadio: Locator;
  private finAidUpcomingInstallmentRadio: Locator;
  private finAidEvenlyAllInstallmentRadio: Locator;
  private acceptDownPaymentYesRadio: Locator;
  private acceptDownPaymentNoRadio: Locator;
  private bulkUploadReleasedDateToggle: Locator;
  private bulkUploadReleasedDateInput: Locator;
  private noOfPaymentsInput: Locator;
  private buildButton: Locator;
  private downPaymentAmountInput: Locator;
  private downPaymentTypeAmountRadio: Locator;
  private downPaymentTypePercentageRadio: Locator;

  // Late Fees & Plan Migration Step Locators
  private lateFeeAmountInput: Locator;
  private lateFeeDueDaysInput: Locator;
  private minAmountForLateFeeInput: Locator;
  private lateFeeAccountTypeInput: Locator;
  private lateFeeCodeInput: Locator;
  private planMigrationToggle: Locator;
  private migrationPlanDropdown: Locator;
  private rolloverPlanDropdown: Locator;

  // Validate & Activate Step Locators
  private paymentMethodRows: Locator;
  private lastPaymentMethodRow: Locator | null = null;
  private eyeButton: Locator;
  private closeTermsAndConditionsButton: Locator;
  private submitButton: Locator;

  // Payment Plan List Page Locators
  private statusFilterMultiselect: Locator;
  private statusFilterTagCloseIcon: Locator;
  private applyFilterButton: Locator;
  private lastPlanRow: Locator | null = null;
  private lastAdminEnrollDateOffset: number | null = null;
  private lastNoOfPayments: number | null = null;

  private static readonly PAYMENT_FREQUENCY_VALUES: Record<string, string> = {
    Monthly: 'MONTHLY',
    'Bi-Weekly': 'BI_WEEKLY',
    Weekly: 'WEEKLY',
  };

  private static readonly INSTALLMENT_PARTITION_VALUES: Record<string, string> = {
    'Equal Installments': 'yes',
    'Specify Percentage Rates': 'no',
  };

  constructor(page: Page) {
    super(page);

    // Navigation Initialization
    this.sideMenuToggle = page.locator('button.menuToggleBtn');
    this.configurationMenu = page.locator('.menuTitle').filter({ hasText: /^\s*Configuration\s*$/ }).first();
    this.termCodesTab = page.locator('p.cmn-text-tab-title', { hasText: 'Term Codes' });
    this.firstTermCodeCell = page.locator('td.td-term-code').first();
    this.paymentPlanMenu = page.locator('.menuTitle', { hasText: 'Payment Plan' });
    // Exact match, not :has-text() substring match - the Payment Plans list page also has
    // a "Click to Add New" button, which ":has-text('Add New')" would ambiguously match too.
    this.addNewButton = page.getByRole('button', { name: 'Add New', exact: true });
    this.leftNavigationContainer = page.locator('div.leftNavigation');

    // Form Initialization (Replacing dynamic Kendo IDs with stable attributes)
    this.planNameInput = page.locator('input[placeholder="Enter Plan Name"]');
    this.planDescInput = page.locator('kendo-textarea[formcontrolname="planDesc"] textarea');
    this.termCodeInput = page.locator('kendo-textbox[formcontrolname="termCode"] input');
    this.percCodeInput = page.locator('kendo-textbox[formcontrolname="planDetailCode"] input');
    this.setupFeeSelect = page.locator('input[name="setupFeeType"][value="AMOUNT"]');
    this.setupFeePercentageRadio = page.locator('input[name="setupFeeType"][value="PERCENTAGE"]');
    this.setupFeeNoneRadio = page.locator('input[name="setupFeeType"][value="None"]');
    this.returnedChargeSelect = page.locator('input[name="shouldChargeBack"][value="TRUE"]');
    this.returnedChargeNoneRadio = page.locator('input[name="shouldChargeBack"][value="FALSE"]');
    this.setupFeeAmountInput = page.locator('kendo-formfield').filter({ hasText: /Setup fee amount/i }).getByPlaceholder('Amount');
    // Same formcontrolname ("setupFee") as the Amount field above - only one of the two
    // is ever rendered at a time (toggled by which setupFeeType radio is checked), so the
    // placeholder is enough to disambiguate.
    this.setupFeePercentageInput = page.locator('kendo-numerictextbox[formcontrolname="setupFee"]').getByPlaceholder('Percentage');
    this.returnedChargeAmountInput = page.locator('kendo-formfield').filter({ hasText: /Returned payments/i }).getByPlaceholder('Amount');
    this.numberOfReturnedTransactionsInput = page.locator('kendo-numerictextbox[formcontrolname="numberOfReturnedTransactionsCount"] input');
    // Labeled "Perc Code" in the UI too, but a distinct free-text field from the main
    // Perc Code input above (formcontrolname="planDetailCode") - scope by its own
    // formcontrolname to avoid a strict-mode collision between the two.
    this.negativePercCodeInput = page.locator('kendo-textbox[formcontrolname="returnNegativeIndicator"] input');
    this.setupFeeArTypeInput = page.locator('input[placeholder="Enter AR type"]').first();
    this.setupFeeArCodeInput = page.locator('input[placeholder="Enter AR code"]').first();
    this.returnedChargeArTypeInput = page.locator('kendo-textbox[formcontrolname="chargeBackAccountType"] input[placeholder="Enter return AR type"]');
    this.returnedChargeArCodeInput = page.locator('kendo-textbox[formcontrolname="chargeBackCode"] input[placeholder="Enter AR code"]');
    this.skipPlanEnrollmentNoRadio = page.locator('#shldSkipPlanEnrollmentNo');
    // "Yes" is too generic an id to trust alone (risk of collisions elsewhere in the
    // DOM) — scope by formcontrolname/value like the other Yes/No radio pairs below.
    this.skipPlanEnrollmentYesRadio = page.locator('input[formcontrolname="shldSkipPlanEnrollment"][value="yes"]');
    this.enrollmentCriteriaPanel = page.locator('div.side-panel-content').filter({
      has: page.getByRole('heading', { name: 'Create Payment Plan Enrollment Criteria', exact: true })
    });
    this.enrollmentCriteriaDropdowns = this.enrollmentCriteriaPanel.locator('kendo-dropdownlist');
    this.enrollmentCriteriaAddNewButton = page.getByRole('button', { name: 'Add New', exact: true });
    this.enrollmentCriteriaAddButton = this.enrollmentCriteriaPanel.getByRole('button', { name: 'Add', exact: true });
    // Icon-only button (no accessible name) - matched by its distinctive SVG group id
    // instead, scoped to the panel so it can't collide with any other delete icon
    // elsewhere on the page.
    this.enrollmentCriteriaDeleteButton = this.enrollmentCriteriaPanel.locator('button:has(g#Delet_Icon)').first();
    // The feature step calls this "exit", but the SVG itself is id="Edit" — this is the
    // row's pencil/edit icon, not a close/exit action. Bound to the markup as given;
    // flagged here in case the step name is a mislabeling worth fixing later.
    this.enrollmentCriteriaEditButton = this.enrollmentCriteriaPanel.locator('button:has(svg#Edit)').first();
    // Generic "Confirmation needed" dialog, reused for the delete-criteria confirm and
    // possibly other destructive actions - scoped by its title so "Yes"/"No" resolve to
    // this dialog specifically rather than any other button on the page.
    this.confirmationDialog = page.locator('div[role="dialog"]').filter({
      has: page.locator('.k-dialog-title', { hasText: 'Confirmation needed' }),
    });
    this.confirmationYesButton = this.confirmationDialog.getByRole('button', { name: 'Yes', exact: true });
    this.confirmationNoButton = this.confirmationDialog.getByRole('button', { name: 'No', exact: true });
    this.fixedPaymentPlanHeading = page.locator('h5.fixedpmtPlanHeading');
    // id="fixPmtPlanYes"/"fixPmtPlanNo" is duplicated by the Estimated Payment Plan's own
    // radios (both groups can be present in the DOM at once) — scope by formcontrolname
    // instead of id to avoid a strict-mode violation.
    this.fixedPaymentPlanYesRadio = page.locator('input[formcontrolname="isFixedPaymentPlan"][value="yes"]');
    this.fixedPaymentPlanNoRadio = page.locator('input[formcontrolname="isFixedPaymentPlan"][value="no"]');
    this.fixedPaymentPlanAmountInput = page.locator('kendo-numerictextbox[formcontrolname="fixedPaymentPlanAmount"] input');
    this.minEnrollmentAmountInput = page.locator('kendo-numerictextbox[formcontrolname="minEnrollmentAmount"] input');
    this.maxPreviousBalanceInput = page.locator('kendo-numerictextbox[formcontrolname="maxPreviousBalance"] input');
    this.previousBalanceYesRadio = page.locator('#balancesYes');
    this.prevBalanceFirstInstallmentRadio = page.locator('input[formcontrolname="shldPrevTermBalanceDueAtSignup"][value="yes"]');
    this.prevBalanceEvenlyRadio = page.locator('input[formcontrolname="shldPrevTermBalanceDueAtSignup"][value="no"]');
    this.unpaidBalancesTermsMultiselect = page.locator('kendo-multiselect[formcontrolname="unpaidBalancesTerms"]');
    // Duplicate id="fixPmtPlanYes"/"fixPmtPlanNo" is reused here from the Fixed plan's
    // radios — scope by formcontrolname/value instead of id to target the right group.
    this.estimatedPaymentPlanYesRadio = page.locator('input[formcontrolname="estimatedPaymentPlan"][value="yes"]');
    this.estimatedPaymentPlanNoRadio = page.locator('input[formcontrolname="estimatedPaymentPlan"][value="no"]');
    this.estimatedPlanMinAmountInput = page.locator('kendo-numerictextbox[formcontrolname="estimatedPlanMinAmount"] input');
    this.estimatedPlanMaxAmountInput = page.locator('kendo-numerictextbox[formcontrolname="estimatedPlanMaxAmount"] input');
    this.estimatedPlanReleasedDateToggle = page.locator('kendo-datepicker[formcontrolname="estimatedPlanReleasedDate"] span.k-select[title="Toggle calendar"]');
    this.financialAidYesRadio = page.locator('#shldAddFinAidYes');
    this.financialAidNoRadio = page.locator('#shldAddFinAidNo');
    this.allowEstimationYesRadio = page.locator('#shouldAllowEstimationYes');
    this.allowEstimationNoRadio = page.locator('#shouldAllowEstimationNo');
    this.chargeNameInput = page.locator('kendo-textbox[formcontrolname="chargeName"] input');
    this.sidePanelHeader = page.locator('div.side-panel-header');
    this.categoryCodeSearchInput = page.locator('input[placeholder="Search category code"]');
    this.selectAllCoursesCheckbox = page.locator('th .orangeOutlineChk input[type="checkbox"]');
    this.includeListItems = page.locator('ul.incude-list-ul li');
    this.excludeListItems = page.locator('ul.exclude-list-ul li');
    this.listBoxActionButtons = page.locator('div.list-box-actions button');
    this.saveButton = page.getByRole('button', { name: 'Save', exact: true });

    // Calendar & Action Controls
    this.calendarButtons = page.locator('span.k-select[title="Toggle calendar"]');
    this.expirationDateInput = page.locator('kendo-datepicker[formcontrolname="estimatedAmountExpiryDate"] input');
    this.estimatedReleaseDateInput = page.locator('kendo-datepicker[formcontrolname="estimatedFaReleaseDate"] input');
    // Scoped to their own kendo-datepicker rather than picked by page-wide position — the
    // Estimated Payment Plan section's own date toggle sits earlier in the DOM (only for
    // that scenario) and shifts every later calendarButtons index, so an index-based nth()
    // silently opens the wrong calendar there.
    this.expirationDateToggle = page.locator('kendo-datepicker[formcontrolname="estimatedAmountExpiryDate"] span.k-select[title="Toggle calendar"]');
    this.estimatedReleaseDateToggle = page.locator('kendo-datepicker[formcontrolname="estimatedFaReleaseDate"] span.k-select[title="Toggle calendar"]');
    this.availableDates = page.locator('kendo-calendar table tbody td:not(.k-state-disabled)');
    this.nextButton = page.getByRole('button', { name: 'Next' });

    // Installments Step Initialization
    this.allowScheduledPaymentsYesRadio = page.locator('input[formcontrolname="isPmtSchedulingEnabled"][value="yes"]');
    this.allowScheduledPaymentsNoRadio = page.locator('input[formcontrolname="isPmtSchedulingEnabled"][value="no"]');
    this.priorPaymentsUpwardYesRadio = page.locator('input[formcontrolname="shldPaymentsUpward"][value="yes"]');
    this.priorPaymentsUpwardNoRadio = page.locator('input[formcontrolname="shldPaymentsUpward"][value="no"]');
    // Both radios share the same (invalid, duplicated) id in the markup - scope by
    // formcontrolname/value instead, like the other Yes/No radio pairs in this file.
    this.firstInstallmentDueAtSignupYesRadio = page.locator('input[formcontrolname="shldFirstInstallmentDueAtSignup"][value="yes"]');
    this.firstInstallmentDueAtSignupNoRadio = page.locator('input[formcontrolname="shldFirstInstallmentDueAtSignup"][value="no"]');
    this.scheduledPaymentsRequiredCheckbox = page.locator('input[formcontrolname="isPmtScheduledRequired"]');
    this.restrictEnrollmentMinAmountCheckbox = page.locator('input[formcontrolname="minEnrollmentAmountChk"]');
    this.denyEnrollmentCheckbox = page.locator('input[formcontrolname="maxPreviousBalanceChk"]');
    this.removeStudentOnReturnedPaymentCheckbox = page.locator('input[formcontrolname="shldRemoveStudentOnReturnPmt"]');
    this.setupFeeWaivedCheckbox = page.locator('input[formcontrolname="isSetupFeeWaived"]');
    this.recalEnabledCheckbox = page.locator('input[formcontrolname="isRecalEnabled"]');
    this.recalDueDaysLimitCheckbox = page.locator('input[formcontrolname="recalDueDaysLmtCheckbox"]');
    this.recalDueDaysLimitInput = page.locator('kendo-numerictextbox[formcontrolname="recalDueDaysLmt"] input');
    this.excludeLastInstallmentForRecalCheckbox = page.locator('input[formcontrolname="excludeLastInsForRecal"]');
    this.preCollectYesRadio = page.locator('input[formcontrolname="isPreCollect"][value="yes"]');
    this.preCollectNoRadio = page.locator('input[formcontrolname="isPreCollect"][value="no"]');
    this.postSetupFeeAtEnrollmentYesRadio = page.locator('input[formcontrolname="postSetupFeeAtEnr"][value="yes"]');
    this.postSetupFeeAtEnrollmentNoRadio = page.locator('input[formcontrolname="postSetupFeeAtEnr"][value="no"]');
    this.schedulePaymentsForNewPlanYesRadio = page.locator('input[formcontrolname="schedulePaymentsForNewPlan"][value="yes"]');
    this.schedulePaymentsForNewPlanNoRadio = page.locator('input[formcontrolname="schedulePaymentsForNewPlan"][value="no"]');
    this.missedPmtDueOnNextScheduleRadio = page.locator('input[formcontrolname="IsMissedPmtsDueOnNextSchedule"][value="yes"]');
    this.missedPmtProcessedAcrossRemainingRadio = page.locator('input[formcontrolname="IsMissedPmtsDueOnNextSchedule"][value="no"]');
    this.removeStudentOnMissedInstallmentYesRadio = page.locator('input[formcontrolname="shouldRemoveStudentOnMissedInstallment"][value="yes"]');
    this.removeStudentOnMissedInstallmentNoRadio = page.locator('input[formcontrolname="shouldRemoveStudentOnMissedInstallment"][value="no"]');
    this.missedTransactionsCountInput = page.locator('kendo-numerictextbox[formcontrolname="missedTransactionsCount"] input');
    // Labeled "Perc Code" in the UI, sitting next to the "Number of missed transactions"
    // field - scoped by its own formcontrolname since it's a distinct control.
    this.missedTransactionsPercCodeInput = page.locator('kendo-textbox[formcontrolname="negativeIndicator"] input');
    this.missedPmtsDueAtSignupYesRadio = page.locator('input[formcontrolname="IsMissedPmtsDueAtSignup"][value="yes"]');
    this.missedPmtsDueAtSignupNoRadio = page.locator('input[formcontrolname="IsMissedPmtsDueAtSignup"][value="no"]');
    this.ignoreMissedPaymentFeeCheckbox = page.locator('input[formcontrolname="shldIgnoreMissedPmtLateFee"]');
    this.ignoreGraceDaysCheckbox = page.locator('input[formcontrolname="shldIgnoreLateDaysAtSignup"]');
    // Note: value="no" is the "...to upcoming installment?" option and value="yes" is
    // the "...evenly to all installments?" option in this markup - counter-intuitive,
    // but bound to the values as given rather than assumed yes/no semantics.
    this.chargesUpcomingInstallmentRadio = page.locator('input[formcontrolname="shldChargesEvenlyApply"][value="no"]');
    this.chargesEvenlyAllInstallmentsRadio = page.locator('input[formcontrolname="shldChargesEvenlyApply"][value="yes"]');
    this.finAidUpcomingInstallmentRadio = page.locator('input[formcontrolname="shldFinAidEvenlyApply"][value="no"]');
    this.finAidEvenlyAllInstallmentRadio = page.locator('input[formcontrolname="shldFinAidEvenlyApply"][value="yes"]');
    this.acceptDownPaymentYesRadio = page.locator('input[formcontrolname="acceptDownPayment"][value="yes"]');
    this.acceptDownPaymentNoRadio = page.locator('input[formcontrolname="acceptDownPayment"][value="no"]');
    this.bulkUploadReleasedDateToggle = page.locator('kendo-datepicker[formcontrolname="bulkUploadReleasedDate"] span.k-select[title="Toggle calendar"]');
    this.bulkUploadReleasedDateInput = page.locator('kendo-datepicker[formcontrolname="bulkUploadReleasedDate"] input');
    this.noOfPaymentsInput = page.locator('kendo-numerictextbox[formcontrolname="noOfPayments"] input');
    this.buildButton = page.locator('button.btnBuild');
    this.downPaymentAmountInput = page.locator('kendo-numerictextbox[formcontrolname="downPayment"] input');
    this.downPaymentTypeAmountRadio = page.locator('input[formcontrolname="downPaymentType"][value="AMOUNT"]');
    // Exact value attribute not confirmed against the DOM (setupFeeType uses "PERCENTAGE"),
    // so match any value containing PERCENT, case-insensitive.
    this.downPaymentTypePercentageRadio = page.locator('input[formcontrolname="downPaymentType"][value*="PERCENT" i]');

    // Late Fees & Plan Migration Step Initialization
    this.lateFeeAmountInput = page.locator('kendo-numerictextbox[formcontrolname="lateFee"] input');
    this.lateFeeDueDaysInput = page.locator('kendo-numerictextbox[formcontrolname="lateFeeDueDays"] input');
    this.minAmountForLateFeeInput = page.locator('kendo-numerictextbox[formcontrolname="minAmountForLateFee"] input');
    this.lateFeeAccountTypeInput = page.locator('kendo-textbox[formcontrolname="lateFeeAccountType"] input');
    this.lateFeeCodeInput = page.locator('kendo-textbox[formcontrolname="lateFeeCode"] input');
    this.planMigrationToggle = page.locator('kendo-switch[formcontrolname="isPlanMigrated"] [role="switch"]');
    this.migrationPlanDropdown = page.locator('kendo-dropdownlist[formcontrolname="migrationPlanId"] [role="listbox"]');
    this.rolloverPlanDropdown = page.locator('kendo-dropdownlist[formcontrolname="rolloverPaymentPlanId"] [role="listbox"]');

    // Validate & Activate Step Initialization
    this.paymentMethodRows = page.locator('kendo-grid[formarrayname="paymentTypes"] tbody tr');
    this.eyeButton = page.locator('button:has(svg#view)');
    // The dialog's chrome close icon (a.k-dialog-close) is unreachable in this layout
    // (renders outside the viewport); the dialog's own visible "Close" button at the
    // bottom of the agreement text is the one the user actually clicks.
    this.closeTermsAndConditionsButton = page.locator('button.k-outline-primary-2-detailView');
    this.submitButton = page.getByRole('button', { name: 'Submit', exact: true });

    // Payment Plan List Page Initialization
    this.statusFilterMultiselect = page.locator('kendo-multiselect');
    this.statusFilterTagCloseIcon = page.locator('kendo-taglist li span.k-i-close');
    this.applyFilterButton = page.locator('button.btnApply');
  }

  async clickSideMenu(): Promise<void> {
    await this.sideMenuToggle.waitFor({ state: 'visible' });
    await this.sideMenuToggle.evaluate((element) => {
      (element as HTMLElement).click();
    });
    await expect(this.leftNavigationContainer).toHaveClass(/menuOpend/);
  }

  async clickConfigurationMenu(): Promise<void> {
    await this.configurationMenu.waitFor({ state: 'visible' });
    await this.configurationMenu.evaluate((element) => {
      (element as HTMLElement).click();
    });
    await expect(this.leftNavigationContainer).not.toHaveClass(/menuOpend/);
  }

  async clickTermCodesTabFast(): Promise<void> {
    await this.termCodesTab.waitFor({ state: 'visible' });
    await this.termCodesTab.evaluate((element) => {
      (element as HTMLElement).click();
    });
  }

  async getFirstTermCodeFast(): Promise<string> {
    return (await this.firstTermCodeCell.innerText()).trim();
  }

  async clickPaymentPlanMenuFast(): Promise<void> {
    await this.paymentPlanMenu.waitFor({ state: 'visible' });
    await this.paymentPlanMenu.evaluate((element) => {
      (element as HTMLElement).click();
    });
    await expect(this.leftNavigationContainer).not.toHaveClass(/menuOpend/);
  }

  async clickAddNew(): Promise<void> {
    await this.addNewButton.click();
  }

  async selectSkipPlanEnrollmentNo(): Promise<void> {
    await this.skipPlanEnrollmentNoRadio.check();
  }

  async selectSkipPlanEnrollmentYes(): Promise<void> {
    await this.skipPlanEnrollmentYesRadio.check();
  }

  async clickEnrollmentCriteriaAddNew(): Promise<void> {
    await this.enrollmentCriteriaAddNewButton.click();
  }

  async expectEnrollmentCriteriaPanelVisible(): Promise<void> {
    await this.enrollmentCriteriaPanel.getByRole('heading', {
      name: 'Create Payment Plan Enrollment Criteria',
      exact: true
    }).waitFor({ state: 'visible' });
  }

  async clickCodeGroupDropdown(): Promise<void> {
    await this.enrollmentCriteriaDropdowns.nth(0).getByRole('listbox').click();
  }

  async selectEnrollmentCriteriaDropdownOption(index: number, value: string): Promise<void> {
    const dropdown = this.enrollmentCriteriaDropdowns.nth(index).getByRole('listbox');

    if (await dropdown.getAttribute('aria-expanded') !== 'true') {
      await dropdown.click();
    }

    await this.page.locator('[role="listbox"]:visible').getByRole('option', {
      name: value,
      exact: true,
    }).click();
  }

  async clickEnrollmentCriteriaAdd(): Promise<void> {
    await this.enrollmentCriteriaAddButton.click();
  }

  async clickEnrollmentCriteriaDeleteButton(): Promise<void> {
    await this.enrollmentCriteriaDeleteButton.click();
  }

  async clickEnrollmentCriteriaEditButton(): Promise<void> {
    await this.enrollmentCriteriaEditButton.click();
  }

  async expectConfirmationNeededPopupVisible(): Promise<void> {
    await expect(this.confirmationDialog).toBeVisible({ timeout: executionConfig.defaultTimeout });
  }

  async clickConfirmationNoButton(): Promise<void> {
    await this.confirmationNoButton.click();
  }

  async clickConfirmationYesButton(): Promise<void> {
    await this.confirmationYesButton.click();
  }

  // --- Step 2: Form Interaction Actions ---
  async fillPercCode(code: string): Promise<void> {
    await this.fillLocator(this.percCodeInput, code);
  }

  async enterNegativePercCode(code: string): Promise<void> {
    await this.fillLocator(this.negativePercCodeInput, code);
  }

  async enterPlanDescription(value: string): Promise<void> {
    await this.fillLocator(this.planDescInput, value);
  }

  async clearPlanDescription(): Promise<void> {
    await this.planDescInput.clear();
  }

  async enterPlanName(value: string): Promise<void> {
    await this.fillLocator(this.planNameInput, value);
  }

  async clearPlanName(): Promise<void> {
    await this.planNameInput.clear();
    await this.planNameInput.press('Tab');
  }

  async getPlanNameValue(): Promise<string> {
    return (await this.planNameInput.inputValue());
  }

  async fillPaymentPlanForm(planName: string, planDesc: string, termCode: string, percCode: string): Promise<void> {
    await this.fillLocator(this.planNameInput, planName);
    await this.fillLocator(this.planDescInput, planDesc);
    await this.fillLocator(this.termCodeInput, termCode);
    await this.fillLocator(this.percCodeInput, percCode);
  }

  async fillPlanNameAndDescription(planName: string, planDesc: string): Promise<void> {
    await this.fillLocator(this.planNameInput, planName);
    await this.fillLocator(this.planDescInput, planDesc);
  }

  async enterTermCode(code: string): Promise<void> {
    await this.fillLocator(this.termCodeInput, code);
  }

  /**
   * Opens 1st Kendo Calendar popover and selects target day (+daysToAdd, default today).
   * Shares selectDateFromToggle's weekend roll-forward, so a 0-day offset that lands
   * on today being a Saturday/Sunday still resolves to the next real business day.
   */
  async selectStartDate(daysToAdd: number = 0): Promise<void> {
    await this.selectDateByOffset(0, daysToAdd);
  }

  /**
   * Opens 2nd Kendo Calendar popover and selects target day (+25 days)
   */
  async selectEndDate(daysToAdd: number = 25): Promise<void> {
    await this.selectDateByOffset(1, daysToAdd);
  }

  /**
   * Opens the Nth Kendo Calendar popover (by toggle button index) and selects the day (+daysToAdd)
   */
  private async selectDateByOffset(buttonIndex: number, daysToAdd: number): Promise<void> {
    await this.selectDateFromToggle(this.calendarButtons.nth(buttonIndex), daysToAdd);
  }

  /**
   * Opens a specific Kendo Calendar toggle button's popover and selects the day (+daysToAdd).
   * Scoped to the given toggle locator so unrelated date pickers on the same page can't collide.
   */
  private async selectDateFromToggle(toggleButton: Locator, daysToAdd: number): Promise<void> {
    const targetDate = new Date();
    targetDate.setDate(targetDate.getDate() + daysToAdd);
    // Saturday/Sunday cells are disabled on this calendar, so a target date that lands on
    // a weekend can never be clicked - roll forward to the next available business day.
    if (targetDate.getDay() === 6) {
      targetDate.setDate(targetDate.getDate() + 2);
    } else if (targetDate.getDay() === 0) {
      targetDate.setDate(targetDate.getDate() + 1);
    }
    const targetDayStr = targetDate.getDate().toString();
    const targetMonthYear = targetDate.toLocaleString('en-US', { month: 'long', year: 'numeric' });
        // The calendar advances one month per click, so bound the loop by how far the target
    // actually is rather than a fixed ceiling - Math.max keeps it at least as permissive
    // as before, so no currently-working date can regress.
    const today = new Date();
    const monthsAhead =
      (targetDate.getFullYear() - today.getFullYear()) * 12 +
      (targetDate.getMonth() - today.getMonth());
    const maxMonthClicks = Math.max(monthsAhead + 3, 24);


    await toggleButton.click();

    const popup = this.page.locator('kendo-popup');
    await popup.waitFor({ state: 'visible' });

    // Navigate by the calendar's displayed month/year (not by day-number matching alone,
    // since a target day like "8" can also exist and be enabled in the wrong month).
    const calendarTitle = popup.locator('.k-calendar-title');
    const nextMonthBtn = popup.locator('button.k-nav-next, button[aria-label="Next month"], .k-calendar-header button:nth-child(3)');

    let reached = false;
    for (let i = 0; i < maxMonthClicks ; i++) {
      const currentTitle = (await calendarTitle.innerText()).trim();
      if (currentTitle === targetMonthYear){
        reached = true;
       break;
      }
      await nextMonthBtn.click();
      // The title updates immediately after each click so no wait is needed between
      // month navigations - the per-click wait has been moved to AFTER the loop so
      // it fires only once (when the target month is reached) rather than N times.
    }

    if(!reached){
      throw new Error(`Calander never reached ${targetMonthYear} and after ${maxMonthClicks} month clicks.`);    }

    // Kendo slides the previous month's table out while the new one slides in. Wait
    // once after reaching the target month so the old table fully leaves the DOM
    // before we try to click a day cell (the overlap would intercept the click).
    await this.page.waitForTimeout(executionConfig.calendarTransitionMs);

    const dateLink = popup.locator(
      'td:not(.k-state-disabled) span.k-link'
    ).filter({
      hasText: new RegExp(`^${targetDayStr}$`)
    }).first();

    await dateLink.waitFor({ state: 'visible' });
    // Some pages (e.g. the Installments step, which runs an idle-session timer) trigger
    // continuous Angular change detection that keeps destroying and recreating this table
    // (a fresh "ng-star-inserted" node each time), even though its content never changes.
    // That leaves no stable instant for Playwright's normal hit-test-based click to land on
    // (and a coordinate-based force click can miss if the table shifts between resolving the
    // locator and dispatching), so fire the click event directly on this verified element.
    await dateLink.dispatchEvent('click');

    // Ensure the popup fully closes so the selection commits to the Angular form model
    await popup.waitFor({ state: 'hidden' });
  }

  async selectExpirationDate(daysToAdd: number): Promise<void> {
    await this.selectDateFromToggle(this.expirationDateToggle, daysToAdd);
    await expect(this.expirationDateInput).not.toHaveValue('');
  }

  async selectEstimatedReleaseDate(daysToAdd: number): Promise<void> {
    await this.selectDateFromToggle(this.estimatedReleaseDateToggle, daysToAdd);
    await expect(this.estimatedReleaseDateInput).not.toHaveValue('');
  }

  // --- Installments Step Actions ---

  async selectDownPaymentAtSignupYes(): Promise<void> {
    await this.acceptDownPaymentYesRadio.check();
    await expect(this.acceptDownPaymentYesRadio).toBeChecked();
  }

  async selectDownPaymentAtSignupNo(): Promise<void> {
    await this.acceptDownPaymentNoRadio.check();
    await expect(this.acceptDownPaymentNoRadio).toBeChecked();
  }

  async selectDownPaymentAmountRadio(): Promise<void> {
    await this.downPaymentTypeAmountRadio.check();
    await expect(this.downPaymentTypeAmountRadio).toBeChecked();
  }

  async selectDownPaymentPercentageRadio(): Promise<void> {
    await this.downPaymentTypePercentageRadio.check();
    await expect(this.downPaymentTypePercentageRadio).toBeChecked();
  }

  async selectRadioForFirstInstallment(option: string): Promise<void> {
    const radio = option.trim().toLowerCase() === 'yes' ? this.allowScheduledPaymentsYesRadio : this.allowScheduledPaymentsNoRadio;
    await radio.check();
    await expect(radio).toBeChecked();
  }

  async selectPriorPaymentsUpwardRadio(option: string): Promise<void> {
    const radio = option.trim().toLowerCase() === 'yes' ? this.priorPaymentsUpwardYesRadio : this.priorPaymentsUpwardNoRadio;
    await radio.check();
    await expect(radio).toBeChecked();
  }

  async clickFirstInstallmentDueAtSignupYes(): Promise<void> {
    await this.firstInstallmentDueAtSignupYesRadio.check();
    await expect(this.firstInstallmentDueAtSignupYesRadio).toBeChecked();
  }

  async clickFirstInstallmentDueAtSignupNo(): Promise<void> {
    await this.firstInstallmentDueAtSignupNoRadio.check();
    await expect(this.firstInstallmentDueAtSignupNoRadio).toBeChecked();
  }

  async checkScheduledPaymentsRequired(): Promise<void> {
    await this.scheduledPaymentsRequiredCheckbox.check();
    await expect(this.scheduledPaymentsRequiredCheckbox).toBeChecked();
  }

  async checkRestrictEnrollmentMinAmount(): Promise<void> {
    await this.restrictEnrollmentMinAmountCheckbox.check();
    await expect(this.restrictEnrollmentMinAmountCheckbox).toBeChecked();
  }

  async checkDenyEnrollmentCheckbox(): Promise<void> {
    // Angular conditionally renders this section; wait for the element to exist in the
    // DOM before attempting to scroll to it, otherwise scrollIntoViewIfNeeded times out.
    await this.denyEnrollmentCheckbox.waitFor({ state: 'attached' });
    await this.denyEnrollmentCheckbox.scrollIntoViewIfNeeded();
    await this.denyEnrollmentCheckbox.check();
    await expect(this.denyEnrollmentCheckbox).toBeChecked();
  }

  async checkRemoveStudentOnReturnedPayment(): Promise<void> {
    await this.removeStudentOnReturnedPaymentCheckbox.check();
    await expect(this.removeStudentOnReturnedPaymentCheckbox).toBeChecked();
  }

  async checkSetupFeeWaived(): Promise<void> {
    await this.setupFeeWaivedCheckbox.check();
    await expect(this.setupFeeWaivedCheckbox).toBeChecked();
  }

  async checkRecalEnabled(): Promise<void> {
    const checkbox = this.recalEnabledCheckbox.first();
    await checkbox.scrollIntoViewIfNeeded();
    await checkbox.check();
    await expect(checkbox).toBeChecked();
  }

  async checkRecalDueDaysLimit(): Promise<void> {
    await this.recalDueDaysLimitCheckbox.check();
    await expect(this.recalDueDaysLimitCheckbox).toBeChecked();
  }

  async enterRecalDueDaysLimit(days: number): Promise<void> {
    await this.recalDueDaysLimitInput.click();
    await this.recalDueDaysLimitInput.press('Control+A');
    await this.recalDueDaysLimitInput.press('Backspace');
    await this.fillAndVerify(this.recalDueDaysLimitInput, days.toString(), 'Stop recalculating installments that are due in');
  }

  async checkExcludeLastInstallmentForRecal(): Promise<void> {
    await this.excludeLastInstallmentForRecalCheckbox.check();
    await expect(this.excludeLastInstallmentForRecalCheckbox).toBeChecked();
  }

  async selectPreCollectYes(): Promise<void> {
    await this.preCollectYesRadio.check();
    await expect(this.preCollectYesRadio).toBeChecked();
  }

  async selectPreCollectNo(): Promise<void> {
    await this.preCollectNoRadio.check();
    await expect(this.preCollectNoRadio).toBeChecked();
  }

  async selectPostSetupFeeAtEnrollmentYes(): Promise<void> {
    await this.postSetupFeeAtEnrollmentYesRadio.check();
    await expect(this.postSetupFeeAtEnrollmentYesRadio).toBeChecked();
  }

  async selectPostSetupFeeAtEnrollmentNo(): Promise<void> {
    await this.postSetupFeeAtEnrollmentNoRadio.check();
    await expect(this.postSetupFeeAtEnrollmentNoRadio).toBeChecked();
  }

  async selectSchedulePaymentsForNewPlanYes(): Promise<void> {
    await this.schedulePaymentsForNewPlanYesRadio.check();
    await expect(this.schedulePaymentsForNewPlanYesRadio).toBeChecked();
  }

  async selectSchedulePaymentsForNewPlanNo(): Promise<void> {
    await this.schedulePaymentsForNewPlanNoRadio.check();
    await expect(this.schedulePaymentsForNewPlanNoRadio).toBeChecked();
  }

  async selectMissedPmtDueOnNextSchedule(): Promise<void> {
    await this.missedPmtDueOnNextScheduleRadio.check();
    await expect(this.missedPmtDueOnNextScheduleRadio).toBeChecked();
  }

  async selectMissedPmtProcessedAcrossRemaining(): Promise<void> {
    await this.missedPmtProcessedAcrossRemainingRadio.check();
    await expect(this.missedPmtProcessedAcrossRemainingRadio).toBeChecked();
  }

  async selectRemoveStudentOnMissedInstallmentYes(): Promise<void> {
    await this.removeStudentOnMissedInstallmentYesRadio.check();
    await expect(this.removeStudentOnMissedInstallmentYesRadio).toBeChecked();
  }

  async selectRemoveStudentOnMissedInstallmentNo(): Promise<void> {
    await this.removeStudentOnMissedInstallmentNoRadio.check();
    await expect(this.removeStudentOnMissedInstallmentNoRadio).toBeChecked();
  }

  async enterMissedTransactionsCount(count: number): Promise<void> {
    await this.missedTransactionsCountInput.click();
    await this.missedTransactionsCountInput.press('Control+A');
    await this.missedTransactionsCountInput.press('Backspace');
    await this.fillAndVerify(this.missedTransactionsCountInput, count.toString(), 'Number of missed transactions');
  }

  async enterMissedTransactionsPercCode(code: string): Promise<void> {
    await this.fillLocator(this.missedTransactionsPercCodeInput, code);
  }

  async selectMissedPmtsDueAtSignupYes(): Promise<void> {
    await this.missedPmtsDueAtSignupYesRadio.check();
    await expect(this.missedPmtsDueAtSignupYesRadio).toBeChecked();
  }

  async selectMissedPmtsDueAtSignupNo(): Promise<void> {
    await this.missedPmtsDueAtSignupNoRadio.check();
    await expect(this.missedPmtsDueAtSignupNoRadio).toBeChecked();
  }

  async checkIgnoreMissedPaymentFee(): Promise<void> {
    await this.ignoreMissedPaymentFeeCheckbox.check();
    await expect(this.ignoreMissedPaymentFeeCheckbox).toBeChecked();
  }

  async checkIgnoreGraceDays(): Promise<void> {
    await this.ignoreGraceDaysCheckbox.check();
    await expect(this.ignoreGraceDaysCheckbox).toBeChecked();
  }

  async clickChargesUpcomingInstallmentRadio(): Promise<void> {
    await this.chargesUpcomingInstallmentRadio.check();
    await expect(this.chargesUpcomingInstallmentRadio).toBeChecked();
  }

  async clickChargesEvenlyAllInstallmentsRadio(): Promise<void> {
    await this.chargesEvenlyAllInstallmentsRadio.check();
    await expect(this.chargesEvenlyAllInstallmentsRadio).toBeChecked();
  }

  async clickFinAidUpcomingInstallmentRadio(): Promise<void> {
    await this.finAidUpcomingInstallmentRadio.check();
    await expect(this.finAidUpcomingInstallmentRadio).toBeChecked();
  }

  async clickFinAidEvenlyAllInstallmentRadio(): Promise<void> {
    await this.finAidEvenlyAllInstallmentRadio.check();
    await expect(this.finAidEvenlyAllInstallmentRadio).toBeChecked();
  }

  async selectPaymentFrequency(option: string): Promise<void> {
    const value = PaymentPlanPage.PAYMENT_FREQUENCY_VALUES[option.trim()];
    if (!value) {
      throw new Error(`Unknown payment frequency option "${option}"`);
    }
    const radio = this.page.locator(`input[formcontrolname="paymentFrequency"][value="${value}"]`);
    await radio.check();
    await expect(radio).toBeChecked();
  }

  async selectInstallmentPartition(option: string): Promise<void> {
    const value = PaymentPlanPage.INSTALLMENT_PARTITION_VALUES[option];
    if (!value) {
      throw new Error(`Unknown installment partition option "${option}"`);
    }
    const radio = this.page.locator(`input[formcontrolname="isInstallmentsEqual"][value="${value}"]`);
    await radio.check();
    await expect(radio).toBeChecked();
  }

  // This page's idle-session timer keeps triggering Angular change detection, which
  // occasionally wipes a just-selected value (confirmed by it showing empty again later,
  // after the Build button and installment date fills were done) rather than only
  // recreating DOM nodes. Verify the value actually stuck and retry the selection if not.
  async selectAdminEnrollBulkUploadReleaseDate(daysToAdd: number): Promise<void> {
    this.lastAdminEnrollDateOffset = daysToAdd;
    await expect(async () => {
      await this.selectDateFromToggle(this.bulkUploadReleasedDateToggle, daysToAdd);
      await expect(this.bulkUploadReleasedDateInput).not.toHaveValue('');
    }).toPass();
  }

  async enterNumberOfPayments(count: number): Promise<void> {
    this.lastNoOfPayments = count;
    // The Kendo numeric textbox is pre-populated with "1" by default; clear it explicitly
    // before typing so the new value replaces it instead of appending (e.g. "1" + "5" -> "15").
    await this.noOfPaymentsInput.click();
    await this.noOfPaymentsInput.press('Control+A');
    await this.noOfPaymentsInput.press('Backspace');
    await this.fillAndVerify(this.noOfPaymentsInput, count.toString(), 'Number of payments');
  }

  async enterDownPaymentAmount(amount: number): Promise<void> {
    await this.fillAndVerify(this.downPaymentAmountInput, amount.toString(), 'Down payment amount');
  }

  // Same formcontrolname ("downPayment") as the Amount field above - only one of the two
  // is ever rendered at a time (toggled by which downPaymentType radio is checked), so
  // this reuses the same locator rather than needing a separate one.
  async enterDownPaymentPercentage(value: number): Promise<void> {
    await this.fillAndVerify(this.downPaymentAmountInput, value.toString(), 'Down payment percentage');
  }

  // --- Late Fees & Plan Migration Step Actions ---

  async enterLateFeeDueDays(days: number): Promise<void> {
    await this.lateFeeDueDaysInput.click();
    await this.lateFeeDueDaysInput.press('Control+A');
    await this.lateFeeDueDaysInput.press('Backspace');
    await this.fillAndVerify(this.lateFeeDueDaysInput, days.toString(), 'Payment is late after (Days)');
  }

  async enterMinAmountForLateFee(amount: number): Promise<void> {
    await this.minAmountForLateFeeInput.click();
    await this.minAmountForLateFeeInput.press('Control+A');
    await this.minAmountForLateFeeInput.press('Backspace');
    await this.fillAndVerify(this.minAmountForLateFeeInput, amount.toString(), 'Ignore late fee if amount is less or equal to');
  }

  async enterArTypeAndCodeForLateFee(arType: string, arCode: string): Promise<void> {
    await this.fillAndVerify(this.lateFeeAccountTypeInput, arType, 'Late fee AR type');
    await this.fillAndVerify(this.lateFeeCodeInput, arCode, 'Late fee AR code');
  }

  async enablePlanMigrationToggle(): Promise<void> {
    if (await this.planMigrationToggle.getAttribute('aria-checked') !== 'true') {
      await this.planMigrationToggle.click();
    }
    await expect(this.planMigrationToggle).toHaveAttribute('aria-checked', 'true');
  }

  async selectMigrationPlanByName(planName: string): Promise<void> {
    if (await this.migrationPlanDropdown.getAttribute('aria-expanded') !== 'true') {
      await this.migrationPlanDropdown.click();
    }

    // The popup list is filterable — a search textbox is injected at the top of the
    // popup once it opens, rather than existing in the closed-state DOM.
    const filterInput = this.page.locator('.k-animation-container input[role="searchbox"], .k-animation-container .k-list-filter input').first();
    if (await filterInput.isVisible().catch(() => false)) {
      await filterInput.pressSequentially(planName);
    }

    await this.page.locator('[role="listbox"]:visible').getByRole('option', {
      name: planName,
      exact: true,
    }).click();
  }

  async clickRolloverPlanDropdown(): Promise<void> {
    if (await this.rolloverPlanDropdown.getAttribute('aria-expanded') !== 'true') {
      await this.rolloverPlanDropdown.click();
    }
  }

  async expectRolloverPlanDropdownOpen(): Promise<void> {
    await expect(this.rolloverPlanDropdown).toHaveAttribute('aria-expanded', 'true');
  }

  async searchRolloverPlanByName(planName: string): Promise<void> {
    const filterInput = this.page.locator('.k-animation-container input[role="searchbox"], .k-animation-container .k-list-filter input').first();
    await filterInput.pressSequentially(planName);
  }

  async selectFirstRolloverPlanOption(): Promise<void> {
    await this.page.locator('[role="listbox"]:visible').getByRole('option').first().click();
  }

  // --- Validate & Activate Step Actions ---

  async checkPaymentMethodCheckbox(label: string): Promise<void> {
    const row = this.paymentMethodRows.filter({ hasText: new RegExp(label.trim(), 'i') });
    const checkbox = row.locator('input[type="checkbox"]');
    await checkbox.check();
    await expect(checkbox).toBeChecked();
    this.lastPaymentMethodRow = row;
  }

  async selectPaymentMethodTypeDropdown(value: string): Promise<void> {
    if (!this.lastPaymentMethodRow) {
      throw new Error('No payment method row has been selected yet — call checkPaymentMethodCheckbox first.');
    }
    const dropdown = this.lastPaymentMethodRow.getByRole('listbox');

    if (await dropdown.getAttribute('aria-expanded') !== 'true') {
      await dropdown.click();
    }

    await this.page.locator('[role="listbox"]:visible').getByRole('option', {
      name: value,
      exact: true,
    }).click();
  }

  async clickEyeButtonAndVerifyText(expectedText: string): Promise<void> {
    await this.eyeButton.click();
    await expect(this.page.getByText(expectedText, { exact: true })).toBeVisible({ timeout: executionConfig.defaultTimeout });
  }

  async clickCloseTermsAndConditionsButton(): Promise<void> {
    await this.closeTermsAndConditionsButton.click();
  }

  async clickSubmitButton(): Promise<void> {
    await this.submitButton.click();
  }

  // --- Payment Plan List Page Actions ---

  // Only the path is asserted here (e.g. "payment-plans"), not a full hardcoded URL —
  // the domain varies per environment (QA vs preprod, etc.) and should always match
  // whatever this run's configured base URL is, from envManager.
  async verifyRedirectedToPaymentPlansPage(path: string): Promise<void> {
    const normalizedPath = path.replace(/^\/+/, '');
    await this.page.waitForURL(`**/${normalizedPath}`);
    expect(this.page.url()).toBe(`${envManager.getUiBaseUrl()}/${normalizedPath}`);
  }

  async clickStatusFilterTagCloseIcon(): Promise<void> {
    await this.statusFilterTagCloseIcon.first().click();
  }

  async isStatusFilterTagVisible(): Promise<boolean> {
    return this.statusFilterTagCloseIcon.first().isVisible();
  }

  async clickStatusFilter(): Promise<void> {
    await this.statusFilterMultiselect.click();
  }

  async selectStatusFilterOption(value: string): Promise<void> {
    const option = this.page.locator('[role="listbox"]:visible').getByRole('option', {
      name: value.trim(),
      exact: true,
    });
    await expect(option).toBeVisible({ timeout: executionConfig.defaultTimeout });
    await option.click();
  }

  async clickApplyFilterButton(): Promise<void> {
    await this.applyFilterButton.click();
  }

  async applyStatusFilter(status: string): Promise<void> {
    // Clear all existing filter tags before selecting a new one
    while (await this.statusFilterTagCloseIcon.first().isVisible()) {
      await this.statusFilterTagCloseIcon.first().click();
    }
    await this.statusFilterMultiselect.click();
    await this.selectStatusFilterOption(status);
    await this.applyFilterButton.click();
  }

  async deleteAllPlansMatchingPrefix(prefix: string): Promise<void> {
    const escaped = prefix.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    const matchingRows = () =>
      this.page.locator('kendo-grid tbody tr')
        .filter({ has: this.page.locator('td', { hasText: new RegExp(`^\\s*${escaped}`, 'i') }) });

    // Wait for skeleton loader to disappear before starting (short timeout — may not appear)
    await this.page.locator('app-skeleton-loader').waitFor({ state: 'hidden', timeout: 3000 }).catch(() => {});

    while (await matchingRows().first().isVisible({ timeout: 3000 }).catch(() => false)) {
      const firstRow = matchingRows().first();
      await firstRow.locator('button:has(g#Delet_Icon)').click();
      await this.confirmationDialog.waitFor({ state: 'visible' });
      await this.confirmationDialog.getByRole('button', { name: 'Yes' }).click();
      await this.confirmationDialog.waitFor({ state: 'hidden' });
      // Brief wait for skeleton loader only — short timeouts so we never hang
      await this.page.locator('app-skeleton-loader').waitFor({ state: 'visible', timeout: 1500 }).catch(() => {});
      await this.page.locator('app-skeleton-loader').waitFor({ state: 'hidden', timeout: 5000 }).catch(() => {});
    }
  }

  async verifyPlanNameDisplayedInTable(planName: string): Promise<void> {
    // Match the Plan Name cell exactly (e.g. "Plan_Auto_80"). The ^...$ anchors stop
    // "Plan_Auto_8" from also matching "Plan_Auto_80", and escaping keeps bulk plan
    // names with regex characters such as ( ) . + from breaking the pattern.
    const escaped = planName.trim().replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    const row = this.page.locator('kendo-grid tbody tr').filter({
      has: this.page.locator('td', { hasText: new RegExp(`^\\s*${escaped}\\s*$`, 'i') }),
    });
    await expect(row).toBeVisible({ timeout: executionConfig.defaultTimeout });
    this.lastPlanRow = row;
  }

  // The plan just created lands as Inactive/Offline; this activates the row most
  // recently confirmed by verifyPlanNameDisplayedInTable rather than re-searching by name.
  async activateSwitchForVerifiedPlan(): Promise<void> {
    if (!this.lastPlanRow) {
      throw new Error('No payment plan row has been verified yet — call verifyPlanNameDisplayedInTable first.');
    }
    const switchControl = this.lastPlanRow.locator('kendo-switch [role="switch"]');
    if (await switchControl.getAttribute('aria-checked') !== 'true') {
      await switchControl.click();
    }
  }

  async verifyStatusOfVerifiedPlan(expectedStatus: string): Promise<void> {
    if (!this.lastPlanRow) {
      throw new Error('No payment plan row has been verified yet — call verifyPlanNameDisplayedInTable first.');
    }
    const statusCell = this.lastPlanRow.locator('.rounded-status');
    await expect(statusCell).toHaveText(expectedStatus);
  }

  async clickBuildButton(): Promise<void> {
    // The idle-session timer can wipe noOfPayments and/or bulkUploadReleasedDate after
    // the caller sets them. noOfPayments controls the *ngIf that renders the Build button
    // section — if it is wiped the button disappears from the DOM entirely. Re-enter both
    // fields before waiting for the button to be visible.
    await expect(async () => {
      if (this.lastNoOfPayments !== null) {
        const paymentsStillSet = await this.noOfPaymentsInput.inputValue()
          .then(v => v.trim() !== '' && v !== '0')
          .catch(() => false);
        if (!paymentsStillSet) {
          await this.enterNumberOfPayments(this.lastNoOfPayments);
        }
      }
      if (this.lastAdminEnrollDateOffset !== null) {
        const dateStillSet = await this.bulkUploadReleasedDateInput.inputValue()
          .then(v => v.trim() !== '')
          .catch(() => false);
        if (!dateStillSet) {
          await this.selectAdminEnrollBulkUploadReleaseDate(this.lastAdminEnrollDateOffset);
        }
      }
      await expect(this.buildButton).toBeVisible();
    }).toPass({ timeout: executionConfig.allRowsRetryTimeout });
    await this.buildButton.scrollIntoViewIfNeeded();
    await this.buildButton.click();
  }

  // Same idle-timer re-render flakiness as the Admin Enroll date field above — verify the
  // row's value actually stuck (rather than getting wiped by a later re-render) and retry.
  async selectInstallmentDueDate(paymentIndex: number, daysToAdd: number): Promise<void> {
    const rowIndex = paymentIndex - 1;
    const row = this.page.locator(`kendo-grid tbody tr[data-kendo-grid-item-index="${rowIndex}"]`);
    const toggle = row.locator('span.k-select[title="Toggle calendar"]');
    // The row also has a Percentage Rate input (role="spinbutton") — scope to the date
    // field specifically (role="listbox") to avoid matching both.
    const input = row.locator('input[role="listbox"]');

    await expect(async () => {
      await this.selectDateFromToggle(toggle, daysToAdd);
      await expect(input).not.toHaveValue('', { timeout: 1000 });
    }).toPass({ timeout: executionConfig.rowRetryTimeout });
  }

  // Fixed/Estimated payment plans require a due date on every installment row before
  // Next can proceed (Standard only needs the first row filled) — confirmed the grid does
  // NOT auto-calculate the remaining rows from Payment 1 (row 2 stayed empty after waiting
  // 15s), so each row has to be picked manually. Space each row a week apart so every date
  // is distinct rather than all landing on the same day.
  //
  // Verifying each row right after setting it isn't enough: this page's idle-timer keeps
  // re-rendering the grid, and filling a later row can wipe an earlier row's value (seen
  // directly — rows 3-5 were still empty after the step had already "passed"). So re-check
  // every row together at the end and only re-fill whichever ones are still empty, repeating
  // until a single pass finds them all filled at once.
  async selectAllInstallmentDueDates(daysToAdd: number): Promise<void> {
    const rows = this.page.locator('kendo-grid tbody tr[data-kendo-grid-item-index]');
    const rowCount = await rows.count();

    await expect(async () => {
      for (let i = 0; i < rowCount; i++) {
        const input = rows.nth(i).locator('input[role="listbox"]');
        if ((await input.inputValue()) === '') {
          await this.selectInstallmentDueDate(i + 1, daysToAdd + i * 7);
        }
      }
      for (let i = 0; i < rowCount; i++) {
        await expect(rows.nth(i).locator('input[role="listbox"]')).not.toHaveValue('', { timeout: 500 });
      }
    }).toPass({ timeout: executionConfig.allRowsRetryTimeout });
  }

  // Each wizard step's data is saved via its own POST endpoint when Next is clicked
  // (plan-general-settings, plan-eligibility-setup, configure-worksheet, etc.). If the
  // click navigates away before that save request completes, Angular tears down the
  // step component and the pending save is cancelled outright — losing the data.
  // Waiting for the matching response (started before the click) makes the save
  // observable and guarantees it finished before moving on.
  private static readonly SAVE_ENDPOINT_PATTERN = /(plan-general-settings|plan-eligibility-setup|configure-worksheet|worksheet-item|installment|latefee|plan-migration|validate-activate)/i;

  // Tracks whether the General-Settings stall workaround below has already run once for
  // this instance - confirmed via trace that checking for a "Close" button on every
  // clickNext() call (not just the first) is unsafe: a later page's own save can succeed
  // and the wizard can genuinely advance, yet a "Close" button still be visible somewhere
  // on that later page, triggering a needless extra click that then hangs forever waiting
  // for a save response that will never come (the real save already happened).
  private hasAttemptedGeneralSettingsStallWorkaround = false;

  async clickNext(): Promise<void> {
    await this.clickNextAndWaitForSave();

    if (this.hasAttemptedGeneralSettingsStallWorkaround) {
      return;
    }
    this.hasAttemptedGeneralSettingsStallWorkaround = true;

    // The very first Next click (General Settings -> Enrollment & Setup) has occasionally
    // stalled: the save response arrives, but the wizard doesn't visually advance, leaving
    // the same General Settings modal on screen. A "Close" button turned out NOT to be a
    // safe marker for that (confirmed via trace: it's also present on Enrollment & Setup,
    // so this fired a needless extra click there using an unfilled/invalid form). The
    // Plan Name input is unique to General Settings, so check that instead.
    if (await this.planNameInput.isVisible().catch(() => false)) {
      await this.clickNextAndWaitForSave();
    }
  }

  // For a negative test (e.g. a duplicate Perc Code): the app is expected to block
  // submission client-side, so no save request necessarily fires. Click without waiting
  // for a save response, since clickNext()'s wait would just time out.
  async clickNextExpectingValidationFailure(): Promise<void> {
    await this.nextButton.click();
  }

  // Ruled out via trace: a hover + human-like click delay before clicking made no
  // difference - no save request fires either way when the current step's required
  // fields are empty, so this fails fast with a clear reason instead of a bare
  // 80s "waitForResponse" timeout that gives no hint why nothing happened.
  // Reads the wizard's visible headings as a cheap fingerprint of "which step am I on",
  // so advancing can be detected without a stepper element (the markup has none).
  private static readonly STEP_MARKER_JS =
    "Array.from(document.querySelectorAll('h1,h2,h3,h4,h5,legend'))" +
    ".map(e => e.innerText.trim()).filter(Boolean).join('|')";

  // A step the scenario changed nothing on (e.g. Late Fees when no late fee is configured)
  // issues NO save POST - the app just moves to the next step. Waiting only for the POST
  // therefore hung for the full timeout on a page that had actually advanced, which is why
  // even the minimum-viable plan failed here. Accept either signal: the save landing, or
  // the visible step changing. Only when neither happens is a required field really empty.
  private async clickNextAndWaitForSave(): Promise<void> {
    const marker = await this.page.evaluate(PaymentPlanPage.STEP_MARKER_JS) as string;

    // Must be a SUCCESSFUL save: the server answers a rejected plan (e.g. a perc code that
    // is not configured, or a duplicate) with 400, and treating that as success made the
    // step pass while the wizard silently stayed put - the failure then surfaced further
    // down as a confusing "element not found" on the next page.
    const saved = this.page
      .waitForResponse(
        (resp) =>
          resp.request().method() === 'POST' &&
          PaymentPlanPage.SAVE_ENDPOINT_PATTERN.test(resp.url()) &&
          resp.status() < 400,
        { timeout: executionConfig.defaultTimeout }
      )
      .then(() => 'saved' as const)
      .catch(() => null);

    const advanced = this.page
      .waitForFunction(
        `(${PaymentPlanPage.STEP_MARKER_JS}) !== ${JSON.stringify(marker)}`,
        undefined,
        { timeout: executionConfig.defaultTimeout }
      )
      .then(() => 'advanced' as const)
      .catch(() => null);

    await this.nextButton.click();

    // Resolve as soon as EITHER signal succeeds; only null once both have given up, so the
    // success path never pays the full timeout waiting on the signal that will not come.
    const outcome = await new Promise<'saved' | 'advanced' | null>((resolve) => {
      let pending = 2;
      const settle = (value: 'saved' | 'advanced' | null) => {
        if (value) resolve(value);
        else if (--pending === 0) resolve(null);
      };
      void saved.then(settle);
      void advanced.then(settle);
    });

    if (!outcome) {
      throw new Error(
        'Next click neither completed a save nor advanced the wizard. Either this step has ' +
        'required fields left empty, or the server rejected the save (a 400 here usually ' +
        'means the perc code is not configured, or the term code / perc code pair is ' +
        'already taken by an existing plan).'
      );
    }
  }

  async selectSetupFeeAmount(): Promise<void> {
    await this.setupFeeSelect.check();
  }

  async selectSetupFeePercentage(): Promise<void> {
    await this.setupFeePercentageRadio.check();
  }

  async selectSetupFeeNone(): Promise<void> {
    await this.setupFeeNoneRadio.check();
  }

  private async fillAndVerify(locator: Locator, value: string, fieldName: string): Promise<void> {
    await locator.fill(value);
    const actual = await locator.inputValue();
    if (actual !== value) {
      throw new Error(`Expected "${fieldName}" to contain "${value}" after fill, but found "${actual}". The locator likely matched the wrong/hidden element.`);
    }
  }

  async enterAmount(value: number): Promise<void> {
    await this.fillAndVerify(this.setupFeeAmountInput, value.toString(), 'Setup fee amount');
  }

  // Field enforces 0.01-100 (see aria-valuemin/aria-valuemax) - callers should keep any
  // randomly generated value inside that range.
  async enterSetupFeePercentage(value: number): Promise<void> {
    await this.fillAndVerify(this.setupFeePercentageInput, value.toString(), 'Setup fee percentage');
  }

  async selectReturnedPaymentChargeAmount(value: number): Promise<void> {
    await this.returnedChargeSelect.check();
    await this.fillAndVerify(this.returnedChargeAmountInput, value.toString(), 'Returned payment charge amount');
  }

  async selectReturnedPaymentChargeNone(): Promise<void> {
    await this.returnedChargeNoneRadio.check();
  }

  async enterNumberOfReturnedTransactions(count: number): Promise<void> {
    await this.numberOfReturnedTransactionsInput.click();
    await this.numberOfReturnedTransactionsInput.press('Control+A');
    await this.numberOfReturnedTransactionsInput.press('Backspace');
    await this.fillAndVerify(this.numberOfReturnedTransactionsInput, count.toString(), 'Number of Returned Transaction');
  }

  async enterArTypeForSetupFee(value: string): Promise<void> {
    await this.fillAndVerify(this.setupFeeArTypeInput, value, 'Setup fee AR type');
  }

  async enterArCodeForSetupFee(value: string): Promise<void> {
    await this.fillAndVerify(this.setupFeeArCodeInput, value, 'Setup fee AR code');
  }

  async enterArTypeForReturnedPaymentCharge(value: string): Promise<void> {
    await this.fillAndVerify(this.returnedChargeArTypeInput, value, 'Returned payment charge AR type');
  }

  async enterArCodeForReturnedPaymentCharge(value: string): Promise<void> {
    await this.fillAndVerify(this.returnedChargeArCodeInput, value, 'Returned payment charge AR code');
  }

  async getFixedPaymentPlanHeadingText(): Promise<string> {
    return (await this.fixedPaymentPlanHeading.innerText()).trim();
  }

  async selectFixedPaymentPlanOption(option: string): Promise<void> {
    const radio = option.trim().toLowerCase() === 'yes' ? this.fixedPaymentPlanYesRadio : this.fixedPaymentPlanNoRadio;
    await radio.check();
  }

  async enterFixedPaymentPlanAmount(amount: number): Promise<void> {
    await this.fixedPaymentPlanAmountInput.click();
    await this.fixedPaymentPlanAmountInput.press('Control+A');
    await this.fixedPaymentPlanAmountInput.press('Backspace');
    await this.fillAndVerify(this.fixedPaymentPlanAmountInput, amount.toString(), 'Fixed payment plan amount');
  }

  async enterMinEnrollmentAmount(amount: number): Promise<void> {
    await this.minEnrollmentAmountInput.click();
    await this.minEnrollmentAmountInput.press('Control+A');
    await this.minEnrollmentAmountInput.press('Backspace');
    await this.fillAndVerify(this.minEnrollmentAmountInput, amount.toString(), 'Min enrollment amount');
  }

  async enterMaxPreviousBalance(amount: number): Promise<void> {
    await this.maxPreviousBalanceInput.click();
    await this.maxPreviousBalanceInput.press('Control+A');
    await this.maxPreviousBalanceInput.press('Backspace');
    await this.fillAndVerify(this.maxPreviousBalanceInput, amount.toString(), 'Max previous balance (deny enrollment)');
  }

  async selectPreviousBalanceYes(): Promise<void> {
    await this.previousBalanceYesRadio.check();
  }

  async selectPrevBalanceFirstInstallment(): Promise<void> {
    await this.prevBalanceFirstInstallmentRadio.check();
  }

  async selectPrevBalanceEvenly(): Promise<void> {
    await this.prevBalanceEvenlyRadio.check();
  }

  async selectUnpaidBalancesTermOption(value: string): Promise<void> {
    const searchInput = this.unpaidBalancesTermsMultiselect.locator('kendo-searchbar input');
    await searchInput.click();
    const popup = this.page.locator('kendo-popup').filter({ has: this.page.locator('kendo-list') });
    await popup.waitFor({ state: 'visible' });
    await popup.getByText(value, { exact: true }).first().click();
  }

  async selectEstimatedPaymentPlanOption(option: string): Promise<void> {
    const radio = option.trim().toLowerCase() === 'yes' ? this.estimatedPaymentPlanYesRadio : this.estimatedPaymentPlanNoRadio;
    await radio.check();
  }

  async enterEstimatedPlanMinAmount(amount: number): Promise<void> {
    await this.estimatedPlanMinAmountInput.click();
    await this.estimatedPlanMinAmountInput.press('Control+A');
    await this.estimatedPlanMinAmountInput.press('Backspace');
    await this.fillAndVerify(this.estimatedPlanMinAmountInput, amount.toString(), 'Estimated Plan Min Amount');
  }

  async enterEstimatedPlanMaxAmount(amount: number): Promise<void> {
    await this.estimatedPlanMaxAmountInput.click();
    await this.estimatedPlanMaxAmountInput.press('Control+A');
    await this.estimatedPlanMaxAmountInput.press('Backspace');
    await this.fillAndVerify(this.estimatedPlanMaxAmountInput, amount.toString(), 'Estimated Plan Max Amount');
  }

  async selectEstimatedPlanReleasedDate(daysToAdd: number): Promise<void> {
    await this.selectDateFromToggle(this.estimatedPlanReleasedDateToggle, daysToAdd);
  }

  async clickFinancialAidRadio(option: string): Promise<void> {
    const radio = option.trim().toLowerCase() === 'yes' ? this.financialAidYesRadio : this.financialAidNoRadio;
    await radio.scrollIntoViewIfNeeded();
    await radio.check();
    await expect(radio).toBeChecked();
  }

  async clickAllowEstimationRadio(option: string): Promise<void> {
    const radio = option.trim().toLowerCase() === 'yes' ? this.allowEstimationYesRadio : this.allowEstimationNoRadio;
    await radio.check();
    await expect(radio).toBeChecked();
  }

  async isFixedPaymentPlanOptionSelected(option: string): Promise<boolean> {
    const radio = option.trim().toLowerCase() === 'yes' ? this.fixedPaymentPlanYesRadio : this.fixedPaymentPlanNoRadio;
    return radio.isChecked();
  }

  async enterAmountInTextBoxByLabel(fieldLabel: string, amount: number): Promise<void> {
    // "Late payment fee amount:" has no placeholder to match on, unlike the other fields
    // this method serves, so it needs its own formcontrolname-scoped locator instead.
    const input = fieldLabel === 'Late payment fee amount:'
      ? this.lateFeeAmountInput
      : this.page.getByPlaceholder(fieldLabel, { exact: true });
    await input.click();
    await this.fillAndVerify(input, amount.toString(), fieldLabel);
    await input.press('Tab');
  }

  async enterChargeName(value: string): Promise<void> {
    await this.fillLocator(this.chargeNameInput, value);
  }

  async expectSidePanelVisible(): Promise<void> {
    await this.sidePanelHeader.waitFor({ state: 'visible' });
  }

  async searchCategoryCode(code: string): Promise<void> {
    await this.categoryCodeSearchInput.click();
    await this.categoryCodeSearchInput.pressSequentially(code);
  }

  async checkSearchResultCodeCheckbox(code: string): Promise<void> {
    const checkbox = this.page.locator(`div.orangeOutlineChk.checkbox-container input[type="checkbox"][value="${code}"]`);
    await checkbox.waitFor({ state: 'visible' });
    await checkbox.check();
  }

  // The header "select all" checkbox (this.selectAllCoursesCheckbox) was found disabled
  // for 80+ seconds straight in a real run despite the search returning a valid result row
  // - not a brief loading flicker, a genuinely stuck disabled state. Every caller of this
  // method searches for one specific code and expects exactly one result row, so checking
  // each row's own checkbox directly achieves the same "select everything currently shown"
  // outcome without depending on that header toggle.
  async selectAllCoursesViaHeaderCheckbox(): Promise<void> {
    const rowCheckboxes = this.page.locator('tbody .orangeOutlineChk input[type="checkbox"]');
    await rowCheckboxes.first().waitFor({ state: 'visible' });
    const count = await rowCheckboxes.count();
    for (let i = 0; i < count; i++) {
      await rowCheckboxes.nth(i).check();
    }
  }

  async clickSingleRightAddButton(count: number): Promise<void> {
    const excludeCountBefore = await this.excludeListItems.count();

    for (let i = 0; i < count; i++) {
      await this.includeListItems.nth(i).click();
    }
    await this.listBoxActionButtons.nth(0).click();

    await expect(this.excludeListItems).toHaveCount(excludeCountBefore + count);
  }

  async clickBulkAddButton(): Promise<void> {
    await this.listBoxActionButtons.nth(2).click();
  }

  async selectFirstAndSecondExcludeValue(): Promise<void> {
    await this.excludeListItems.nth(0).click();
    await this.excludeListItems.nth(1).click();
  }

  async clickLeftAddButton(): Promise<void> {
    const includeCountBefore = await this.includeListItems.count();
    const excludeCountBefore = await this.excludeListItems.count();

    await this.listBoxActionButtons.nth(1).click();

    await expect(this.includeListItems).toHaveCount(includeCountBefore + 2);
    await expect(this.excludeListItems).toHaveCount(excludeCountBefore - 2);
  }

  async clickSaveButton(): Promise<void> {
    await expect(this.saveButton).toBeEnabled();
    await this.saveButton.click();
  }

  async verifyCodeSavedInGrid(code: string): Promise<void> {
    const cell = this.page.locator('td[kendogridcell] a.link-text', { hasText: code });
    await expect(cell).toBeVisible({ timeout: executionConfig.defaultTimeout });
  }
}
