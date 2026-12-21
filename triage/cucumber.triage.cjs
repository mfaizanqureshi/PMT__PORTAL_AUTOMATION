// Cucumber config used by the triage agent. It reuses the project's cucumber.js and only
// changes the output formats, so the agent's isolated reruns never overwrite
// report/cucumber/cucumber-results.json from the main run.
const base = require('../cucumber.js').default;

module.exports = {
  // Main run: keep the project's own reports (html/json/progress) exactly as they are.
  default: { ...base },
  // Reruns: no html/json, the agent reads the message stream passed on the command line.
  rerun: { ...base, format: [] },
};
