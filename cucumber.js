module.exports = {
  default: {
    timeout: 60000,
    require: [
      'tests/steps/**/*.ts',
      'tests/hooks/**/*.ts',
      'tests/support/**/*.ts'
    ],
    requireModule: ['ts-node/register'],
    format: [
      'html:report/cucumber/cucumber.html',
      'json:report/cucumber/cucumber-results.json',
      'progress-bar'
    ]
  }
};
