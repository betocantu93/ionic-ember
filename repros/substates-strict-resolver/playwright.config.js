import { defineConfig } from '@playwright/test';

const port = Number(process.env.REPRO_PORT ?? 4195);

export default defineConfig({
  testDir: './tests',
  timeout: 30_000,
  use: { baseURL: `http://localhost:${port}/`, trace: 'off' },
  webServer: {
    command: `pnpm exec vite build && pnpm exec vite preview --port ${port} --strictPort`,
    url: `http://localhost:${port}/`,
    reuseExistingServer: !process.env.CI,
    timeout: 120_000,
  },
});
