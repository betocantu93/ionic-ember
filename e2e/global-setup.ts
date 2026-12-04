import { chromium, type FullConfig } from '@playwright/test';

/**
 * Warms up the dev server before the first test: on a cold start Vite optimizes dependencies on the first request
 * and may reload the page once, which takes longer than a test's 5 s expectations (the first test failed on CI).
 */
export default async function globalSetup(config: FullConfig): Promise<void> {
  const { baseURL, launchOptions } = config.projects[0]!.use;
  const browser = await chromium.launch(launchOptions);
  try {
    const page = await browser.newPage();
    await page.goto(baseURL!);
    await page.locator('#home:not(.ion-page-invisible)').waitFor({ timeout: 90_000 });
    // A reload triggered by the dependency optimizer lands after the first render: let it happen here.
    await page.waitForTimeout(2_000);
    await page.locator('#home:not(.ion-page-invisible)').waitFor({ timeout: 30_000 });
  } finally {
    await browser.close();
  }
}
