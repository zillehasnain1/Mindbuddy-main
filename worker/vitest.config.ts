import { cloudflareTest, readD1Migrations } from '@cloudflare/vitest-plugin';
import { defineConfig } from 'vitest/config';

// Read on the Node side; applied inside the Workers runtime by the setup file,
// which has no filesystem of its own.
const migrations = await readD1Migrations('./migrations');

/**
 * Two kinds of test, two projects.
 *
 * `unit` runs in plain Node. The prompt, the request validation and the date
 * handling are pure functions, and one of those tests reads the spec off disk
 * to prove the system prompt has not drifted from it — which needs real file
 * access, not the Workers runtime.
 *
 * `worker` runs inside workerd through Miniflare, with a real local D1, for
 * anything that exercises the fetch handler or the database.
 *
 * The Workers project deliberately does **not** read `wrangler.jsonc`. That
 * file declares the Workers AI binding, which has no local implementation, so
 * loading it makes the pool open a remote proxy session and demand a
 * `CLOUDFLARE_API_TOKEN`. Tests must run with no account and no token — in CI
 * and on a fresh clone — so the bindings the tests need are declared here
 * instead, and the model call is stubbed per test when phase 5 adds it.
 */
export default defineConfig({
  test: {
    projects: [
      {
        test: {
          name: 'unit',
          environment: 'node',
          include: ['test/unit/**/*.test.ts'],
        },
      },
      {
        // The define has to sit on this project, not the root config: the
        // Workers project is built separately and does not inherit it.
        define: {
          __D1_MIGRATIONS__: JSON.stringify(migrations),
        },
        plugins: [
          cloudflareTest({
            main: './src/index.ts',
            miniflare: {
              compatibilityDate: '2026-12-01',
              compatibilityFlags: ['nodejs_compat'],
              d1Databases: ['DB'],
              bindings: {
                // Test values only. The real salt is a Worker secret, and the
                // real project ID lives in wrangler.jsonc.
                USER_ID_SALT: 'test-salt-not-a-real-secret',
                FIREBASE_PROJECT_ID: 'mindbuddy-test',
                CHAT_MODEL: '@cf/google/gemma-4-26b-a4b-it',
                CLASSIFIER_MODEL: '@cf/google/gemma-4-26b-a4b-it',
                DAILY_MESSAGE_LIMIT: '30',
                BURST_PER_MINUTE: '6',
                MAX_REPLY_TOKENS: '160',
                MAX_REPLY_TOKENS_NIGHT: '90',
                TEMPERATURE: '0.7',
              },
            },
          }),
        ],
        test: {
          name: 'worker',
          include: ['test/worker/**/*.test.ts'],
          setupFiles: ['./test/worker/setup.ts'],
        },
      },
    ],
  },
});
