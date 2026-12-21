/**
 * Test triage agent for the Playwright + Cucumber suite.
 *
 *   npm run triage -- tests/features/ui --tags @smoke
 *   npm run triage -- --from report/triage/run.ndjson      (analyse an existing run, don't execute)
 *   npm run triage -- tests/features/api --no-agent        (signals only, no Claude calls)
 *
 * Steps: run Cucumber -> collect failures -> rerun each failure alone -> read traces, history
 * and error shape -> ask Claude (Agent SDK, read-only) to classify -> write report/triage/*.
 */
import 'dotenv/config';
import path from 'node:path';
import { classifyFailure, type AgentOptions } from './agent.mjs';
import { runCucumber } from './cucumberRunner.mjs';
import { History } from './history.mjs';
import { finalAttempts, parseMessages } from './messages.mjs';
import { printSummary, writeReports } from './report.mjs';
import { computeSignals, errorSignature } from './signals.mjs';
import { summarizeTrace } from './traceSummary.mjs';
import type { FailureCase, Status } from './types.mjs';

const OUT_DIR = path.join('report', 'triage');

function parseArgs(argv: string[]) {
  const opts = {
    reruns: Number(process.env.TRIAGE_RERUNS ?? 2),
    agent: true,
    from: undefined as string | undefined,
    maxFailures: Number(process.env.TRIAGE_MAX_FAILURES ?? 25),
    budget: Number(process.env.TRIAGE_BUDGET_USD_PER_FAILURE ?? 1),
    skipRerunTags: (process.env.TRIAGE_SKIP_RERUN_TAGS ?? '').split(/[\s,]+/).filter(Boolean),
    cucumberArgs: [] as string[],
  };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === '--reruns') opts.reruns = Number(argv[++i]);
    else if (a === '--no-agent') opts.agent = false;
    else if (a === '--from') opts.from = argv[++i];
    else if (a === '--max-failures') opts.maxFailures = Number(argv[++i]);
    else if (a === '--budget') opts.budget = Number(argv[++i]);
    else opts.cucumberArgs.push(a);
  }
  return opts;
}

async function main() {
  const startedAt = new Date();
  const opts = parseArgs(process.argv.slice(2));
  const agentOpts: AgentOptions = {
    model: process.env.TRIAGE_MODEL ?? 'claude-opus-5-5',
    effort: (process.env.TRIAGE_EFFORT as AgentOptions['effort']) ?? 'high',
    maxTurns: Number(process.env.TRIAGE_MAX_TURNS ?? 30),
    maxBudgetUsdPerFailure: opts.budget,
  };

  // 1. Main run (or an existing message stream).
  let mainExit = 0;
  let messagesFile = opts.from;
  if (!messagesFile) {
    messagesFile = path.join(OUT_DIR, 'run.ndjson');
    console.log(`▶ Running cucumber ${opts.cucumberArgs.join(' ')}`);
    mainExit = await runCucumber({ args: opts.cucumberArgs, messagesFile });
  }
  const { final, retriedThenPassed } = finalAttempts(parseMessages(messagesFile));
  const failed = final.filter((a) => a.status !== 'PASSED' && a.status !== 'SKIPPED');
  console.log(`\n▶ ${final.length} scenarios, ${failed.length} failed, ${retriedThenPassed.length} passed only after retry`);

  const history = new History();
  const cases: FailureCase[] = [];

  // 2. Rerun each failure on its own and gather evidence.
  for (const [i, attempt] of failed.entries()) {
    const rerunStatuses: Status[] = [];
    const skip = attempt.tags.some((t) => opts.skipRerunTags.includes(t));
    if (!skip && i < opts.maxFailures) {
      for (let r = 1; r <= opts.reruns; r++) {
        console.log(`  ↻ rerun ${r}/${opts.reruns}: ${attempt.name}`);
        const file = path.join(OUT_DIR, 'reruns', `${i}-${r}.ndjson`);
        await runCucumber({ args: [`${attempt.uri}:${attempt.line}`], messagesFile: file, profile: 'rerun', quiet: true });
        const rerun = parseMessages(file).find((x) => x.uri === attempt.uri && x.line === attempt.line);
        rerunStatuses.push(rerun?.status ?? 'UNKNOWN');
      }
    }
    const trace = attempt.tracePaths.length ? summarizeTrace(attempt.tracePaths[attempt.tracePaths.length - 1]) : undefined;
    const stats = history.stats(attempt.key);
    const rerun = { attempts: rerunStatuses };
    const rerunClass = rerunStatuses.length === 0 ? 'none' : rerunStatuses.every((s) => s === 'PASSED') ? 'pass' : rerunStatuses.some((s) => s === 'PASSED') ? 'mixed' : 'fail';
    cases.push({
      attempt,
      rerun,
      history: stats,
      trace,
      signals: computeSignals(attempt, rerun, stats, trace),
      signature: `${rerunClass}|${errorSignature(attempt)}`,
    });
  }

  // 3. Ask Claude to classify. Identical failures (same step + error + rerun behaviour) share one call.
  let totalCostUsd = 0;
  if (opts.agent && cases.length) {
    const bySignature = new Map<string, FailureCase>();
    for (const [i, c] of cases.entries()) {
      const twin = bySignature.get(c.signature);
      if (twin?.verdict) { c.verdict = twin.verdict; c.verdictFrom = twin.attempt.key; continue; }
      if (i >= opts.maxFailures) continue;
      console.log(`  🤖 classifying (${i + 1}/${cases.length}): ${c.attempt.name}`);
      try {
        const { verdict, costUsd, error } = await classifyFailure(c, agentOpts);
        totalCostUsd += costUsd;
        c.costUsd = costUsd;
        if (verdict) { c.verdict = verdict; bySignature.set(c.signature, c); }
        else console.warn(`     ⚠ no verdict: ${error}`);
      } catch (err) {
        console.warn(`     ⚠ agent failed: ${(err as Error).message}`);
      }
    }
  }

  // 4. History + reports.
  history.record(final);
  history.save();
  const { markdown, json } = writeReports({ startedAt, args: opts.cucumberArgs, scenarios: final, failures: cases, retriedThenPassed, totalCostUsd, outDir: OUT_DIR });
  printSummary(cases);
  console.log(`\n📄 ${markdown}\n📄 ${json}${opts.agent ? `\n💲 agent cost ≈ $${totalCostUsd.toFixed(2)}` : ''}`);

  // Never hide a red build: exit non-zero whenever the suite had failures.
  process.exit(failed.length || mainExit ? 1 : 0);
}

main().catch((err) => {
  console.error(err);
  process.exit(2);
});
