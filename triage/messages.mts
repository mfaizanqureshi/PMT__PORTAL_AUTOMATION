import fs from 'node:fs';
import type { ScenarioAttempt, Status } from './types.mjs';

/** Media type the After hook uses to tell the agent where a scenario's artifacts were saved. */
export const ARTIFACT_MEDIA_TYPE = 'application/vnd.triage.artifacts+json';

/* Minimal shapes of the Cucumber messages we read (see @cucumber/messages). */
type Envelope = Record<string, any>;

/**
 * Parses a Cucumber message stream (--format message:file.ndjson) into one entry per
 * scenario execution. Retries (--retry) produce several attempts for the same key.
 */
export function parseMessages(file: string): ScenarioAttempt[] {
  if (!fs.existsSync(file)) return [];
  const envelopes: Envelope[] = fs
    .readFileSync(file, 'utf8')
    .split(/\r?\n/)
    .filter(Boolean)
    .map((line) => JSON.parse(line));

  const astLines = new Map<string, number>();   // gherkin AST node id -> line
  const pickles = new Map<string, any>();
  const stepDefs = new Map<string, string>();   // stepDefinition id -> "file:line"
  const hooks = new Map<string, string>();
  const testCases = new Map<string, any>();
  const started = new Map<string, { testCaseId: string; startedAt: number }>();
  const results = new Map<string, { status: Status; failedStepId?: string; error?: string; finishedAt?: number }>();
  const artifacts = new Map<string, { traces: string[]; screenshots: string[] }>();

  const walkAst = (node: any) => {
    if (!node || typeof node !== 'object') return;
    if (typeof node.id === 'string' && node.location?.line) astLines.set(node.id, node.location.line);
    for (const value of Object.values(node)) {
      if (Array.isArray(value)) value.forEach(walkAst);
      else if (value && typeof value === 'object') walkAst(value);
    }
  };
  const toMs = (ts?: { seconds: number; nanos: number }) => (ts ? ts.seconds * 1000 + ts.nanos / 1e6 : 0);
  const ref = (s?: { uri?: string; location?: { line: number } }) =>
    s?.uri ? `${s.uri.replace(/\\/g, '/')}:${s.location?.line ?? '?'}` : undefined;

  for (const e of envelopes) {
    if (e.gherkinDocument) walkAst(e.gherkinDocument.feature);
    else if (e.pickle) pickles.set(e.pickle.id, e.pickle);
    else if (e.stepDefinition) stepDefs.set(e.stepDefinition.id, ref(e.stepDefinition.sourceReference) ?? '');
    else if (e.hook) hooks.set(e.hook.id, ref(e.hook.sourceReference) ?? '');
    else if (e.testCase) testCases.set(e.testCase.id, e.testCase);
    else if (e.testCaseStarted) {
      started.set(e.testCaseStarted.id, { testCaseId: e.testCaseStarted.testCaseId, startedAt: toMs(e.testCaseStarted.timestamp) });
    } else if (e.testStepFinished) {
      const { testCaseStartedId, testStepId, testStepResult } = e.testStepFinished;
      const current = results.get(testCaseStartedId) ?? { status: 'PASSED' as Status };
      const status = (testStepResult?.status ?? 'UNKNOWN') as Status;
      // First non-passing step decides the scenario's status and error.
      if (current.status === 'PASSED' && status !== 'PASSED') {
        current.status = status;
        current.failedStepId = testStepId;
        // `message` holds the full error text + stack; exception.stackTrace alone has only the frames.
        const ex = testStepResult?.exception;
        current.error = testStepResult?.message || [ex?.message, ex?.stackTrace].filter(Boolean).join('\n') || undefined;
      }
      results.set(testCaseStartedId, current);
    } else if (e.testCaseFinished) {
      const r = results.get(e.testCaseFinished.testCaseStartedId) ?? { status: 'PASSED' as Status };
      r.finishedAt = toMs(e.testCaseFinished.timestamp);
      results.set(e.testCaseFinished.testCaseStartedId, r);
    } else if (e.attachment?.mediaType === ARTIFACT_MEDIA_TYPE && e.attachment.testCaseStartedId) {
      try {
        const body = JSON.parse(e.attachment.body);
        const a = artifacts.get(e.attachment.testCaseStartedId) ?? { traces: [], screenshots: [] };
        if (body.trace) a.traces.push(body.trace);
        if (body.screenshot) a.screenshots.push(body.screenshot);
        artifacts.set(e.attachment.testCaseStartedId, a);
      } catch { /* ignore malformed attachment */ }
    }
  }

  const attempts: ScenarioAttempt[] = [];
  for (const [startedId, s] of started) {
    const testCase = testCases.get(s.testCaseId);
    const pickle = testCase && pickles.get(testCase.pickleId);
    if (!pickle) continue;
    const r = results.get(startedId) ?? { status: 'UNKNOWN' as Status };
    // For Scenario Outlines the last AST id is the Examples row - rerunning file:rowLine runs just that row.
    const line = astLines.get(pickle.astNodeIds[pickle.astNodeIds.length - 1]) ?? astLines.get(pickle.astNodeIds[0]) ?? 0;
    const uri = String(pickle.uri).replace(/\\/g, '/');

    let failedStep: ScenarioAttempt['failedStep'];
    if (r.failedStepId) {
      const step = testCase.testSteps.find((ts: any) => ts.id === r.failedStepId);
      if (step?.hookId) {
        failedStep = { text: 'Before/After hook', stepDefinition: hooks.get(step.hookId), isHook: true };
      } else if (step) {
        const pickleStep = pickle.steps.find((ps: any) => ps.id === step.pickleStepId);
        failedStep = {
          text: pickleStep?.text ?? '?',
          stepDefinition: step.stepDefinitionIds?.map((id: string) => stepDefs.get(id)).filter(Boolean).join(', ') || undefined,
          isHook: false,
        };
      }
    }
    const art = artifacts.get(startedId);
    attempts.push({
      key: `${uri}::${pickle.name}::${line}`,
      uri,
      line,
      name: pickle.name,
      tags: (pickle.tags ?? []).map((t: any) => t.name),
      status: r.status,
      failedStep,
      errorMessage: r.error,
      tracePaths: art?.traces ?? [],
      screenshotPaths: art?.screenshots ?? [],
      durationMs: r.finishedAt ? Math.max(0, r.finishedAt - s.startedAt) : 0,
    });
  }
  return attempts;
}

/** Collapses retries: a scenario's final attempt wins, earlier failed attempts are returned separately. */
export function finalAttempts(attempts: ScenarioAttempt[]): { final: ScenarioAttempt[]; retriedThenPassed: ScenarioAttempt[] } {
  const byKey = new Map<string, ScenarioAttempt[]>();
  for (const a of attempts) byKey.set(a.key, [...(byKey.get(a.key) ?? []), a]);
  const final: ScenarioAttempt[] = [];
  const retriedThenPassed: ScenarioAttempt[] = [];
  for (const list of byKey.values()) {
    const last = list[list.length - 1];
    final.push(last);
    const firstFail = list.find((a) => a.status === 'FAILED');
    if (last.status === 'PASSED' && firstFail) retriedThenPassed.push(firstFail);
  }
  return { final, retriedThenPassed };
}
