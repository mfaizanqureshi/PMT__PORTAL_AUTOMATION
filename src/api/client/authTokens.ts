import { ApiClient } from './apiClient';
import { envManager } from '../../utils/envManager';
import apiEndpoints from '../../fixtures/apiEndpoints.json';
import { LoginRequest,LoginResponse } from '../../types/account';

// Cached for the whole run (per Cucumber worker process), so the suite logs in once
// instead of once per scenario - the equivalent of Postman's saved token variable.
let cachedToken: string | undefined;

export async function getAuthToken(client: ApiClient): Promise<string> {
  if (cachedToken) {
    return cachedToken;
  }

  const email = process.env.TEST_USERNAME;
  const password = process.env.TEST_PASSWORD;
  if (!email || !password) {
    throw new Error('TEST_USERNAME and TEST_PASSWORD must be configured before running API tests.');
  }

  const loginRequest: LoginRequest = { userEmail: email, password, c: envManager.getCaptchaToken() };
  const { status, body } = await client.send<LoginResponse>('POST', apiEndpoints.account.login.path, {
    body: loginRequest,
  });

  const token = body?.data?.jwToken;
  if (status !== 200 || !token) {
    throw new Error(`API login failed (${status}): ${JSON.stringify(body?.errors ?? body)}`);
  }

  cachedToken = token;
  return token;
}

// For tests that must force a fresh login (e.g. after logout or an expired token).
export function clearAuthToken(): void {
  cachedToken = undefined;
}

// The login JWT carries the user's id in its "uid" claim (needed by e.g. GET /v2/Account/User?Id=).
export function getTokenClaim(token: string, claim: string): string | undefined {
  const payload = JSON.parse(Buffer.from(token.split('.')[1], 'base64url').toString());
  return payload[claim];
}
