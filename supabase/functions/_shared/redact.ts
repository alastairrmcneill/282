const SECRET_KEY = /^(access_token|refresh_token|client_secret|authorization)$/i;

/** JSON for logging, with credentials masked at any depth. */
export function redact(value: unknown): string {
  return JSON.stringify(value, (key, v) => SECRET_KEY.test(key) && v ? "[redacted]" : v);
}
