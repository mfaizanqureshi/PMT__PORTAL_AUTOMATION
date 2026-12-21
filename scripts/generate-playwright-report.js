const fs = require('fs');
const path = require('path');

const rootDir = process.cwd();
const cucumberJsonPath = path.join(rootDir, 'report', 'cucumber', 'cucumber-results.json');
const outputDir = path.join(rootDir, 'report', 'playwright-report');
const outputHtmlPath = path.join(outputDir, 'index.html');
const outputJsonPath = path.join(rootDir, 'report', 'results.json');

function ensureDir(dirPath) {
  fs.mkdirSync(dirPath, { recursive: true });
}

function readCucumberResults(filePath) {
  if (!fs.existsSync(filePath)) {
    return [];
  }

  try {
    const raw = fs.readFileSync(filePath, 'utf8');
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed) ? parsed : [];
  } catch (error) {
    console.warn(`⚠️ Could not read Cucumber results: ${error.message}`);
    return [];
  }
}

function getScenarioStatus(scenario) {
  const stepResults = (scenario.steps || []).map((step) => step.result && step.result.status);

  if (stepResults.includes('failed')) return 'failed';
  if (stepResults.includes('skipped')) return 'skipped';
  if (stepResults.length > 0 && stepResults.every((status) => status === 'passed')) return 'passed';
  return 'unknown';
}

function summarizeResults(features) {
  const summary = {
    total: 0,
    passed: 0,
    failed: 0,
    skipped: 0,
    scenarios: []
  };

  for (const feature of features) {
    const scenarios = feature.elements || [];

    for (const scenario of scenarios) {
      if (!scenario.keyword || !scenario.name) continue;
      const status = getScenarioStatus(scenario);
      summary.total += 1;

      if (status === 'passed') summary.passed += 1;
      if (status === 'failed') summary.failed += 1;
      if (status === 'skipped') summary.skipped += 1;

      summary.scenarios.push({
        feature: feature.name,
        name: scenario.name,
        status,
        tags: scenario.tags || []
      });
    }
  }

  return summary;
}

function getTraceFiles() {
  const tracesDir = path.join(rootDir, 'report', 'traces');
  if (!fs.existsSync(tracesDir)) return [];

  return fs.readdirSync(tracesDir)
    .filter((file) => file.endsWith('.zip'))
    .map((file) => ({
      name: file,
      modifiedAt: fs.statSync(path.join(tracesDir, file)).mtime,
    }))
    .sort((left, right) => right.modifiedAt - left.modifiedAt);
}

function escapeHtml(value) {
  return String(value)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#039;');
}

function renderHtml(summary, traces) {
  const rows = summary.scenarios.length
    ? summary.scenarios.map((scenario) => `
        <tr>
          <td>${escapeHtml(scenario.feature)}</td>
          <td>${escapeHtml(scenario.name)}</td>
          <td><span class="badge ${scenario.status}">${scenario.status}</span></td>
        </tr>
      `).join('')
    : '<tr><td colspan="3">No scenarios found</td></tr>';

  return `<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Cucumber + Playwright Execution Report</title>
    <style>
      body { font-family: Arial, sans-serif; background: #0b1020; color: #e5e7eb; margin: 0; padding: 32px; }
      .container { max-width: 1100px; margin: 0 auto; }
      .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px; }
      .stats { display: flex; gap: 16px; margin: 20px 0; flex-wrap: wrap; }
      .card { background: #111827; border: 1px solid #2d3748; border-radius: 10px; padding: 16px 20px; min-width: 100px; }
      .card strong { display: block; font-size: 28px; }
      table { width: 100%; border-collapse: collapse; background: #111827; border-radius: 8px; overflow: hidden; }
      th, td { border-bottom: 1px solid #2d3748; padding: 12px 16px; text-align: left; }
      th { background: #1f2937; }
      .badge { display: inline-block; padding: 4px 10px; border-radius: 999px; text-transform: uppercase; font-size: 11px; font-weight: 700; }
      .badge.passed { background: rgba(34,197,94,0.2); color: #86efac; }
      .badge.failed { background: rgba(239,68,68,0.2); color: #fca5a5; }
      .badge.skipped { background: rgba(250,204,21,0.2); color: #fcd34d; }
      .badge.unknown { background: rgba(148,163,184,0.2); color: #cbd5e1; }
      .trace-list { margin-top: 28px; background: #111827; border: 1px solid #2d3748; border-radius: 8px; padding: 16px; }
      .trace-list ul { margin-bottom: 0; }
      a { color: #93c5fd; }
    </style>
  </head>
  <body>
    <div class="container">
      <div class="header">
        <h1>Cucumber + Playwright Execution Report</h1>
        <div>Generated from Cucumber results</div>
      </div>

      <div class="stats">
        <div class="card"><span>Total</span><strong>${summary.total}</strong></div>
        <div class="card"><span>Passed</span><strong>${summary.passed}</strong></div>
        <div class="card"><span>Failed</span><strong>${summary.failed}</strong></div>
        <div class="card"><span>Skipped</span><strong>${summary.skipped}</strong></div>
      </div>

      <table>
        <thead>
          <tr>
            <th>Feature</th>
            <th>Scenario</th>
            <th>Status</th>
          </tr>
        </thead>
        <tbody>
          ${rows}
        </tbody>
      </table>

      <section class="trace-list">
        <h2>Playwright traces</h2>
        <p>Traces are saved for failed scenarios. Download a ZIP and open it with <code>npm run trace:latest</code> or <code>npx playwright show-trace &lt;trace-file&gt;</code>.</p>
        ${traces.length
          ? `<ul>${traces.map((trace) => `<li><a href="../traces/${encodeURIComponent(trace.name)}">${escapeHtml(trace.name)}</a> — ${escapeHtml(trace.modifiedAt.toLocaleString())}</li>`).join('')}</ul>`
          : '<p>No trace ZIPs were generated for this run.</p>'}
      </section>
    </div>
  </body>
</html>`;
}

function main() {
  const featureResults = readCucumberResults(cucumberJsonPath);
  const summary = summarizeResults(featureResults);
  const traces = getTraceFiles();

  ensureDir(outputDir);
  fs.writeFileSync(outputHtmlPath, renderHtml(summary, traces), 'utf8');
  fs.writeFileSync(outputJsonPath, JSON.stringify(summary, null, 2), 'utf8');

  console.log(`📊 Playwright summary report generated: ${outputHtmlPath}`);
  console.log(`📄 JSON summary generated: ${outputJsonPath}`);
}

main();
