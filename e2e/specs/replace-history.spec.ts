// Ported from `IONIC/packages/react-router/test/base/tests/e2e/playwright/replace-history.spec.ts` (its tier-E rows in docs/TEST-PLAN.md).
import { test } from "@playwright/test";
import {
  ionPageVisible,
  ionPageDoesNotExist,
  ionNav,
  md,
} from "./utils/test-utils.ts";

test.describe("Replace History Entries", () => {
  /**
   * Tests replace with animations enabled (no ionic:_testing=true).
   * Animation timing can affect how history entries are processed.
   */
  test("replace should not create duplicate history entries with animations", async ({
    page,
  }) => {
    await page.goto(md("/"));
    await ionPageVisible(page, "home");

    await ionNav(page, "ion-item", "Replace Action");
    await ionPageVisible(page, "page1");

    await page.locator("#go-to-page2").click();
    await ionPageVisible(page, "page2");

    await page.locator("#go-to-page3").click();
    await ionPageVisible(page, "page3");

    // Wait for replace animation and cleanup
    await page.waitForTimeout(500);
    await ionPageDoesNotExist(page, "page2");

    // Browser back from page3 -> page1
    await page.goBack();
    await page.waitForTimeout(500);
    await ionPageVisible(page, "page1");

    // Browser back from page1 -> home (not page1 again)
    await page.goBack();
    await page.waitForTimeout(500);
    await ionPageVisible(page, "home");
  });
});
