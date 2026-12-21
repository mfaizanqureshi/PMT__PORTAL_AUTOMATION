// Record & replay of a processor's decline response, for codes the processor's
// sandbox has no trigger for (e.g. Paysafe 3012 / 3049).
//  1. A real decline row (e.g. Paysafe 3009) records the browser response that
//     carried its code into src/fixtures/recorded/<processor>DeclineResponse.json.
//  2. A mocked row replays that recording with only the code and message swapped,
//     so the request never reaches the processor and the app renders it as real.
import { When, Then } from '@cucumber/cucumber';
import { Response, Route } from '@playwright/test';
import fs from 'fs';
import path from 'path';
import { CustomWorld } from '../../support/world';

interface RecordedResponse {
  url: string;
  method: string;
  status: number;
  contentType: string;
  body: string;
  code: string;
  message: string;
}

const recordedDir = path.join(__dirname, '../../../src/fixtures/recorded');
const recordingPath = (processor: string) => path.join(recordedDir, `${processor}DeclineResponse.json`);

interface CapturedResponse {
  response: Response;
  body: Promise<string>;
}

// Collected by the record step, read by the save step in the same scenario. Collecting
// in the background (not waitForResponse) so a row whose response can't be matched
// never blocks - it only skips the recording.
let captured: CapturedResponse[] = [];
let stopCapturing: (() => void) | undefined;

const standaloneCode = (code: string) =>
  new RegExp(`(?<![\\w.])${code.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}(?![\\w.])`);

When('I record the {string} payment response for code {string}', async function (this: CustomWorld, processor: string, code: string) {
  const page = this.simulatorPage!;
  stopCapturing?.();
  captured = [];
  // Only the payment submit - GETs (e.g. the account-details reload after the redirect)
  // carry unrelated numbers that can look like a short code such as Elavon's "13".
  const onResponse = (response: Response) => {
    const contentType = response.headers()['content-type'] ?? '';
    if (response.request().method() !== 'GET' && contentType.includes('json')) {
      captured.push({ response, body: response.text().catch(() => '') });
    }
  };
  page.on('response', onResponse);
  stopCapturing = () => page.off('response', onResponse);
});

Then('I save the {string} payment response for code {string} with message {string}', async function (this: CustomWorld, processor: string, code: string, message: string) {
  stopCapturing?.();
  stopCapturing = undefined;

  const candidates = await Promise.all(captured.map(async c => ({ response: c.response, body: await c.body })));
  captured = [];
  const match = candidates.find(c => c.body.includes(message))
    ?? candidates.find(c => standaloneCode(code).test(c.body));
  if (!match) {
    // Recording is a side job of a real row - never fail or block the row over it
    console.log(`⚠️ No ${processor} payment response with code ${code} found - recording skipped. Non-GET JSON calls seen: ${candidates.map(c => `${c.response.request().method()} ${c.response.url()}`).join(', ') || 'none'}`);
    return;
  }

  const { response, body } = match;
  if (!body.includes(message)) {
    // The code alone is enough to swap, but warn so a wrong message swap is visible
    console.log(`⚠️ Recorded ${processor} response has code ${code} but not the message "${message}" - only the code will be swapped on replay.`);
  }
  const recording: RecordedResponse = {
    url: response.url(),
    method: response.request().method(),
    status: response.status(),
    contentType: response.headers()['content-type'] ?? 'application/json',
    body,
    code,
    message,
  };
  fs.mkdirSync(recordedDir, { recursive: true });
  fs.writeFileSync(recordingPath(processor), JSON.stringify(recording, null, 2));
  console.log(`📼 Recorded ${processor} decline response: ${recording.method} ${recording.url}`);
});

When('the {string} payment response is mocked as code {string} with message {string}', async function (this: CustomWorld, processor: string, code: string, message: string) {
  const file = recordingPath(processor);
  if (!fs.existsSync(file)) {
    throw new Error(`No recorded ${processor} response at ${file} - run the real ${processor} decline row first.`);
  }
  const recording: RecordedResponse = JSON.parse(fs.readFileSync(file, 'utf8'));
  // Swap the code only where it stands alone - short codes like Elavon's "51" also
  // appear inside amounts ("1.51") and ids, which must stay untouched.
  const escapedCode = recording.code.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  const body = recording.body
    .replace(new RegExp(`(?<![\\w.])${escapedCode}(?![\\w.])`, 'g'), code)
    .split(recording.message).join(message);

  // Each payment gets its own transaction id in the path (/api/transaction/<guid>/transactionV4)
  // and query - match on origin + path with any GUID segment treated as a wildcard.
  // The Student Emulator tab is shared across rows, so the mock removes itself after
  // its one reply rather than leaking into the next scenario.
  const page = this.simulatorPage!;
  const guid = /[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/gi;
  const recorded = new URL(recording.url);
  const recordedPath = recorded.pathname.replace(guid, '*').toLowerCase();
  const matches = (url: URL) => url.origin === recorded.origin && url.pathname.replace(guid, '*').toLowerCase() === recordedPath;

  const handler = async (route: Route) => {
    const request = route.request();
    // The CORS preflight (OPTIONS) and anything else go to the real server
    if (request.method() !== recording.method) {
      return route.fallback();
    }
    await page.unroute(matches, handler);
    // The API is on another origin than the portal - without CORS headers the browser
    // rejects a fulfilled response and the app never sees the mocked decline.
    const pageOrigin = request.headers()['origin'] ?? new URL(page.url()).origin;
    await route.fulfill({
      status: recording.status,
      contentType: recording.contentType,
      headers: {
        'access-control-allow-origin': pageOrigin,
        'access-control-allow-credentials': 'true',
      },
      body,
    });
    console.log(`🎭 Mocked ${processor} response for code ${code}: ${request.method()} ${request.url()}`);
  };
  await page.route(matches, handler);
});
