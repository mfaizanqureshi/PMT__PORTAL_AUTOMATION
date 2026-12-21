import type { HistoryStats, RerunResult, ScenarioAttempt, TraceSummary } from './types.mjs';

/**
 * Cheap, deterministic hints computed before the model is asked. They are passed to the
 * agent as evidence (not as the answer), and they also make the report readable when
 * the agent is switched off with --no-agent.
 */
export function computeSignals(a: ScenarioAttempt, rerun: RerunResult, history?: HistoryStats, trace?: TraceSummary): string[] {
  const s: string[] = [];
  const err = a.errorMessage ?? '';

  // Rerun behaviour is the strongest flakiness evidence.
  const passes = rerun.attempts.filter((x) => x === 'PASSED').length;
  if (rerun.attempts.length) {
    if (passes === rerun.attempts.length) s.push(`RERUN: passed ${passes}/${rerun.attempts.length} isolated reruns -> flaky or order/shared-state dependent`);
    else if (passes > 0) s.push(`RERUN: passed ${passes}/${rerun.attempts.length} isolated reruns -> intermittent (flaky)`);
    else s.push(`RERUN: failed all ${rerun.attempts.length} isolated reruns -> deterministic failure`);
  }
  if (a.tags.includes('@sharedSession') && passes > 0) s.push('TAG: @sharedSession and passes alone -> likely state leaking from an earlier scenario in the shared browser session');
  if (a.tags.includes('@flaky')) s.push('TAG: already tagged @flaky');

  if (history && history.runs >= 3) {
    s.push(`HISTORY: ${history.failures}/${history.runs} recent runs failed, ${history.flips} pass/fail flips (${history.recent})`);
    if (history.flips >= 2) s.push('HISTORY: flips between pass and fail across runs -> flaky');
    if (history.recent.endsWith('PF') || /P+F+$/.test(history.recent)) s.push('HISTORY: started failing recently after a passing streak -> regression (app change) or test drift');
  }

  // Error shape.
  if (/strict mode violation/i.test(err)) s.push('ERROR: strict mode violation -> locator matches several elements (UI changed or locator too broad)');
  if (/waiting for (locator|getBy)|locator\.\w+: Timeout/i.test(err)) s.push('ERROR: timed out waiting for a locator -> element missing/renamed (outdated locator) or page slow');
  if (/function timed out, ensure the (promise|callback)/i.test(err)) s.push('ERROR: Cucumber step timeout (STEP_TIMEOUT) -> slow environment or a wait that never resolves');
  if (/expect\(.*\)\.(to\w+)|Expected:|Received:/i.test(err)) s.push('ERROR: assertion mismatch -> app returned a different value; compare expected vs received');
  if (/net::ERR_|ECONNREFUSED|ENOTFOUND|ECONNRESET|ETIMEDOUT|socket hang up|EAI_AGAIN/i.test(err)) s.push('ERROR: network/connection error -> environment or service down');
  if (/Undefined|Ambiguous|is not defined|Cannot read propert|TypeError|ReferenceError/i.test(err) || a.status === 'UNDEFINED' || a.status === 'AMBIGUOUS') {
    s.push('ERROR: JS/step-binding error -> bug in the test code itself');
  }
  if (/\b(4\d\d|5\d\d)\b.*(status|response)|status(code)?\W+(4\d\d|5\d\d)/i.test(err)) s.push('ERROR: HTTP error status in the failure message');
  if (a.failedStep?.isHook) s.push('STEP: failed inside a Before/After hook -> setup/teardown or environment problem');

  if (trace) {
    const fiveXX = trace.httpErrors.filter((h) => /^5\d\d|^FAILED/.test(h));
    if (fiveXX.length) s.push(`TRACE: ${fiveXX.length} server error(s)/failed requests during the scenario, e.g. ${fiveXX[0]}`);
    if (trace.consoleErrors.some((c) => c.startsWith('[pageerror]') || c.startsWith('[error]'))) s.push('TRACE: browser console/page errors present');
  }
  return s;
}

/** Normalises an error so identical failures across scenarios share one model call. */
export function errorSignature(a: ScenarioAttempt): string {
  const firstLines = (a.errorMessage ?? a.status)
    .split('\n')
    .filter((l) => !/^\s+at /.test(l))
    .slice(0, 4)
    .join(' ');
  return `${a.failedStep?.stepDefinition ?? a.failedStep?.text ?? ''}|${firstLines}`
    .replace(/\d+(\.\d+)?m?s\b/g, 'N')
    .replace(/[0-9a-f]{8,}/gi, 'H')
    .replace(/\d+/g, 'N')
    .replace(/\s+/g, ' ')
    .slice(0, 400);
}
