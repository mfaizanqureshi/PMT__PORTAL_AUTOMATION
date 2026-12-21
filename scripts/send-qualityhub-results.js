/**
 * Sends the Cucumber report to QualityHub, where it becomes an automated test run.
 *
 * Needs (Bitbucket → Repository settings → Repository variables):
 *   QUALITYHUB_URL       QualityHub address, e.g. https://qualityhub.example.com
 *   QUALITYHUB_API_KEY   project API key (QualityHub → project page → Test automation), marked Secured
 * Optional:
 *   QUALITYHUB_SUITE_ID       suite for test cases created from scenarios QualityHub does not know yet
 *   QUALITYHUB_CREATE_MISSING "true" to create those test cases (needs QUALITYHUB_SUITE_ID)
 *   QUALITYHUB_MARK_AUTOMATED "true" to flag matched test cases as automated
 *   QUALITYHUB_RUN_NAME       run name (set by QualityHub's "Run automation")
 *   QUALITYHUB_REPORT         report path (default report/cucumber/cucumber-results.json)
 *
 * Without QUALITYHUB_URL / QUALITYHUB_API_KEY (e.g. local runs) it does nothing. It never fails the pipeline.
 */
const fs = require('fs');
const path = require('path');

async function main() {
  const base = (process.env.QUALITYHUB_URL || '').replace(/\/+$/, '');
  const key = process.env.QUALITYHUB_API_KEY;
  if (!base || !key) {
    console.log('QualityHub: QUALITYHUB_URL / QUALITYHUB_API_KEY not set - results not sent.');
    return;
  }
  const file = process.env.QUALITYHUB_REPORT || path.join('report', 'cucumber', 'cucumber-results.json');
  if (!fs.existsSync(file)) {
    console.log(`QualityHub: ${file} not found - nothing to send.`);
    return;
  }

  // Keep the upload small: screenshots only on failed steps (the last one of each), none on passed steps.
  const report = JSON.parse(fs.readFileSync(file, 'utf8'));
  for (const feature of report) {
    for (const element of feature.elements || []) {
      for (const list of ['before', 'steps', 'after']) {
        for (const step of element[list] || []) {
          const failed = step.result && ['failed', 'ambiguous'].includes(step.result.status);
          if (!failed) delete step.embeddings;
          else if (step.embeddings) step.embeddings = step.embeddings.filter((e) => /^image\//.test(e.mime_type || e.media_type || '')).slice(-1);
        }
      }
    }
  }

  const repo = process.env.BITBUCKET_REPO_FULL_NAME;
  const build = process.env.BITBUCKET_BUILD_NUMBER;
  const fields = {
    environment: process.env.TEST_ENV,
    build,
    url: repo && build ? `https://bitbucket.org/${repo}/pipelines/results/${build}` : undefined,
    name: process.env.QUALITYHUB_RUN_NAME,
    suiteId: process.env.QUALITYHUB_SUITE_ID,
    createMissing: process.env.QUALITYHUB_CREATE_MISSING,
  };
  const form = new FormData();
  form.append('file', new Blob([JSON.stringify(report)], { type: 'application/json' }), 'cucumber-results.json');
  for (const [name, value] of Object.entries(fields)) if (value) form.append(name, String(value));

  const response = await fetch(`${base}/api/automation/results`, { method: 'POST', headers: { 'X-QualityHub-Key': key }, body: form });
  const text = await response.text();
  if (!response.ok) {
    console.error(`QualityHub: upload failed (${response.status}): ${text.slice(0, 500)}`);
    return;
  }
  const r = JSON.parse(text);
  console.log(`QualityHub: ${r.duplicate ? 'already imported' : 'imported'} "${r.runName}" - ${r.passed} passed, ${r.failed} failed, `
    + `${r.blocked} blocked, ${r.skipped} skipped (${r.matched} of ${r.tests} tests matched a test case).`);
  if (r.createdTestCases) console.log(`QualityHub: created ${r.createdTestCases} new test case(s).`);
  if (r.unmatched && r.unmatched.length) {
    console.log(`QualityHub: ${r.unmatched.length} test(s) matched no test case (tag them with the test case key, e.g. @TC-101):`);
    for (const name of r.unmatched.slice(0, 20)) console.log(`  - ${name}`);
  }
  for (const warning of r.warnings || []) console.log(`QualityHub: ${warning}`);
  console.log(`QualityHub: ${base}${r.runUrl}`);
}

main().catch((e) => console.error(`QualityHub: results not sent - ${e.message}`));
