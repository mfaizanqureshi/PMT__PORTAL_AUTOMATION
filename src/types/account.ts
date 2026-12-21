// Hand-written from the Swagger spec (components.schemas) and real QA responses.
// The spec marks every field nullable/optional; these types are stricter on purpose:
// they describe what our tests actually send and expect.

// Swagger: AuthenticationRequest (POST /v2/Account/Login)
export interface LoginRequest {
  userEmail: string;
  password: string;
  c: string;
}

// Swagger: RegisterRequest (POST /v2/Account/Register)
export interface RegisterRequest {
  id: string;
  firstName: string;
  lastName: string;
  email: string;
  password: string;
  phoneNumber: string;
  phoneCodeId: string;
  twoFactor_Email: boolean;
  twoFactor_Phone: boolean;
  instituteIds: number[];
}

// Not in the spec (it documents no responses) - captured from real QA calls.
export interface ApiError {
  code: number;
  message: string;
}

// Every uni-portal response is wrapped in this envelope.
export interface ApiEnvelope<T> {
  statusCode: number | string | ApiError[] | null;
  errors: ApiError[] | null;
  isSucceeded: boolean;
  data: T | null;
}

// data of a successful login, e.g. { type: "Token", message: "Authenticated", roles: ["Sub_Admin"] }
export interface LoginResponseData {
  type: string;
  code: string;
  message: string;
  email: string;
  contact: string | null;
  roles: string[];
  jwToken: string;
}

export type LoginResponse = ApiEnvelope<LoginResponseData> & { twoFactorRequired: boolean };
