import { request, APIRequestContext, APIResponse } from '@playwright/test';
import { envManager } from '../../utils/envManager';

export interface ApiResult<T = any> {
  response: APIResponse;
  status: number;
  body: T;
}

export interface ApiRequestOptions {
  body?: unknown;
  params?: Record<string, string | number | boolean>;
}

// One instance per scenario (created by CustomWorld, disposed in the After hook).
// Plays the role of Postman's {{baseURL}} + saved token: steps pass only the path and payload.
export class ApiClient {
  private context?: APIRequestContext;
  private token?: string;

  setToken(token?: string): void {
    this.token = token;
  }

  async send<T = any>(method: string, path: string, options: ApiRequestOptions = {}): Promise<ApiResult<T>> {
    const headers: Record<string, string> = {
      accept: 'application/json, text/plain, */*',
      'content-type': 'application/json',
    };
    if (this.token) {
      headers.authorization = `Bearer ${this.token}`;
    }

    const response = await (await this.getContext()).fetch(`${envManager.getApiBaseUrl()}${path}`, {
      method,
      headers,
      data: options.body,
      params: options.params,
      failOnStatusCode: false,
    });

    return {
      response,
      status: response.status(),
      body: await response.json().catch(() => ({})),
    };
  }

  async dispose(): Promise<void> {
    await this.context?.dispose();
    this.context = undefined;
  }

  // Created lazily so UI-only scenarios never open an HTTP context.
  private async getContext(): Promise<APIRequestContext> {
    if (!this.context) {
      this.context = await request.newContext();
    }
    return this.context;
  }
}
