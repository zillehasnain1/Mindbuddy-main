import type { Env as WorkerEnv } from '../../src/config';

declare global {
  // `cloudflare:test` types `env` as `Cloudflare.Env`, which
  // @cloudflare/workers-types leaves empty until `wrangler types` writes it.
  // Augmenting it here gives a test the same bindings the Worker itself sees,
  // so a test cannot reach for one the Worker does not have.
  namespace Cloudflare {
    // An interface, and empty, because this is a declaration merge: it adds
    // the Worker's bindings to the runtime's own `Cloudflare.Env`.
    // eslint-disable-next-line @typescript-eslint/no-empty-object-type
    interface Env extends WorkerEnv {}
  }

  // From vitest.config.ts's `define`.
  const __D1_MIGRATIONS__: { name: string; queries: string[] }[];
}

export {};
