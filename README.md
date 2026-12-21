# Playwright + TypeScript + Cucumber E2E Test Framework

This project is a scalable UI test automation setup using Playwright and Cucumber with TypeScript.
It keeps BDD-style feature files, step definitions, browser lifecycle, and artifact management in a structured way so the suite is easier to maintain as it grows.

## Overview

- Playwright is used as the browser engine
- Cucumber is used for BDD feature execution
- TypeScript keeps the framework strongly typed and maintainable
- Reports and artifacts are separated by purpose
- Browser and artifact setup is centralized for future scalability

## Tech stack

- TypeScript
- Node.js
- Playwright
- Cucumber
- dotenv

## Project structure

```text
playwright-cucumber-ts/
├── src/
│   ├── config/
│   │   ├── browserConfig.ts
│   │   ├── projectPaths.ts
│   │   └── ...
│   ├── ui/
│   │   └── pages/
│   │       ├── BasePage.ts
│   │       ├── LoginPage.ts
│   │       └── PaymentPlanPage.ts
│   ├── utils/
│   │   ├── envManager.ts
│   │   └── ...
│   └── ...
├── tests/
│   ├── features/
│   ├── hooks/
│   │   └── index.ts
│   ├── steps/
│   ├── support/
│   │   ├── artifacts.ts
│   │   ├── browserFactory.ts
│   │   └── world.ts
│   └── ...
├── report/
│   ├── cucumber/
│   ├── playwright/
│   ├── screenshots/
│   ├── traces/
│   └── videos/
├── .env
├── .gitignore
├── cucumber.js
├── package.json
├── playwright.config.ts
├── tsconfig.json
├── README.md
└── ...
```

## Setup

1. Install dependencies

```bash
npm install
```

2. Install Playwright browsers

```bash
npx playwright install
```

3. Create a local environment file if needed

```bash
cp .env.example .env
```

4. Set your environment

```bash
TEST_ENV=local
```

## Run tests

### Cucumber commands

```bash
npx cucumber-js --config cucumber.js
```

Run a specific tag:

```bash
npx cucumber-js --config cucumber.js --tags "@ui"
```

Run one scenario tag:

```bash
npx cucumber-js --config cucumber.js --tags "@paymentplan"
```

### Project scripts

```bash
npm run test:ui
npm run test:api
npm run test:all
npm run test:smoke
```

Run only the authentication feature:

```bash
npm run test:auth
```

## Execution mode

All browser execution settings are controlled from one local `.env` file. Copy `.env.example` to `.env`, then adjust these values when needed:

```env
HEADLESS=true
SLOW_MO=0
TRACE_MODE=retain-on-failure
VIDEO_MODE=off
```

- Set `HEADLESS=false` to watch the browser.
- Set `SLOW_MO=2000` when debugging a test step by step.
- Use `off`, `retain-on-failure`, or `on` for `TRACE_MODE` and `VIDEO_MODE`.

The default settings are optimized for a fast run while keeping traces and videos for failed scenarios.

## Artifact structure

Generated test artifacts live under the `report` directory:

- `report/cucumber/` — Cucumber HTML and JSON outputs
- `report/playwright/` — Playwright HTML and JSON outputs
- `report/screenshots/` — screenshots captured on failure
- `report/traces/` — Playwright trace ZIP files
- `report/videos/` — failed scenario videos

This separation keeps reports and runtime artifacts readable and avoids confusion between Cucumber and Playwright outputs.

## Viewing reports and traces

This is a Cucumber suite that uses Playwright as its browser automation library. Cucumber generates the execution report:

```bash
npm run test:ui
```

Open `report/cucumber/cucumber.html` after the run. Failed UI scenarios also save a Playwright trace ZIP in `report/traces/`. Open the newest trace with:

```bash
npm run trace:latest
```

The `playwright:*` scripts intentionally stop with guidance because Playwright Test does not execute Cucumber `.feature` files; using it would create an unrelated empty Playwright Test report.

## Environment configuration

The project uses `envManager` to resolve the active environment and base URLs.
Supported values:

- local
- dev
- qa
- staging
- prod

Example:

```bash
TEST_ENV=qa npx cucumber-js --config cucumber.js
```

## Bitbucket Pipelines

The project includes `bitbucket-pipelines.yml` for pull requests, branch pushes, and manual QA runs. The pipeline installs dependencies, runs `npm run test:ci`, stores the complete `report/` directory as a Bitbucket artifact, and sends a Teams notification when `TEAMS_WEBHOOK_URL` is configured.

Configure these repository variables in Bitbucket:

```text
TEST_ENV=qa
HEADLESS=true
SLOW_MO=0
TRACE_MODE=retain-on-failure
VIDEO_MODE=off
```

Configure these as secured variables:

```text
TEST_USERNAME
TEST_PASSWORD
TEAMS_WEBHOOK_URL
```

Do not commit `.env` or real credentials. Bitbucket build artifacts are available to users who have access to the repository. The Teams webhook should use a Teams Workflow that accepts a JSON request and posts its `text` value to the target channel.

## Running tests in headed vs headless mode

Browser execution is controlled by `HEADLESS` in `.env` or the Bitbucket repository variable. Set `HEADLESS=true` for headless mode or `HEADLESS=false` for headed mode. The value is consumed by `src/config/executionConfig.ts`, `src/config/browserConfig.ts`, and `tests/support/browserFactory.ts`.

## Best practices used in this project

