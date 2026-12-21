const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

const traceDirectory = path.join(process.cwd(), 'report', 'traces');

if (!fs.existsSync(traceDirectory)) {
  console.error('No trace directory found. Run a failing UI scenario first.');
  process.exit(1);
}

const latestTrace = fs.readdirSync(traceDirectory)
  .filter((file) => file.endsWith('.zip'))
  .map((file) => ({
    file,
    modifiedAt: fs.statSync(path.join(traceDirectory, file)).mtimeMs,
  }))
  .sort((left, right) => right.modifiedAt - left.modifiedAt)[0];

if (!latestTrace) {
  console.error('No trace ZIP found. Traces are saved for failed scenarios only.');
  process.exit(1);
}

const tracePath = path.join(traceDirectory, latestTrace.file);
console.log(`Opening trace: ${tracePath}`);

const npxCommand = process.platform === 'win32' ? 'npx.cmd' : 'npx';
const result = spawnSync(npxCommand, ['playwright', 'show-trace', tracePath], {
  stdio: 'inherit',
});

process.exit(result.status ?? 1);
