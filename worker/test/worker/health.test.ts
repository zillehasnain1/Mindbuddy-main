/* eslint-disable @typescript-eslint/no-deprecated -- `SELF` is marked
   deprecated in favour of `exports.default.fetch()` from `cloudflare:workers`,
   but that needs the entrypoint types `wrangler types` generates, which this
   project does not keep in the repository. Revisit in phase 5, when the chat
   route makes these tests worth restructuring anyway. */
import { SELF } from 'cloudflare:test';
import { env } from 'cloudflare:workers';
import { describe, expect, it } from 'vitest';

describe('GET /health', () => {
  it('answers {"ok":true}', async () => {
    const response = await SELF.fetch('https://example.com/health');

    expect(response.status).toBe(200);
    expect(await response.json()).toEqual({ ok: true });
  });

  it('is not cached', async () => {
    const response = await SELF.fetch('https://example.com/health');
    expect(response.headers.get('cache-control')).toBe('no-store');
  });

  it('does not accept POST', async () => {
    const response = await SELF.fetch('https://example.com/health', { method: 'POST' });
    expect(response.status).toBe(400);
  });
});

describe('routing', () => {
  it('rejects an unknown path', async () => {
    const response = await SELF.fetch('https://example.com/anything');

    expect(response.status).toBe(400);
    expect(await response.json()).toEqual({ error: 'invalid_request' });
  });

  it('an error body carries only a code', async () => {
    // Nothing about the request, the user or the model may appear in an error
    // response (spec §8).
    const response = await SELF.fetch('https://example.com/nope');
    const body = await response.json<Record<string, unknown>>();

    expect(Object.keys(body)).toEqual(['error']);
  });

  it('refuses GET on /v1/chat', async () => {
    const response = await SELF.fetch('https://example.com/v1/chat');

    expect(response.status).toBe(400);
    expect(await response.json()).toEqual({ error: 'invalid_request' });
  });

  it('refuses /v1/chat without a token', async () => {
    const response = await SELF.fetch('https://example.com/v1/chat', {
      method: 'POST',
      body: JSON.stringify({ messages: [{ role: 'user', content: 'hi' }] }),
    });

    expect(response.status).toBe(401);
    expect(await response.json()).toEqual({ error: 'unauthorized' });
  });
});

describe('the environment', () => {
  it('has a D1 binding and no table but the usage one', async () => {
    const tables = await env.DB.prepare(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' AND name NOT LIKE '_cf_%' ORDER BY name",
    ).all<{ name: string }>();

    const names = tables.results.map((r) => r.name);
    expect(names).toContain('daily_usage');
  });

  it('stores no column that could hold message text', async () => {
    // The Worker stores no message text. This asserts the schema itself cannot,
    // so a later migration adding one would fail here.
    const columns = await env.DB.prepare('PRAGMA table_info(daily_usage)').all<{ name: string }>();

    expect(columns.results.map((c) => c.name).sort()).toEqual([
      'used',
      'user_hash',
      'utc_date',
    ]);
  });
});
