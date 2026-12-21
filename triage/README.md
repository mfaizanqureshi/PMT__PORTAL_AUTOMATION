# Test triage agent

Runs the Cucumber suite and sorts every failure into **who has to act**:

| Category | Meaning | Owner |
|---|---|---|
| `product_bug` | App is wrong (5xx, wrong value, broken flow); the test is still right | Dev |
| `outdated_test` | App changed on purpose (locator, label, flow); test not updated | QA |
| `flaky_test` | Passes and fails on the same code (timing, waits, shared state) | QA |
| `test_code_bug` | Bug in steps, page objects, fixtures or hooks | QA |
| `environment` | QA env, data, network or a third-party service was down or slow | DevOps |

## How it decides

1. **Runs** Cucumber with your normal config plus a message stream (`report/triage/run.ndjson`).
2. **Reruns every failure alone** (`--reruns`, default 2). If it passes alone, it's flaky or order-dependent, not a product bug.
3. **Collects evidence**: the error type (locator timeout, strict mode, assertion, network), the Playwright trace (failed action, HTTP 4xx/5xx, console errors), the screenshot, and pass/fail history across runs (`.triage/history.json`).
4. **Asks Claude** (Claude Agent SDK, read-only: Read/Grep/Glob plus `git log/diff/blame/show`) to read the feature, step definition and page object and return a structured verdict with evidence and, for test problems, a suggested patch. Identical failures share one call.
5. **Writes** `report/triage/triage-report.md` and `.json`.

## Use

```bash
npm run triage -- tests/features/ui --tags @smoke     # any cucumber args
npm run triage:nightly
npm run triage -- --from report/triage/run.ndjson     # re-analyse a run without executing it
npm run triage -- tests/features/api --no-agent       # signals only, no Claude calls
```

| Flag / env var | Default | |
|---|---|---|
| `--reruns N` / `TRIAGE_RERUNS` | 2 | isolated reruns per failure |
| `--max-failures N` / `TRIAGE_MAX_FAILURES` | 25 | cap on reruns and agent calls |
| `--budget USD` / `TRIAGE_BUDGET_USD_PER_FAILURE` | 1 | hard spend cap per agent call |
| `TRIAGE_MODEL` | `claude-opus-5-5` | |
| `TRIAGE_EFFORT` | `high` | `low` … `max` |
| `TRIAGE_SKIP_RERUN_TAGS` | (none) | e.g. `@destructive` to never rerun those |

Auth: set `ANTHROPIC_API_KEY` (in `.env` locally, as a secured repository variable in Bitbucket).
The exit code is 1 whenever any scenario failed, so the agent never turns a red build green.

The `After` hook in `tests/hooks/index.ts` attaches each trace/screenshot **path** to its scenario
(media type `application/vnd.triage.artifacts+json`) so the agent can find the right artifacts.
