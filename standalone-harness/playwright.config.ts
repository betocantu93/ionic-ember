import { defineConfig } from '@playwright/test';
import { existsSync } from 'node:fs';

// Use a preinstalled Chromium when there is one (cloud sessions); CI installs Playwright's own.
const local = '/opt/pw-browsers/chromium';
const executablePath = process.env.PLAYWRIGHT_CHROMIUM || (existsSync(local) ? local : undefined);

export default defineConfig({
  testDir: './tests',
  timeout: 30_000,
  use: {
    baseURL: 'http://localhost:4174',
    launchOptions: executablePath ? { executablePath } : {},
    trace: 'off',
  },
  webServer: {
    command: 'pnpm build && pnpm preview',
    url: 'http://localhost:4174',
    reuseExistingServer: !process.env.CI,
    timeout: 120_000,
  },
});
