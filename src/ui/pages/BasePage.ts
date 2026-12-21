// src/ui/pages/BasePage.ts

import fs from 'fs';
import path from 'path';
import { Page, Locator, expect } from '@playwright/test';
import { envManager } from '../../utils/envManager';

export class BasePage {
  protected page: Page;

  constructor(page: Page) {
    this.page = page;
  }

  // Navigate to a URL (handles both absolute and relative URLs)
  async navigate(url: string): Promise<void> {
    // If URL is relative (starts with /), prepend base URL
    let fullUrl = url;
    if (url.startsWith('/')) {
      const baseUrl = envManager.getUiBaseUrl();
      fullUrl = baseUrl + url;
    }
    await this.page.goto(fullUrl, { waitUntil: 'load' });
  }

  // Get page title
  async getTitle(): Promise<string> {
    return await this.page.title();
  }

  // Get current URL
  async getCurrentUrl(): Promise<string> {
    return this.page.url();
  }

  // Wait for element to be visible
  async waitForElement(selector: string, timeout?: number): Promise<void> {
    await this.page.waitForSelector(selector, { timeout });
  }

  // Wait for element to be visible (Locator version)
  async waitForLocator(locator: Locator, timeout?: number): Promise<void> {
    await locator.waitFor({ timeout });
  }

  // Click on element
  async click(selector: string): Promise<void> {
    await this.page.click(selector);
  }

  // Click on element (Locator version)
  async clickLocator(locator: Locator): Promise<void> {
    await locator.click();
  }

  // Fill input field
  async fill(selector: string, text: string): Promise<void> {
    await this.page.fill(selector, text);
  }

  // Fill input field (Locator version)
  async fillLocator(locator: Locator, text: string): Promise<void> {
    await locator.fill(text);
  }

  // Get text from element
  async getText(selector: string): Promise<string> {
    return await this.page.textContent(selector) || '';
  }

  // Get text from element (Locator version)
  async getTextLocator(locator: Locator): Promise<string> {
    return await locator.textContent() || '';
  }

  // Check if element is visible
  async isVisible(selector: string): Promise<boolean> {
    return await this.page.isVisible(selector);
  }

  // Check if element is visible (Locator version)
  async isLocatorVisible(locator: Locator): Promise<boolean> {
    return await locator.isVisible();
  }

  // Take screenshot
  async takeScreenshot(name?: string): Promise<void> {
    const screenshotDir = path.join(process.cwd(), 'report', 'screenshots');
    fs.mkdirSync(screenshotDir, { recursive: true });

    const screenshotPath = path.join(screenshotDir, `${name || 'screenshot'}.png`);
    await this.page.screenshot({ path: screenshotPath });
  }

  // Wait for page to load
  async waitForLoadState(): Promise<void> {
    await this.page.waitForLoadState('networkidle');
  }

  // Pause for debugging
  async pause(): Promise<void> {
    await this.page.pause();
  }

  // Get page instance
  getPage(): Page {
    return this.page;
  }
}