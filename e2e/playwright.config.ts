import { defineConfig } from '@playwright/test';
import { existsSync } from 'node:fs';

// Use a preinstalled Chromium when there is one (cloud sessions); CI installs Playwright's own.
const local = '/opt/pw-browsers/chromium';
const executablePath = process.env.PLAYWRIGHT_CHROMIUM || (existsSync(local) ? local : undefined);

export default defineConfig({
  testDir: './specs',
  timeout: 30_000,
  // One dev server; transitions are timing-sensitive.
  workers: 1,
  use: {
    baseURL: 'http://localhost:4175',
    viewport: { width: 390, height: 800 },
    launchOptions: executablePath ? { executablePath } : {},
    trace: 'off',
  },
  webServer: {
    command: 'pnpm --filter ionic-ember-router start --port 4175 --strictPort',
    url: 'http://localhost:4175',
    reuseExistingServer: !process.env.CI,
    timeout: 120_000,
  },
});
