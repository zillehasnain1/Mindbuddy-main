import { applyD1Migrations } from 'cloudflare:test';
import { env } from 'cloudflare:workers';
import { beforeAll } from 'vitest';

/**
 * Creates the rate-limit table before the Workers-runtime tests run.
 *
 * The migrations are read off disk by `vitest.config.ts`, which runs in Node,
 * and handed in through a define — the Workers runtime has no filesystem.
 */
declare const __D1_MIGRATIONS__: { name: string; queries: string[] }[];

beforeAll(async () => {
  await applyD1Migrations(env.DB, __D1_MIGRATIONS__);
});
