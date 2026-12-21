const path = require('path');
const { spawnSync } = require('child_process');

const cucumberBin = path.join(
  process.cwd(),
  'node_modules',
  '@cucumber',
  'cucumber',
  'bin',
  'cucumber.js'
);

const cucumber = spawnSync(process.execPath, [cucumberBin, '--config', 'cucumber.js', ...process.argv.slice(2)], {
  stdio: 'inherit',
});

const report = spawnSync(process.execPath, [path.join('scripts', 'generate-playwright-report.js')], {
  stdio: 'inherit',
});

if (report.status !== 0) process.exit(report.status ?? 1);
process.exit(cucumber.status ?? 1);
