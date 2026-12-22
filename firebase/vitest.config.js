import { defineConfig } from 'vitest/config';

export default defineConfig({
  test: {
    include: ['test/**/*.test.js'],
    // The emulator is a real process; these are not unit tests.
    testTimeout: 20_000,
    hookTimeout: 30_000,
    // One worker: every test shares the one emulator and clears it between
    // tests, so running them in parallel would have them clearing each other's
    // data.
    fileParallelism: false,
    pool: 'forks',
    maxWorkers: 1,
    minWorkers: 1,
  },
});