- Keep browser lifecycle in one place: `tests/support/browserFactory.ts`
- Keep artifact creation in one place: `tests/support/artifacts.ts`
- Keep config values centralized: `src/config/`
- Use page objects for UI actions: `src/ui/pages/`
- Keep step files focused on scenario logic
- Use failure artifacts for debugging instead of relying on console logs only

## Recommended future improvements

- Add a proper logger abstraction instead of using raw console logs
- Separate environment-specific values from reusable code
- Keep test data in dedicated fixture files as the suite grows
- Add smoke/regression/CI-specific scripts
- Consider moving to a single-runner model if the team prefers Playwright Test over Cucumber

## Notes

This project is intentionally designed so the framework remains easy to expand without creating messy folder layouts or duplicated logic.
The current setup keeps the test flow stable while making troubleshooting easier.

🔧 Configuration Files
cucumber.json
Points to feature files, step definitions, and the CustomWorld.

playwright.config.ts
Defines projects for UI and API testing, base URLs, and browser configurations.

.vscode/settings.json
Configures Cucumber autocomplete for seamless navigation between features and steps.

tsconfig.json
TypeScript configuration with path mappings for clean imports.

📈 Project Roadmap
Phase	Focus	Status
Phase 1	Foundation (Structure, World, Hooks, Configs)	✅ Planned
Phase 2	UI Layer (Page Objects, UI Tests)	🚧 Up Next
Phase 3	API Layer (API Client, API Tests)	🔜 Soon
Phase 4	Integration (Combined Flows)	📅 Later
Phase 5	Repository & CI/CD	📅 Future

❓ Troubleshooting
Issue	Solution
Cucumber steps not found	Ensure .vscode/settings.json points to tests/steps/**/*.ts
Playwright browser missing	Run npx playwright install
Environment variables not loading	Check .env file exists and is in root
World context undefined	Ensure cucumber.json points to tests/support/world.ts
Tests failing locally	Run with --workers 1 for debugging

🤝 Contributing
1.	Follow the existing folder structure
2.	Tag all features appropriately (@ui, @api, @integration)
3.	Keep step definitions DRY – reuse common steps
4.	Use the CustomWorld for all state sharing
5.	Run npm run test:all locally before pushing
6.	Ensure Prettier formatting is enabled


## QualityHub results

After every pipeline run, `scripts/send-qualityhub-results.js` sends `report/cucumber/cucumber-results.json`
to QualityHub, where it becomes an **automated test run** (manual runs are not affected).

One-time setup:

1. In QualityHub, open the project page → **Test automation** → create an API key and copy it.
2. In Bitbucket → this repository → **Repository settings → Repository variables**, add:
   - `QUALITYHUB_URL` = the QualityHub address (e.g. `https://qualityhub.example.com`)
   - `QUALITYHUB_API_KEY` = the key (tick **Secured**)
   - optional `QUALITYHUB_SUITE_ID` + `QUALITYHUB_CREATE_MISSING=true` to create test cases for scenarios
     QualityHub does not know yet

Scenarios are matched to test cases by a tag with the test case key (e.g. `@TC-101`), or by the exact test case title.
Locally the script does nothing unless both variables are set; run it by hand with `npm run report:qualityhub`.

The custom pipeline `run-qa-tests` also accepts `TAGS` (e.g. `@smoke`), so QualityHub's **Run automation** button can
start just the tests you need.

## QualityHub integration

### Tag conventions

| Tag | Meaning |
| --- | --- |
| `@TC-<number>` | Required on every scenario: the QualityHub test case key (e.g. `@TC-101`). Links the result to the test case. |
| `@regression` | Included in the nightly run. |
| `@smoke` | Quick smoke subset. |
| `@flaky` | Excluded from the nightly run until stabilised. |
| `@automation-candidate` | Generated scenario awaiting human review; not yet trusted. |

The nightly tag expression is `@regression and not @flaky` (plus `not @wip`), see `npm run test:nightly`.
Run `npm run audit:tags` for a read-only list of scenarios missing `@TC-` or `@regression`.

### Nightly regression pipeline

`bitbucket-pipelines.yml` has the custom pipeline `nightly-regression`. It runs `npm run test:nightly` against `qa`,
then (in `after-script`, so it also runs when tests fail) sends the Teams report and uploads the Cucumber JSON to QualityHub
as run `Nightly regression · <UTC date>` with `markAutomated=true` and `createMissing=false`. Failing tests still fail the
pipeline. The upload carries the pipeline URL (built from `BITBUCKET_BUILD_NUMBER`), and QualityHub de-duplicates by URL,
so re-running the same pipeline does not create a second run.

Bitbucket schedules are created in the UI, not in the YAML:

1. Repository settings → Pipelines → Schedules → **New schedule**.
2. Branch: `master`.
3. Pipeline: `custom: nightly-regression`.
4. Schedule: e.g. every day at 02:00 (Bitbucket schedules run in UTC).
5. Save.

Repository variables needed (names only): `QUALITYHUB_URL`, `QUALITYHUB_API_KEY` (secured), `TEST_USERNAME` (secured),
`TEST_PASSWORD` (secured), `TEAMS_WEBHOOK_URL` (secured), and the existing `HEADLESS` / `TRACE_MODE` settings.
The QualityHub project is determined by the API key, so a separate `QUALITYHUB_PROJECT` variable is not read by the scripts.

Note: the QA site (`preprod-v2-portal.paymytuition.com`) may only be reachable from the company network/VPN. Bitbucket's
cloud runners are not on it; if the nightly run cannot reach QA, run the pipeline on a self-hosted runner inside the network
(add `runs-on: [self.hosted, linux]` to the step) or have the QA environment allow the Bitbucket runner IP ranges.
