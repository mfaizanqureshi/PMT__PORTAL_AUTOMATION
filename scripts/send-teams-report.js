const fs = require('fs');
const path = require('path');

function readSummary() {
  const summaryPath = path.join(process.cwd(), 'report', 'results.json');

  if (!fs.existsSync(summaryPath)) {
    return { total: 0, passed: 0, failed: 0, skipped: 0 };
  }

  try {
    return JSON.parse(fs.readFileSync(summaryPath, 'utf8'));
  } catch {
    return { total: 0, passed: 0, failed: 0, skipped: 0 };
  }
}

async function main() {
  const webhookUrl = process.env.TEAMS_WEBHOOK_URL;

  if (!webhookUrl) {
    console.log('TEAMS_WEBHOOK_URL is not configured; skipping Teams notification.');
    return;
  }

  const summary = readSummary();
  const exitCode = Number(process.env.BITBUCKET_EXIT_CODE ?? 1);
  const status = exitCode === 0 ? 'PASSED' : 'FAILED';
  const buildUrl = `https://bitbucket.org/${process.env.BITBUCKET_REPO_FULL_NAME}/pipelines/results/${process.env.BITBUCKET_BUILD_NUMBER}`;
  const message = [
    `QA automation ${status}`,
    `Environment: ${process.env.TEST_ENV || 'qa'}`,
    `Passed: ${summary.passed} | Failed: ${summary.failed} | Skipped: ${summary.skipped} | Total: ${summary.total}`,
    `Build: ${buildUrl}`,
  ].join('\n');

  const response = await fetch(webhookUrl, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ text: message }),
  });

  if (!response.ok) {
    throw new Error(`Teams webhook returned HTTP ${response.status}`);
  }

  console.log('Teams notification sent.');
}

main().catch((error) => {
  console.error(`Teams notification failed: ${error.message}`);
});