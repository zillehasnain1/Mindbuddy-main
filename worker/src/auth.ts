import { createRemoteJWKSet, jwtVerify } from 'jose';

import { WorkerError } from './errors';

/**
 * Google's public keys for Firebase ID tokens.
 *
 * `createRemoteJWKSet` caches the key set and refetches only when it sees a
 * `kid` it does not know, which keeps this well inside the 10 ms CPU budget for
 * the common case (spec §8).
 *
 * One set per isolate, keyed by nothing — the URL is fixed.
 */
const JWKS = createRemoteJWKSet(
  new URL('https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com'),
  {
    cacheMaxAge: 60 * 60 * 1000,
    cooldownDuration: 30 * 1000,
  },
);

/** What the Worker needs from a verified token, and nothing more. */
export interface VerifiedUser {
  /** The Firebase uid. Used only to compute the rate-limit hash. */
  uid: string;
}

/**
 * Verifies a Firebase ID token (spec §8).
 *
 * All of the following must hold, or the request is `unauthorized`:
 *   - RS256, signed by a current Google key;
 *   - `aud` is the Firebase project ID;
 *   - `iss` is `https://securetoken.google.com/<project-id>`;
 *   - not expired, and `auth_time` is in the past;
 *   - `sub` is a non-empty string;
 *   - the email address is verified.
 *
 * Nothing about the token is logged, including on failure. The `hint` on the
 * thrown error is for a developer reading a stack trace locally; it never
 * reaches a log or a response.
 */
export async function verifyFirebaseToken(
  authorization: string | null,
  projectId: string,
): Promise<VerifiedUser> {
  if (!authorization) throw WorkerError.unauthorized('no header');

  const match = /^Bearer (.+)$/.exec(authorization.trim());
  if (!match || !match[1]) throw WorkerError.unauthorized('bad scheme');
  const token = match[1];

  if (!projectId) {
    // Misconfiguration, not the caller's fault — but it must never be treated
    // as a pass.
    throw WorkerError.unavailable('no project id');
  }

  let payload: Awaited<ReturnType<typeof jwtVerify>>['payload'];
  try {
    ({ payload } = await jwtVerify(token, JWKS, {
      algorithms: ['RS256'],
      audience: projectId,
      issuer: `https://securetoken.google.com/${projectId}`,
      clockTolerance: 60,
    }));
  } catch {
    // Signature, audience, issuer or expiry — the caller learns only that it
    // was rejected.
    throw WorkerError.unauthorized('verify failed');
  }

  const sub = payload.sub;
  if (typeof sub !== 'string' || sub.length === 0) {
    throw WorkerError.unauthorized('no sub');
  }

  if (payload['email_verified'] !== true) {
    throw WorkerError.unauthorized('email unverified');
  }

  const authTime = payload['auth_time'];
  if (typeof authTime === 'number' && authTime > Date.now() / 1000 + 60) {
    throw WorkerError.unauthorized('auth_time in the future');
  }

  return { uid: sub };
}
