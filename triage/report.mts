import fs from 'node:fs';
import path from 'node:path';
import type { Category, FailureCase, ScenarioAttempt } from './types.mjs';

const LABEL: Record<Category | 'unclassified', string> = {
  product_bug: '🐞 Product bug (dev)',
  flaky_test: '🎲 Flaky test (QA)',
  outdated_test: '🛠️ Test needs update (QA)',
  test_code_bug: '🧪 Test code bug (QA)',
  environment: '🌐 Environment / infra (DevOps)',
  unknown: '❓ Unknown',
  unclassified: '⏳ Not classified',
};
const ORDER: (Category | 'unclassified')[] = ['product_bug', 'outdated_test', 'test_code_bug', 'flaky_test', 'environment', 'unknown', 'unclassified'];

export interface ReportInput {
  startedAt: Date;
  args: string[];
  scenarios: ScenarioAttempt[];
  failures: FailureCase[];
  retriedThenPassed: ScenarioAttempt[];
  totalCostUsd: number;
  outDir: string;
}

export function writeReports(r: ReportInput): { markdown: string; json: string } {
  fs.mkdirSync(r.outDir, { recursive: true });
  const passed = r.scenarios.filter((s) => s.status === 'PASSED').length;
  const groups = new Map<string, FailureCase[]>();
  for (const f of r.failures) {
    const k = f.verdict?.category ?? 'unclassified';
    groups.set(k, [...(groups.get(k) ?? []), f]);
  }

  const md: string[] = [];
  md.push(`# Test triage report`, '');
  md.push(`Run: ${r.startedAt.toISOString()}  ·  Args: \`${r.args.join(' ') || '(default)'}\``, '');
  md.push(`| Scenarios | Passed | Failed | Passed after retry | Agent cost |`, `|---|---|---|---|---|`);
  md.push(`| ${r.scenarios.length} | ${passed} | ${r.failures.length} | ${r.retriedThenPassed.length} | $${r.totalCostUsd.toFixed(2)} |`, '');

  md.push(`## Summary by category`, '', `| Category | Count |`, `|---|---|`);
  for (const k of ORDER) if (groups.get(k)?.length) md.push(`| ${LABEL[k]} | ${groups.get(k)!.length} |`);
  md.push('');

  for (const k of ORDER) {
    const list = groups.get(k);
    if (!list?.length) continue;
    md.push(`## ${LABEL[k]}`, '');
    for (const f of list) {
      const a = f.attempt;
      const v = f.verdict;
      md.push(`### ${a.name}`);
      md.push(`\`${a.uri}:${a.line}\`  ·  ${a.tags.join(' ')}`, '');
      if (v) {
        md.push(`**${v.summary}** _(confidence: ${v.confidence}${f.verdictFrom ? ', same error as another scenario' : ''})_`, '');
        md.push(`- **Root cause:** ${v.rootCause}`);
        md.push(`- **Action:** ${v.recommendedAction}`);
        if (v.suggestedTags.length) md.push(`- **Suggested tags:** ${v.suggestedTags.join(' ')}`);
        if (v.evidence.length) md.push(`- **Evidence:**`, ...v.evidence.map((e) => `  - ${e}`));
      }
      md.push(`- **Failed step:** ${a.failedStep?.text ?? a.status}${a.failedStep?.stepDefinition ? ` (\`${a.failedStep.stepDefinition}\`)` : ''}`);
      md.push(`- **Reruns:** ${f.rerun.attempts.join(', ') || 'not rerun'}${f.history ? `  ·  **History:** ${f.history.recent}` : ''}`);
      if (a.tracePaths.length) md.push(`- **Trace:** \`npx playwright show-trace ${a.tracePaths[0]}\``);
      if (a.screenshotPaths.length) md.push(`- **Screenshot:** ${a.screenshotPaths.join(', ')}`);
      md.push('', '<details><summary>Error and signals</summary>', '', '```', (a.errorMessage ?? '').slice(0, 2000), '```', '', ...f.signals.map((s) => `- ${s}`), '', '</details>', '');
      if (v?.suggestedPatch) md.push('<details><summary>Suggested patch</summary>', '', '```diff', v.suggestedPatch, '```', '', '</details>', '');
    }
  }

  if (r.retriedThenPassed.length) {
    md.push(`## 🎲 Failed first, passed on Cucumber retry`, '');
    for (const a of r.retriedThenPassed) md.push(`- ${a.name} (\`${a.uri}:${a.line}\`) - first error: ${(a.errorMessage ?? '').split('\n')[0].slice(0, 200)}`);
    md.push('');
  }

  const markdown = path.join(r.outDir, 'triage-report.md');
  const json = path.join(r.outDir, 'triage-report.json');
  fs.writeFileSync(markdown, md.join('\n'));
  fs.writeFileSync(json, JSON.stringify({
    startedAt: r.startedAt, args: r.args, totalCostUsd: r.totalCostUsd,
    totals: { scenarios: r.scenarios.length, passed, failed: r.failures.length, retriedThenPassed: r.retriedThenPassed.length },
    failures: r.failures.map((f) => ({ ...f, attempt: { ...f.attempt } })),
    retriedThenPassed: r.retriedThenPassed,
  }, null, 2));
  return { markdown, json };
}

export function printSummary(failures: FailureCase[]): void {
  if (!failures.length) { console.log('\n✅ No failures to triage.'); return; }
  console.log('\n================ TRIAGE ================');
  for (const f of failures) {
    const label = LABEL[f.verdict?.category ?? 'unclassified'];
    console.log(`${label.padEnd(32)} ${f.attempt.name}  (${f.attempt.uri}:${f.attempt.line})`);
    if (f.verdict) console.log(`${''.padEnd(32)} ↳ ${f.verdict.summary}`);
  }
  console.log('========================================');
}
