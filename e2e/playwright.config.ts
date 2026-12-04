import { defineConfig } from '@playwright/test';
import { existsSync } from 'node:fs';

// Use a preinstalled Chromium when there is one (cloud sessions); CI installs Playwright's own.
const local = '/opt/pw-browsers/chromium';
const executablePath = process.env.PLAYWRIGHT_CHROMIUM || (existsSync(local) ? local : undefined);
// E2E_PORT lets two checkouts run the suite at the same time.
const port = Number(process.env.E2E_PORT ?? 4175);

export default defineConfig({
  testDir: './specs',
  globalSetup: './global-setup.ts',
  timeout: 30_000,
  // One dev server; transitions are timing-sensitive.
  workers: 1,
  use: {
    baseURL: `http://localhost:${port}`,
    viewport: { width: 390, height: 800 },
    launchOptions: executablePath ? { executablePath } : {},
    trace: 'off',
  },
  webServer: {
    command: `pnpm --filter ionic-ember-router start --port ${port} --strictPort`,
    url: `http://localhost:${port}`,
    reuseExistingServer: !process.env.CI,
    timeout: 120_000,
  },
});
