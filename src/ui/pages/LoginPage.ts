import { Page, Locator } from '@playwright/test';
import { BasePage } from './BasePage';

export class LoginPage extends BasePage {
  private emailInput: Locator;
  private passwordInput: Locator;
  private loginButton: Locator;
  private logoutButton: Locator;
  private errorMessage: Locator;

  constructor(page: Page) {
    super(page);

    this.emailInput = page.locator('input[placeholder="Enter email*"]');
    this.passwordInput = page.locator('input[type="password"][placeholder="Enter password*"]');
    this.loginButton = page.getByRole('button', { name: /log\s?in/i });
    this.logoutButton = page.getByRole('button', { name: 'logout' });
    // Server-side failures surface as an ngx-toastr toast; client-side validation
    // (e.g. malformed email) surfaces as an inline Kendo form error with no API call.
    this.errorMessage = page.locator('#toast-container .toast-message, kendo-formerror').first();
  }

  // In a shared browser session, a later scenario may already be authenticated —
  // the app then redirects away from /login instead of showing the form. Race the
  // email field against that redirect instead of assuming the form always appears.
  async goto(): Promise<void> {
    await this.navigate('/login');
    await this.page.waitForLoadState('domcontentloaded');
    await Promise.race([
      this.emailInput.waitFor({ state: 'visible' }),
      this.page.waitForURL('**/payments*'),
    ]);
  }

  isOnLoginForm(): boolean {
    return this.page.url().includes('/login');
  }

  async login(email: string, password: string): Promise<void> {
    await this.fillLocator(this.emailInput, email);
    await this.fillLocator(this.passwordInput, password);
    await this.clickLocator(this.loginButton);
  }

  async clickLogout(): Promise<void> {
    await this.logoutButton.click();
  }

  async isErrorMessageVisible(): Promise<boolean> {
    return await this.errorMessage
      .waitFor({ state: 'visible' })
      .then(() => true)
      .catch(() => false);
  }

  async getErrorMessageText(): Promise<string> {
    return ((await this.errorMessage.textContent()) ?? '').trim();
  }
}