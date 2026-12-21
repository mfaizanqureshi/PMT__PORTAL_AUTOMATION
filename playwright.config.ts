// playwright.config.ts

import { defineConfig, devices } from '@playwright/test';
import dotenv from 'dotenv';
import { executionConfig } from './src/config/executionConfig';

// Load environment variables
dotenv.config();

// Get environment from .env
const testEnv = process.env.TEST_ENV || 'local';

// Environment URLs
const envUrls: Record<string, { ui: string; api: string }> = {
  local: { ui: 'http://localhost:3000', api: 'http://localhost:3001/api' },
  dev: { ui: 'https://dev.abcapplication.com', api: 'https://dev-api.abcapplication.com/api' },
  qa: { ui: 'https://preprod-v2-portal.paymytuition.com/login', api: 'https://qa-api.abcapplication.com/api' },
  staging: { ui: 'https://staging.abcapplication.com', api: 'https://staging-api.abcapplication.com/api' },
  prod: { ui: 'https://abcapplication.com', api: 'https://api.abcapplication.com/api' },
};

const urls = envUrls[testEnv] || envUrls.local;

export default defineConfig({
  // Global settings
  testDir: './tests',
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 2 : 0,
  workers: process.env.CI ? 4 : 1,

  // ============================================================
  //  REPORTERS
  // ============================================================

  reporter: [
    ['html', { outputFolder: 'report/playwright-report' }],
    ['json', { outputFile: 'report/results.json' }],
     ['list'],
  ],

  // ============================================================
  //  ARTIFACTS (Traces, Screenshots, Videos)
  // ============================================================

  use: {
    trace: executionConfig.traceMode,
    screenshot: 'only-on-failure',
    video: executionConfig.videoMode,
    baseURL: urls.ui,
    headless: executionConfig.headless,
    launchOptions: {
      slowMo: executionConfig.slowMo,
    },
  },

  // Define projects: UI and API
  projects: [
    {
      name: 'ui',
      testMatch: /.*ui.*\.feature/,
      use: {
        ...devices['Desktop Chrome'],
        baseURL: urls.ui,
        headless: executionConfig.headless,
      },
    },
    {
      name: 'api',
      testMatch: /.*api.*\.feature/,
      use: {
        baseURL: urls.api,
        headless: executionConfig.headless,
      },
    },
  ],
});
