export type Status = 'PASSED' | 'FAILED' | 'SKIPPED' | 'PENDING' | 'UNDEFINED' | 'AMBIGUOUS' | 'UNKNOWN';

/** One execution of one scenario (pickle). */
export interface ScenarioAttempt {
  key: string;            // stable id used for history: uri::name::line
  uri: string;            // tests/features/ui/payments.feature
  line: number;           // scenario (or example row) line, used for file:line reruns
  name: string;
  tags: string[];
  status: Status;
  failedStep?: {
    text: string;         // "When I click on \"Pay\""
    keyword?: string;
    stepDefinition?: string; // tests/steps/ui/paymentPlanStep.ts:47
    isHook: boolean;
  };
  errorMessage?: string;
  tracePaths: string[];
  screenshotPaths: string[];
  durationMs: number;
}

export interface RerunResult {
  attempts: Status[];     // isolated reruns of a failed scenario
}

export interface TraceSummary {
  failedActions: string[];  // "click locator('#pay') -> Timeout 30000ms exceeded."
  consoleErrors: string[];
  httpErrors: string[];     // "500 POST https://.../api/plans"
  lastUrl?: string;
}

export interface HistoryStats {
  runs: number;
  failures: number;
  flips: number;            // pass<->fail transitions, a strong flakiness signal
  recent: string;           // e.g. "PPFPP" oldest -> newest
}

export type Category =
  | 'product_bug'
  | 'flaky_test'
  | 'outdated_test'
  | 'test_code_bug'
  | 'environment'
  | 'unknown';

export interface Verdict {
  category: Category;
  confidence: 'high' | 'medium' | 'low';
  owner: 'dev' | 'qa' | 'devops';
  summary: string;
  rootCause: string;
  evidence: string[];
  recommendedAction: string;
  suggestedTags: string[];
  suggestedPatch: string;
}

export interface FailureCase {
  attempt: ScenarioAttempt;
  rerun: RerunResult;
  history?: HistoryStats;
  trace?: TraceSummary;
  signals: string[];        // deterministic hints computed before asking the model
  signature: string;        // normalised error, used to group identical failures
  verdict?: Verdict;
  verdictFrom?: string;     // key of the case whose verdict was reused (same signature)
  costUsd?: number;
}
