// Swagger: ConfigurePaymentPlanGeneralSettingsCommand (POST /v2/PaymentPlan/plan-general-settings)
export interface PlanGeneralSettingsRequest {
  paymentPlanId: string; // '' to create a new plan
  planName: string;
  planDesc: string;
  termCode: string;
  paymentPlanCode: string;
  planDetailCode: string; // the "Perc code"
  enrollmentStartDate: string; // yyyy-MM-dd
  enrollmentEndDate: string; // yyyy-MM-dd, must be in the future
  isPlanMigrated: boolean;
  migrationPlanId: string | null;
  planEnrollmentCriteriaAttributes: unknown[];
}
