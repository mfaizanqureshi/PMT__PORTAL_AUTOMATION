import { query } from '@anthropic-ai/claude-agent-sdk';
import type { FailureCase, Verdict } from './types.mjs';

export interface AgentOptions {
  model: string;
  effort: 'low' | 'medium' | 'high' | 'xhigh' | 'max';
  maxTurns: number;
  maxBudgetUsdPerFailure: number;
}

const SYSTEM_PROMPT = `You are a senior QA automation engineer triaging failed end-to-end tests in a
Playwright + Cucumber + TypeScript repository (features in tests/features, step definitions in
tests/steps, page objects in src/ui/pages, API clients in src/api, hooks in tests/hooks).

For the ONE failing scenario you are given, decide why it failed and who must act:

- product_bug    The application misbehaves (wrong value, 5xx, broken flow, JS error in the app) and the
                 test's expectation is still correct. Owner: dev.
- flaky_test     The test passes and fails on the same code: race conditions, missing/implicit waits,
                 fixed sleeps, animations, order dependence or shared state (@sharedSession), test data
                 collisions. Owner: qa.
- outdated_test  The application changed on purpose (renamed label, new locator, new step in the flow,
                 changed copy or business rule) and the test was not updated. Owner: qa.
- test_code_bug  A defect in the test code itself (wrong step binding, TypeError in a step/page object,
                 bad fixture data, broken hook). Owner: qa.
- environment    The test environment, test data, credentials, network or a third-party service was
                 unavailable or slow; neither app code nor test code is wrong. Owner: devops.
- unknown        Evidence is insufficient. Say exactly what is missing.

How to investigate:
1. Read the feature file at the given line and the step definition that failed, then the page object
   or API helper it calls. Check the locator/expectation against what the error and trace show.
2. Look at the screenshot if one is given (use Read on the .png) to see what the page actually showed.
3. Use git (log/diff/blame/show) on the test files involved to see whether they changed recently.
   This repository contains only tests, not the application, so "the app changed" can only be inferred
   from the page/response contents versus the test's expectations.
4. Weigh the rerun results and run history heavily: a scenario that passes when rerun alone is almost
   never a product bug.
5. Distinguishing product_bug from outdated_test: if the UI shows a coherent, intentional-looking change
   (element renamed/moved, new required field) it is outdated_test; if it shows an error, wrong
   number, missing data or a server error it is product_bug.

Rules: you are read-only. Never edit files and never run tests. Do not read .env files or print
secrets. Keep evidence concrete (file:line, quoted error text, HTTP status, screenshot observation).
When category is flaky_test, outdated_test or test_code_bug, put a minimal unified diff in
suggestedPatch that would fix the test; otherwise leave it empty. Suggest @flaky in suggestedTags only
for flaky_test.`;

const VERDICT_SCHEMA = {
  type: 'object',
  additionalProperties: false,
  required: ['category', 'confidence', 'owner', 'summary', 'rootCause', 'evidence', 'recommendedAction', 'suggestedTags', 'suggestedPatch'],
  properties: {
    category: { type: 'string', enum: ['product_bug', 'flaky_test', 'outdated_test', 'test_code_bug', 'environment', 'unknown'] },
    confidence: { type: 'string', enum: ['high', 'medium', 'low'] },
    owner: { type: 'string', enum: ['dev', 'qa', 'devops'] },
    summary: { type: 'string', description: 'One sentence a manager can read.' },
    rootCause: { type: 'string' },
    evidence: { type: 'array', items: { type: 'string' } },
    recommendedAction: { type: 'string' },
    suggestedTags: { type: 'array', items: { type: 'string' } },
    suggestedPatch: { type: 'string', description: 'Unified diff, or empty string.' },
  },
} as const;

function buildPrompt(c: FailureCase): string {
  const a = c.attempt;
  const section = (title: string, body: string | string[] | undefined) => {
    const text = Array.isArray(body) ? body.map((b) => `- ${b}`).join('\n') : body;
    return text ? `## ${title}\n${text}\n` : '';
  };
  return [
    `# Failed scenario: ${a.name}`,
    section('Location', `${a.uri}:${a.line}\nTags: ${a.tags.join(' ') || '(none)'}`),
    section('Failed step', a.failedStep ? `${a.failedStep.text}\nStep definition: ${a.failedStep.stepDefinition ?? 'n/a'}` : `status ${a.status}`),
    section('Error', '```\n' + (a.errorMessage ?? '(no message)').slice(0, 6000) + '\n```'),
    section('Isolated reruns', c.rerun.attempts.length ? c.rerun.attempts.join(', ') : 'not rerun'),
    section('Run history (oldest -> newest, P=pass F=fail)', c.history ? `${c.history.recent} (${c.history.failures}/${c.history.runs} failed, ${c.history.flips} flips)` : 'no history yet'),
    section('Pre-computed signals (hints, verify them)', c.signals),
    c.trace ? section('Playwright trace: failed actions', c.trace.failedActions) : '',
    c.trace ? section('Playwright trace: HTTP errors', c.trace.httpErrors.length ? c.trace.httpErrors : ['none']) : '',
    c.trace ? section('Playwright trace: console errors', c.trace.consoleErrors.length ? c.trace.consoleErrors : ['none']) : '',
    c.trace?.lastUrl ? section('Last page URL', c.trace.lastUrl) : '',
    section('Screenshot(s)', a.screenshotPaths),
    'Investigate, then return your verdict.',
  ].join('\n');
}

/** Asks Claude (via the Agent SDK) to classify one failure. */
export async function classifyFailure(c: FailureCase, opts: AgentOptions): Promise<{ verdict?: Verdict; costUsd: number; error?: string }> {
  const q = query({
    prompt: buildPrompt(c),
    options: {
      cwd: process.cwd(),
      model: opts.model,
      effort: opts.effort,
      systemPrompt: SYSTEM_PROMPT,
      maxTurns: opts.maxTurns,
      maxBudgetUsd: opts.maxBudgetUsdPerFailure,
      outputFormat: { type: 'json_schema', schema: VERDICT_SCHEMA as unknown as Record<string, unknown> },
      // Read-only investigation: only these tools exist for the agent...
      tools: ['Read', 'Grep', 'Glob', 'Bash'],
      // ...and only these calls run without a prompt. 'dontAsk' denies everything else.
      allowedTools: ['Read', 'Grep', 'Glob', 'Bash(git log:*)', 'Bash(git diff:*)', 'Bash(git blame:*)', 'Bash(git show:*)'],
      disallowedTools: ['Read(./.env)', 'Read(**/.env)', 'Read(**/.env.*)'],
      permissionMode: 'dontAsk',
      // Don't pick up the developer's personal Claude Code settings, hooks or CLAUDE.md files.
      settingSources: [],
    },
  });

  let costUsd = 0;
  for await (const message of q) {
    if (message.type !== 'result') continue;
    costUsd = message.total_cost_usd;
    if (message.subtype === 'success' && message.structured_output) {
      return { verdict: message.structured_output as Verdict, costUsd };
    }
    return { costUsd, error: message.subtype === 'success' ? 'no structured output returned' : message.subtype };
  }
  return { costUsd, error: 'agent ended without a result' };
}
