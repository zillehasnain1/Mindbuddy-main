import type { Config, Env } from './config';
import { WorkerError } from './errors';

/**
 * Hashes a Firebase uid with the Worker's salt.
 *
 * The rate-limit table is keyed by this rather than the uid itself, so that a
 * leak of the table cannot be joined back to an account without the salt
 * (spec §8). SHA-256 over `salt:uid` is enough: the uid is high-entropy, so
 * this is not a password hash problem, and the salt stops a precomputed table
 * of Firebase uids being useful.
 */
export async function hashUserId(uid: string, salt: string): Promise<string> {
  if (!salt) {
    // Never fall back to an unsalted hash, and never fall back to storing the
    // uid. A missing salt is a misconfiguration, not a reason to write a
    // weaker row.
    throw WorkerError.unavailable('no salt');
  }
  const data = new TextEncoder().encode(`${salt}:${uid}`);
  const digest = await crypto.subtle.digest('SHA-256', data);
  return [...new Uint8Array(digest)]
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}

/** Today's date in UTC, as `yyyy-mm-dd`. The allowance resets at 00:00 UTC. */
export function utcDate(now: Date = new Date()): string {
  return now.toISOString().slice(0, 10);
}

/** The current UTC minute, as `yyyy-mm-ddThh:mm`. */
export function utcMinute(now: Date = new Date()): string {
  return now.toISOString().slice(0, 16);
}

export interface UsageResult {
  /** How many messages this user has left today, after this one. */
  remaining: number;
}

/**
 * Counts one message against today's allowance, atomically.
 *
 * One statement does the whole thing: insert the row at 1, or bump it if the
 * row exists, and only when it is still under the limit. `RETURNING used` tells
 * us whether it happened — no row back means the limit was already reached.
 *
 * Doing it in a single statement matters: two requests arriving together must
 * not both read 29 and both write 30.
 *
 * Safety replies do not go through here at all: the app's safety path is never
 * rate-limited (spec §8), and the caller decides that before calling.
 */
export async function consumeDailyMessage(
  env: Env,
  config: Config,
  userHash: string,
  now: Date = new Date(),
): Promise<UsageResult> {
  const date = utcDate(now);

  const row = await env.DB.prepare(
    `INSERT INTO daily_usage (user_hash, utc_date, used)
     VALUES (?1, ?2, 1)
     ON CONFLICT (user_hash, utc_date)
       DO UPDATE SET used = used + 1
       WHERE used < ?3
     RETURNING used`,
  )
    .bind(userHash, date, config.dailyMessageLimit)
    .first<{ used: number }>();

  if (row === null) {
    throw WorkerError.userLimit();
  }

  return { remaining: Math.max(0, config.dailyMessageLimit - row.used) };
}

/**
 * The short burst limit: at most `burstPerMinute` messages in one UTC minute
 * (spec §8, requirement 3).
 *
 * This is about protecting the Worker and the shared Workers AI allowance from
 * a runaway client, not about rationing the user's day — so it is checked
 * before the daily allowance is spent, and a request it rejects costs the user
 * nothing from their thirty.
 *
 * A fixed minute window, rather than a sliding one, is deliberate: a sliding
 * window needs either a row per request or a read-then-write, and this has to
 * stay inside 10 ms of CPU.
 */
export async function consumeBurst(
  env: Env,
  config: Config,
  userHash: string,
  now: Date = new Date(),
): Promise<void> {
  const row = await env.DB.prepare(
    `INSERT INTO burst_usage (user_hash, minute, used)
     VALUES (?1, ?2, 1)
     ON CONFLICT (user_hash, minute)
       DO UPDATE SET used = used + 1
       WHERE used < ?3
     RETURNING used`,
  )
    .bind(userHash, utcMinute(now), config.burstPerMinute)
    .first<{ used: number }>();

  if (row === null) throw WorkerError.userLimit();
}

/**
 * How many messages are left today, without consuming one.
 *
 * Used to put `remaining` in the `meta` event when a reply is not counted, such
 * as a safety reply.
 */
export async function remainingToday(
  env: Env,
  config: Config,
  userHash: string,
  now: Date = new Date(),
): Promise<number> {
  const row = await env.DB.prepare(
    'SELECT used FROM daily_usage WHERE user_hash = ?1 AND utc_date = ?2',
  )
    .bind(userHash, utcDate(now))
    .first<{ used: number }>();

  return Math.max(0, config.dailyMessageLimit - (row?.used ?? 0));
}

/**
 * Deletes rows older than two days (spec §8).
 *
 * Called from the scheduled handler. Today and the two days before it are kept,
 * so a phone whose time zone puts it behind UTC — or one that was offline over
 * a day boundary — still sees a consistent count.
 */
export async function pruneOldUsage(env: Env, now: Date = new Date()): Promise<number> {
  const cutoff = new Date(now.getTime() - 2 * 24 * 60 * 60 * 1000);
  const result = await env.DB.prepare(
    'DELETE FROM daily_usage WHERE utc_date < ?1',
  )
    .bind(utcDate(cutoff))
    .run();

  // Burst rows are worthless after the minute has passed, so they go with a
  // much shorter cutoff.
  const burstCutoff = new Date(now.getTime() - 10 * 60 * 1000);
  const burst = await env.DB.prepare(
    'DELETE FROM burst_usage WHERE minute < ?1',
  )
    .bind(utcMinute(burstCutoff))
    .run();

  return result.meta.changes + burst.meta.changes;
}
