import { defineConfig, devices } from '@playwright/test';

/**
 * Playwright config for TaskFlowIA E2E smoke tests.
 *
 * Expects the Astro SSR dev server running on port 4321
 * or override via E2E_BASE_URL env variable.
 */
export default defineConfig({
  testDir: './e2e',
  timeout: 30_000,
  retries: 1,
  reporter: [['list'], ['html', { open: 'never' }]],

  use: {
    baseURL: process.env.E2E_BASE_URL ?? 'http://localhost:4321',
    trace: 'on-first-retry',
    screenshot: 'only-on-failure',
  },

  projects: [
    {
      name: 'chromium',
      use: { ...devices['Desktop Chrome'] },
    },
  ],

  /* Start dev server before running E2E if not already running */
  webServer: {
    command: 'npm run dev',
    port: 4321,
    reuseExistingServer: true,
    timeout: 60_000,
  },
});
