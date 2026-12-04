import { defineConfig, devices } from "@playwright/test";

const port = Number(process.env.DEMO_PORT ?? 4190);

/** Smoke tests for the docs demo: every page opens, without console errors, on a phone and on a desktop. */
export default defineConfig({
  testDir: "./tests",
  timeout: 60_000,
  retries: process.env.CI ? 1 : 0,
  use: { baseURL: `http://localhost:${port}/`, trace: "off" },
  projects: [
    {
      name: "iphone",
      use: { ...devices["iPhone 14"], browserName: "chromium" },
    },
    { name: "desktop", use: { viewport: { width: 1280, height: 800 } } },
  ],
  webServer: {
    command: `pnpm exec vite build --outDir dist && pnpm exec vite preview --outDir dist --port ${port} --strictPort`,
    url: `http://localhost:${port}/`,
    reuseExistingServer: !process.env.CI,
    timeout: 180_000,
  },
});
