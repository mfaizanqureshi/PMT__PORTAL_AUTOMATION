const fs = require('fs');
const path = require('path');

const reportDirectories = [
  path.join(process.cwd(), 'report', 'cucumber'),
  path.join(process.cwd(), 'report', 'playwright-report'),
  path.join(process.cwd(), 'report', 'screenshots'),
  path.join(process.cwd(), 'report', 'traces'),
  path.join(process.cwd(), 'report', 'videos'),
];

for (const directory of reportDirectories) {
  fs.mkdirSync(directory, { recursive: true });
}
