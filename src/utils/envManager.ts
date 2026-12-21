// src/utils/envManager.ts

import dotenv from 'dotenv';

// Load environment variables
dotenv.config();

export type Environment = 'local' | 'dev' | 'qa' | 'V2' | 'prod';

export interface EnvironmentConfig {
  name: Environment;
  uiBaseUrl: string;
  apiBaseUrl: string;
  captchaToken: string; //Login body "c" (reCAPTCHA token). used by UI grecaptcha stub and API Login.
  consoleAppPath: string;
  timeout: number;
  retries: number;
}

const configs: Record<Environment, EnvironmentConfig> = {
  local: {
    name: 'local',
    captchaToken: 'test-recaptcha-token',
    uiBaseUrl: '',
    apiBaseUrl: 'http://localhost:3001/api',
    consoleAppPath: './tools',
    timeout: 30000,
    retries: 0,
  },
  dev: {
    name: 'dev',
    captchaToken: 'test-recaptcha-token',
    uiBaseUrl: 'https://staging-uni.paymytuition.com',
    apiBaseUrl: 'http://beta-uni-api.paymytuition.com',
    consoleAppPath: './tools',
    timeout: 30000,
    retries: 1,
  },
  qa: {
    name: 'qa',
    captchaToken: 'test-recaptcha-token',
    uiBaseUrl: 'https://quality-qa-uni.paymytuition.com',
    apiBaseUrl: 'https://quality-qa-uni-api.paymytuition.com',
    consoleAppPath: './tools',
    timeout: 30000,
    retries: 2,
  },
  V2: {
    name: 'V2',
    captchaToken: 'test-recaptcha-token',
    uiBaseUrl: 'https://uat-v2-portal.paymytuition.com',
    apiBaseUrl: 'https://staging-uni-api.paymytuition.com',
    consoleAppPath: './tools',
    timeout: 45000,
    retries: 2,
  },
  prod: {
    name: 'prod',
    captchaToken: 'test-recaptcha-token',
    uiBaseUrl: 'https://abcapplication.com',
    apiBaseUrl: 'https://api.abcapplication.com/api',
    consoleAppPath: './tools',
    timeout: 60000,
    retries: 0,
  },
};

export class EnvManager {
  private static instance: EnvManager;
  private currentEnv: Environment;
  private config: EnvironmentConfig;

  private constructor() {
    // Get environment from .env or default to 'local'
    const env = (process.env.TEST_ENV || 'local') as Environment;
    if (!configs[env]) {
      throw new Error(`Unknown TEST_ENV "${env}". Use one of: ${Object.keys(configs).join(', ')}`);
    }
    this.currentEnv = env;
    this.config = configs[env];
  }

  public static getInstance(): EnvManager {
    if (!EnvManager.instance) {
      EnvManager.instance = new EnvManager();
    }
    return EnvManager.instance;
  }

  public getConfig(): EnvironmentConfig {
    return this.config;
  }

  public getCurrentEnv(): Environment {
    return this.currentEnv;
  }

  public switchEnv(env: Environment): void {
    this.currentEnv = env;
    this.config = configs[env];
    console.log(`Switched to ${env} environment`);
  }

  public getCaptchaToken(): string {
    return this.config.captchaToken;
  }

  public getUiBaseUrl(): string {
    return this.config.uiBaseUrl;
  }

  public getApiBaseUrl(): string {
    return this.config.apiBaseUrl;
  }

  public getConsoleAppPath(): string {
    return this.config.consoleAppPath;
  }

  public getTimeout(): number {
    return this.config.timeout;
  }

  public getRetries(): number {
    return this.config.retries;
  }

  public isProduction(): boolean {
    return this.currentEnv === 'prod';
  }

  public isLocal(): boolean {
    return this.currentEnv === 'local';
  }

  public isDev(): boolean {
    return this.currentEnv === 'dev';
  }

  public isQA(): boolean {
    return this.currentEnv === 'qa';
  }

  public isStaging(): boolean {
    return this.currentEnv === 'V2';
  }

  public getSubdomainUrl(subdomain: string): string {
    return `https://${subdomain}.abcapplication.com`;
  }

  public getEnvUrl(env: Environment): string {
    return configs[env].uiBaseUrl;
  }

  public isEnv(env: Environment): boolean {
    return this.currentEnv === env;
  }
}

// Singleton instance
export const envManager = EnvManager.getInstance();