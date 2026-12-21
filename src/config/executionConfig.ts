import dotenv from 'dotenv';

dotenv.config();

export type ArtifactMode = 'off' | 'retain-on-failure' | 'on';

function readBoolean(name: string, defaultValue: boolean): boolean {
  const value = process.env[name]?.trim().toLowerCase();
  if (value === undefined || value === '') return defaultValue;
  return ['true', '1', 'yes'].includes(value);
}

function readNumber(name: string, defaultValue: number): number {
  const value = Number(process.env[name]);
  // > 0, not >= 0 - a 0ms timeout is never an intentional value (Number('') and
  // Number('0000') both evaluate to 0, so an empty or all-zeros .env entry silently
  // became a real config value instead of falling back to defaultValue).
  return Number.isFinite(value) && value > 0 ? value : defaultValue;
}

function readArtifactMode(name: string, defaultValue: ArtifactMode): ArtifactMode {
  const value = process.env[name]?.trim().toLowerCase();
  return value === 'off' || value === 'on' || value === 'retain-on-failure'
    ? value
    : defaultValue;
}

export const executionConfig = {
  headless: readBoolean('HEADLESS', true),
  slowMo: readNumber('SLOW_MO', 0),
  // Applied to every context in browserFactory. This QA environment serves its JS/CSS
  // bundles slowly on a cold HTTP cache (measured: single chunks taking 20-30s), so the
  // first navigation of a run needs more headroom than Playwright's 30s default.
  defaultTimeout: readNumber('DEFAULT_TIMEOUT', 30000),
  // Cucumber's per-step cap. Must comfortably exceed DEFAULT_TIMEOUT, since a single
  // step can spend that budget more than once (cold navigation, then the post-login
  // redirect) before it finishes.
  stepTimeout: readNumber('STEP_TIMEOUT', 60000),
  // Retry budgets for the installment due-date pickers. The all-rows budget must stay
  // below STEP_TIMEOUT, otherwise Cucumber kills the step before toPass reports its error.
  rowRetryTimeout: readNumber('ROW_RETRY_TIMEOUT', 15000),
  allRowsRetryTimeout: readNumber('ALL_ROWS_RETRY_TIMEOUT', 45000),
  // Kendo calendar slides the outgoing month table out before the new one settles.
  // The title updates immediately but the old table still intercepts clicks for a moment.
  // 200ms covers the default Kendo animation; raise via CALENDAR_TRANSITION_MS if flaky.
  calendarTransitionMs: readNumber('CALENDAR_TRANSITION_MS', 200),
  // Pay Now amount (CAD) is random per run within this range. The page accepts 3 - 50,000.
  // Pay Now: how many student IDs to try on step 3 before giving up (used/unknown IDs are skipped)
  studentIdMaxAttempts: readNumber('STUDENT_ID_MAX_ATTEMPTS', 10),
  // Student term payments: random amount per student within this range
  studentPaymentMinAmount: readNumber('STUDENT_PAYMENT_MIN_AMOUNT', 100),
  studentPaymentMaxAmount: readNumber('STUDENT_PAYMENT_MAX_AMOUNT', 1000),
  payNowMinAmount: readNumber('PAY_NOW_MIN_AMOUNT', 50),
  payNowMaxAmount: readNumber('PAY_NOW_MAX_AMOUNT', 500),
  traceMode: readArtifactMode('TRACE_MODE', 'retain-on-failure'),
  videoMode: readArtifactMode('VIDEO_MODE', 'off')
};
