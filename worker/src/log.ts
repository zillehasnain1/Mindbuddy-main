import type { ErrorCode } from './errors';

/**
 * Logging, deliberately almost empty.
 *
 * Spec §8: "never log bodies, tokens or model output — log only status,
 * duration and error code." So this records a status, a duration in
 * milliseconds, a route and, if something failed, a code. There is no parameter
 * that could hold user text, which means there is no way to misuse it.
 *
 * Cloudflare's own request logs record the URL and headers, which is why
 * nothing identifying is ever put in a query string or a custom header.
 */
export interface RequestLog {
  route: string;
  status: number;
  durationMs: number;
  code?: ErrorCode;
}

export function logRequest(entry: RequestLog): void {
  // One line, machine-readable, nothing from the request body.
  console.log(
    JSON.stringify({
      route: entry.route,
      status: entry.status,
      ms: Math.round(entry.durationMs),
      ...(entry.code ? { code: entry.code } : {}),
    }),
  );
}
