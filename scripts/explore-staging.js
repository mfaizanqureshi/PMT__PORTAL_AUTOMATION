const { chromium } = require('playwright');
const path = require('path');

const SCREENSHOT_DIR = path.join(__dirname, '..', 'docs', 'exploration');

(async () => {
  const browser = await chromium.launch({ headless: false, slowMo: 300 });
  const context = await browser.newContext({ viewport: { width: 1280, height: 900 } });
  const page = await context.newPage();

  await page.goto('https://staging-uni.paymytuition.com/login');
  console.log('>>> Browser open — please log in. Script will continue automatically after login...');

  // Wait for login to complete (URL leaves /login)
  await page.waitForURL('**/!(login)*', { timeout: 300000 });
  console.log('>>> Login detected! URL:', page.url());

  // Ensure screenshots directory exists
  const fs = require('fs');
  if (!fs.existsSync(SCREENSHOT_DIR)) fs.mkdirSync(SCREENSHOT_DIR, { recursive: true });

  // 1. Dashboard / landing page
  await page.waitForLoadState('domcontentloaded');
  await page.waitForTimeout(2000);
  await page.screenshot({ path: path.join(SCREENSHOT_DIR, '01-dashboard.png'), fullPage: true });
  console.log('>>> Screenshot: 01-dashboard.png');

  // 2. Navigate to Service Center > Student Emulator
  try {
    // Click side menu if present
    const sideMenu = page.locator('.sidebar, .side-menu, [class*="sidebar"], nav').first();
    await sideMenu.waitFor({ state: 'visible', timeout: 5000 }).catch(() => {});

    await page.screenshot({ path: path.join(SCREENSHOT_DIR, '02-sidebar.png'), fullPage: true });
    console.log('>>> Screenshot: 02-sidebar.png');

    // Try to find Service Center
    const serviceCenter = page.getByText('Service Center', { exact: true });
    if (await serviceCenter.isVisible({ timeout: 3000 }).catch(() => false)) {
      await serviceCenter.click();
      await page.waitForTimeout(1500);
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '03-service-center.png'), fullPage: true });
      console.log('>>> Screenshot: 03-service-center.png');
    }

    // Try to find Student Emulator
    const studentEmulator = page.getByText('Student Emulator', { exact: true });
    if (await studentEmulator.isVisible({ timeout: 3000 }).catch(() => false)) {
      await studentEmulator.click();
      await page.waitForTimeout(1500);
      await page.screenshot({ path: path.join(SCREENSHOT_DIR, '04-student-emulator.png'), fullPage: true });
      console.log('>>> Screenshot: 04-student-emulator.png');
    }
  } catch (e) {
    console.log('>>> Navigation attempt:', e.message);
  }

  // 3. Navigate directly to service-center URL
  await page.goto('https://staging-uni.paymytuition.com/service-center');
  await page.waitForLoadState('domcontentloaded');
  await page.waitForTimeout(2000);
  await page.screenshot({ path: path.join(SCREENSHOT_DIR, '05-service-center-direct.png'), fullPage: true });
  console.log('>>> Screenshot: 05-service-center-direct.png');

  // 4. Get the full page text for analysis
  const pageText = await page.evaluate(() => document.body.innerText);
  fs.writeFileSync(path.join(SCREENSHOT_DIR, 'service-center-text.txt'), pageText, 'utf-8');
  console.log('>>> Page text saved: service-center-text.txt');

  // 5. Look for institution/payment config info
  // Try to find any dropdowns, payment method options, institution selectors
  const allButtons = await page.locator('button, [role="button"], .btn').allInnerTexts();
  const allLinks = await page.locator('a').allInnerTexts();
  const allDropdowns = await page.locator('select, kendo-dropdownlist, [role="listbox"], [role="combobox"]').count();

  fs.writeFileSync(path.join(SCREENSHOT_DIR, 'ui-elements.txt'),
    `Buttons: ${JSON.stringify(allButtons, null, 2)}\n\nLinks: ${JSON.stringify(allLinks, null, 2)}\n\nDropdown count: ${allDropdowns}`,
    'utf-8'
  );
  console.log('>>> UI elements saved: ui-elements.txt');

  // 6. Keep browser open for manual exploration - press Enter to close
  console.log('\n>>> All screenshots saved to docs/exploration/');
  console.log('>>> Press Enter to close the browser...');
  await new Promise(resolve => {
    process.stdin.once('data', resolve);
  });

  await browser.close();
  console.log('>>> Done.');
})();
