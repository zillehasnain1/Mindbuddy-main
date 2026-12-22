import { env } from 'cloudflare:workers';
import { beforeEach, describe, expect, it } from 'vitest';

import { readConfig } from '../../src/config';
import { WorkerError } from '../../src/errors';
import {
  consumeDailyMessage,
  hashUserId,
  pruneOldUsage,
  remainingToday,
  utcDate,
} from '../../src/rate_limit';

const config = readConfig(env);

beforeEach(async () => {
  await env.DB.prepare('DELETE FROM daily_usage').run();
});

describe('hashUserId', () => {
  it('is stable for the same uid and salt', async () => {
    const a = await hashUserId('user-1', 'salt');
    const b = await hashUserId('user-1', 'salt');
    expect(a).toBe(b);
    expect(a).toMatch(/^[0-9a-f]{64}$/);
  });

  it('differs for a different uid', async () => {
    expect(await hashUserId('user-1', 'salt')).not.toBe(await hashUserId('user-2', 'salt'));
  });

  it('differs for a different salt, so the table cannot be precomputed', async () => {
    expect(await hashUserId('user-1', 'salt-a')).not.toBe(await hashUserId('user-1', 'salt-b'));
  });

  it('never contains the uid', async () => {
    const hash = await hashUserId('recognisable-uid', 'salt');
    expect(hash).not.toContain('recognisable');
  });

  it('refuses to hash without a salt, rather than writing a weaker row', async () => {
    // A missing salt is a misconfiguration. Falling back to an unsalted hash
    // would silently weaken the one thing that keeps this table unlinkable.
    await expect(hashUserId('user-1', '')).rejects.toMatchObject({ code: 'unavailable' });
  });
});

describe('utcDate', () => {
  it('formats as yyyy-mm-dd in UTC', () => {
    expect(utcDate(new Date('2026-12-22T03:33:00Z'))).toBe('2026-12-22');
  });

  it('rolls over at midnight UTC, which is 05:00 in Pakistan', () => {
    expect(utcDate(new Date('2026-12-22T23:59:59Z'))).toBe('2026-12-22');
    expect(utcDate(new Date('2026-12-23T00:00:00Z'))).toBe('2026-12-23');
  });
});

describe('consumeDailyMessage', () => {
  it('counts the first message and reports what is left', async () => {
    const hash = await hashUserId('user-1', 'salt');
    const result = await consumeDailyMessage(env, config, hash);

    expect(result.remaining).toBe(config.dailyMessageLimit - 1);
  });

  it('counts each message once', async () => {
    const hash = await hashUserId('user-1', 'salt');

    for (let i = 1; i <= 5; i++) {
      const result = await consumeDailyMessage(env, config, hash);
      expect(result.remaining).toBe(config.dailyMessageLimit - i);
    }
  });

  it('refuses the message after the limit, with user_limit', async () => {
    const hash = await hashUserId('user-1', 'salt');
    const small = { ...config, dailyMessageLimit: 3 };

    await consumeDailyMessage(env, small, hash);
    await consumeDailyMessage(env, small, hash);
    const last = await consumeDailyMessage(env, small, hash);
    expect(last.remaining).toBe(0);

    await expect(consumeDailyMessage(env, small, hash)).rejects.toMatchObject({
      code: 'user_limit',
    });
  });

  it('never lets the count pass the limit, even under concurrent requests', async () => {
    // Two requests arriving together must not both read 2 and both write 3.
    // The insert, the bump and the limit check are one statement for exactly
    // this reason.
    const hash = await hashUserId('user-1', 'salt');
    const small = { ...config, dailyMessageLimit: 5 };

    const attempts = await Promise.allSettled(
      Array.from({ length: 12 }, () => consumeDailyMessage(env, small, hash)),
    );

    const accepted = attempts.filter((a) => a.status === 'fulfilled').length;
    const refused = attempts.filter(
      (a) => a.status === 'rejected' && (a.reason as WorkerError).code === 'user_limit',
    ).length;

    expect(accepted).toBe(5);
    expect(refused).toBe(7);

    const row = await env.DB.prepare(
      'SELECT used FROM daily_usage WHERE user_hash = ?1',
    )
      .bind(hash)
      .first<{ used: number }>();
    expect(row?.used).toBe(5);
  });

  it('counts each user separately', async () => {
    const a = await hashUserId('user-a', 'salt');
    const b = await hashUserId('user-b', 'salt');
    const small = { ...config, dailyMessageLimit: 2 };

    await consumeDailyMessage(env, small, a);
    await consumeDailyMessage(env, small, a);
    await expect(consumeDailyMessage(env, small, a)).rejects.toMatchObject({
      code: 'user_limit',
    });

    // b is untouched by a hitting the limit.
    const result = await consumeDailyMessage(env, small, b);
    expect(result.remaining).toBe(1);
  });

  it('starts a fresh allowance on a new UTC day', async () => {
    const hash = await hashUserId('user-1', 'salt');
    const small = { ...config, dailyMessageLimit: 1 };
    const day1 = new Date('2026-12-22T10:00:00Z');
    const day2 = new Date('2026-12-23T10:00:00Z');

    await consumeDailyMessage(env, small, hash, day1);
    await expect(consumeDailyMessage(env, small, hash, day1)).rejects.toMatchObject({
      code: 'user_limit',
    });

    const next = await consumeDailyMessage(env, small, hash, day2);
    expect(next.remaining).toBe(0);
  });

  it('writes no message text — the row holds a hash, a date and a count', async () => {
    const hash = await hashUserId('user-1', 'salt');
    await consumeDailyMessage(env, config, hash);

    const row = await env.DB.prepare('SELECT * FROM daily_usage LIMIT 1').first();

    expect(Object.keys(row ?? {}).sort()).toEqual(['used', 'user_hash', 'utc_date']);
  });
});

describe('remainingToday', () => {
  it('is the full allowance before anything is sent', async () => {
    const hash = await hashUserId('user-1', 'salt');
    expect(await remainingToday(env, config, hash)).toBe(config.dailyMessageLimit);
  });

  it('does not consume a message', async () => {
    // A safety reply is not counted against the allowance (spec §8), but its
    // meta event still reports what is left.
    const hash = await hashUserId('user-1', 'salt');
    await consumeDailyMessage(env, config, hash);

    const first = await remainingToday(env, config, hash);
    const second = await remainingToday(env, config, hash);

    expect(first).toBe(config.dailyMessageLimit - 1);
    expect(second).toBe(first);
  });
});

describe('pruneOldUsage', () => {
  it('deletes rows older than two days and keeps today and the two before it', async () => {
    const hash = await hashUserId('user-1', 'salt');
    const now = new Date('2026-12-22T03:00:00Z');

    for (const date of ['2026-12-18', '2026-12-19', '2026-12-20', '2026-12-21', '2026-12-22']) {
      await env.DB.prepare(
        'INSERT INTO daily_usage (user_hash, utc_date, used) VALUES (?1, ?2, 1)',
      )
        .bind(hash, date)
        .run();
    }

    const removed = await pruneOldUsage(env, now);
    expect(removed).toBe(2);

    const left = await env.DB.prepare('SELECT utc_date FROM daily_usage ORDER BY utc_date').all<{
      utc_date: string;
    }>();
    expect(left.results.map((r) => r.utc_date)).toEqual([
      '2026-12-20',
      '2026-12-21',
      '2026-12-22',
    ]);
  });

  it('is safe to run when there is nothing to delete', async () => {
    expect(await pruneOldUsage(env)).toBe(0);
  });
});
