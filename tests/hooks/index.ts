import { Before, After, BeforeAll, AfterAll, setDefaultTimeout } from '@cucumber/cucumber';
import { CustomWorld } from '../support/world';
import { envManager } from '../../src/utils/envManager';
import { createBrowserContext, closeBrowserContext, getSharedSessionContext, closeSharedSessionContext } from '../support/browserFactory';
import { ensureArtifactDirectories, createTracePath, createScreenshotPath } from '../support/artifacts';
import { executionConfig } from '../../src/config/executionConfig';
import { deletePaymentPlan } from '../../src/api/paymentPlanApi';
import { closePool } from '../../src/db/dbClient';
import fs from 'fs';
import { recordPayment } from '../../src/utils/paymentRecorder';

// Records where a scenario's trace/screenshot was saved, so the triage agent (npm run triage)
// can link artifacts to the right scenario. Only the path is attached, not the file, so the
// HTML report stays small.
async function attachArtifactPath(world: CustomWorld, artifact: { trace?: string; screenshot?: string }) {
  await world.attach(JSON.stringify(artifact), 'application/vnd.triage.artifacts+json');
}

// ✅ Runs once before all tests
BeforeAll(async function() {
  ensureArtifactDirectories();

  const env = envManager.getCurrentEnv();
  const uiUrl = envManager.getUiBaseUrl();

  console.log('========================================');
  console.log(`🚀 Running tests in: ${env.toUpperCase()} environment`);
  console.log(`🌐 UI Base URL: ${uiUrl}`);
  console.log('========================================');
});

// ✅ Runs before EACH scenario
Before({ timeout: 60000 }, async function(this: CustomWorld, scenario) {
  this.reset();

  const isSharedSession = scenario.pickle.tags?.some((tag: any) => tag.name === '@sharedSession');
  // Pure API scenarios talk HTTP only, so don't pay for a browser launch.
  const isApiOnly = scenario.pickle.tags?.some((tag: any) => tag.name === '@api');

  if (!isApiOnly) {
    const { context, page } = isSharedSession
      ? await getSharedSessionContext()
      : await createBrowserContext();

    this.context = context;
    this.page = page;
  }
  this.isSharedSession = isSharedSession;

  // pickle.tags includes Feature-level tags (e.g. @ui @smoke @paymentplan) merged in
  // alongside the Scenario's own — exclude those so only tags declared directly on the
  // Scenario line itself (e.g. @standardpaymentplan @customeCollague) are kept.
  const featureTagNames = new Set(
    ((scenario.gherkinDocument?.feature as any)?.tags ?? []).map((tag: any) => tag.name)
  );
  this.scenarioTags = (scenario.pickle.tags ?? [])
    .filter((tag: any) => !featureTagNames.has(tag.name) && tag.name !== '@customeCollague')
    .map((tag: any) => tag.name)
    .join(' ');

  console.log(`📍 Environment: ${envManager.getCurrentEnv()}`);
});

// ✅ Runs after EACH scenario
After(async function(this: CustomWorld, scenario) {
  ensureArtifactDirectories();

  const isFailed = scenario.result?.status === 'FAILED';

  // Student term payments: one line per student in test-data/studentPaymentRecords.csv
  if (this.studentPayment) {
    recordPayment({ ...this.studentPayment, result: isFailed ? 'failed' : 'passed' });
  }
  const video = this.page?.video();

  if (!this.isSharedSession && this.context && executionConfig.traceMode !== 'off') {
    if (isFailed || executionConfig.traceMode === 'on') {
      const tracePath = createTracePath('trace');
      await this.context.tracing.stop({ path: tracePath });
      console.log(`📊 Trace saved: ${tracePath}`);
      await attachArtifactPath(this, { trace: tracePath });
    } else {
      await this.context.tracing.stop();
    }
  }

  // ✅ Screenshot on failure
  if (isFailed && this.page) {
    const screenshotPath = createScreenshotPath('failure');
    await this.page.screenshot({
      path: screenshotPath,
      fullPage: true,
    });
    console.log(`📸 Screenshot saved: ${screenshotPath}`);
    await attachArtifactPath(this, { screenshot: screenshotPath });
  }

  // A failure inside a popup/new-tab flow (e.g. studentportal.feature's simulator tab)
  // happens on a different Page than `this.page` - without this, the failure
  // screenshot above only ever shows the original tab, never the tab the failing
  // step actually acted on.
  if (isFailed && this.simulatorPage && !this.simulatorPage.isClosed()) {
    const simulatorScreenshotPath = createScreenshotPath('failure-simulator');
    await this.simulatorPage.screenshot({
      path: simulatorScreenshotPath,
      fullPage: true,
    });
    console.log(`📸 Simulator tab screenshot saved: ${simulatorScreenshotPath}`);
    await attachArtifactPath(this, { screenshot: simulatorScreenshotPath });
  }

  // ✅ Close context (and its dedicated browser profile) only if NOT sharedSession
  if (!this.isSharedSession && this.context) {
    await closeBrowserContext(this.context);
  }

  if (!isFailed && executionConfig.videoMode === 'retain-on-failure' && video) {
    const videoPath = await video.path();
    await fs.promises.unlink(videoPath).catch(() => undefined);
  }
  // Safety net: delete API-created test plans the scenario didn't remove itself (e.g. it failed midway).
  for (const id of this.createdPaymentPlanIds) {
    await deletePaymentPlan(this.api, id).catch(() => undefined);
  }
  await this.api.dispose();
  this.clearConsoleResults();
});

// ✅ Runs once after ALL tests
AfterAll(async function() {
  // Only place a shared session's trace can be saved - without a path here it was
  // silently discarded when the context closed.
  if (executionConfig.traceMode !== 'off') {
    const tracePath = createTracePath('trace-shared-session');
    await closeSharedSessionContext(tracePath);
    console.log(`📊 Shared session trace saved: ${tracePath}`);
  } else {
    await closeSharedSessionContext();
  }
  await closePool();
  console.log('========================================');
  console.log('✅ All tests completed!');
  console.log(`📊 Environment: ${envManager.getCurrentEnv()}`);
  console.log('========================================');
});

// ✅ Global step timeout (STEP_TIMEOUT in .env)
setDefaultTimeout(executionConfig.stepTimeout);
