import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';

export const OWNER = 'owner-uid';
export const INTRUDER = 'intruder-uid';

/** A verified owner's token. Every rule requires `email_verified` (spec §11). */
export const verified = { email_verified: true };

/** Signed in, but the address has not been verified. The rules refuse this. */
export const unverified = { email_verified: false };

let testEnv;

export async function startEmulator() {
  testEnv = await initializeTestEnvironment({
    projectId: 'mindbuddy-rules-test',
    firestore: {
      rules: readFileSync(
        fileURLToPath(new URL('../firestore.rules', import.meta.url)),
        'utf8',
      ),
    },
  });
  return testEnv;
}

export async function stopEmulator() {
  await testEnv?.cleanup();
}

export async function clearData() {
  await testEnv.clearFirestore();
}

/** Firestore as the owner, with a verified address. */
export function asOwner() {
  return testEnv.authenticatedContext(OWNER, verified).firestore();
}

/** Firestore as somebody else — the case that matters most. */
export function asIntruder() {
  return testEnv.authenticatedContext(INTRUDER, verified).firestore();
}

/** Firestore as the owner, before they have verified their address. */
export function asUnverified() {
  return testEnv.authenticatedContext(OWNER, unverified).firestore();
}

/** Firestore with nobody signed in. */
export function asStranger() {
  return testEnv.unauthenticatedContext().firestore();
}

/** Writes a document straight past the rules, to set a test up. */
export async function seed(path, data) {
  await testEnv.withSecurityRulesDisabled(async (context) => {
    await context.firestore().doc(path).set(data);
  });
}

/** A blob in the shape core/crypto writes (spec §11). */
export function ciphertext(bytes = 64) {
  return {
    v: 1,
    nonce: 'n'.repeat(16),
    ciphertext: 'c'.repeat(bytes),
    mac: 'm'.repeat(24),
  };
}

export { assertFails, assertSucceeds };
