console.error([
  'This repository executes Cucumber feature files with cucumber-js, not Playwright Test.',
  'Run `npm run test:ui` to create report/cucumber/cucumber.html.',
  'Run `npm run trace:latest` after a failed UI scenario to open its Playwright trace.'
].join('\n'));

process.exit(1);
