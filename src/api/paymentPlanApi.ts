import { ApiClient, ApiResult } from './client/apiClient';
import percCodes from '../fixtures/percCodes.json';
import { PlanGeneralSettingsRequest } from '../types/paymentPlan';

// PaymentPlan list/lookup endpoints take their filters as base64-encoded JSON in ?request=
const encodeRequest = (filter: object): string => Buffer.from(JSON.stringify(filter)).toString('base64');

export interface CreatedPlan {
  paymentPlanId: string;
  planName: string;
  termCode: string;
  percCode: string;
}

// (termCode, perc code) pairs are shared with the UI matrix suite, so pick one no existing plan
// uses, on a term whose enrollment window is still open (the API rejects a past end date).
export async function createTestPaymentPlan(client: ApiClient): Promise<{ result: ApiResult; plan?: CreatedPlan }> {
  const plans = await client.send('GET', '/v2/PaymentPlan/payment-plans', {
    params: { request: encodeRequest({ IsActive: null, searchKey: null, limit: 1000, offset: 0, status: null }) },
  });
  const used = new Set((plans.body?.data?.records ?? []).map((p: any) => `${p.termCode}|${p.planDetailCode}`));

  const today = new Date().toISOString().slice(0, 10);
  const terms = await client.send('GET', '/v2/PaymentPlan/term-codes', {
    params: { request: encodeRequest({ limit: 0, offSet: 0, search: '' }) },
  });

  for (const term of (terms.body?.data?.records ?? []).filter((t: any) => t.termEndDate > today)) {
    const percCode = (percCodes as string[]).find((code) => !used.has(`${term.termCode}|${code}`));
    if (!percCode) {
      continue;
    }

    const planName = `API-AUTO-${Date.now()}`;
    const request: PlanGeneralSettingsRequest = {
      paymentPlanId: '',
      planName,
      planDesc: `${planName} (API automation - safe to delete)`,
      termCode: term.termCode,
      paymentPlanCode: '',
      planDetailCode: percCode,
      enrollmentStartDate: term.termBeginDate > today ? term.termBeginDate : today,
      enrollmentEndDate: term.termEndDate,
      isPlanMigrated: false,
      migrationPlanId: null,
      planEnrollmentCriteriaAttributes: [],
    };
    const result = await client.send('POST', '/v2/PaymentPlan/plan-general-settings', { body: request });
    const plan = result.status === 200 && typeof result.body?.data === 'string'
      ? { paymentPlanId: result.body.data, planName, termCode: term.termCode, percCode }
      : undefined;
    return { result, plan };
  }

  throw new Error('No free (termCode, perc code) pair with an open enrollment window on this environment.');
}

export async function deletePaymentPlan(client: ApiClient, paymentPlanId: string): Promise<ApiResult> {
  return client.send('POST', '/v2/PaymentPlan/delete-payment-plan', { body: { id: paymentPlanId } });
}
