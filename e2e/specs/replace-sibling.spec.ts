// Ported from `IONIC/packages/react-router/test/base/tests/e2e/playwright/replace-sibling.spec.ts` (its tier-E rows in docs/TEST-PLAN.md).
import { test, expect } from "@playwright/test";

import { ionSwipeToGoBack } from "./utils/drag-utils.ts";
import { ionPageVisible } from "./utils/test-utils.ts";

/**
 * A replace must only unmount the page it replaces. Sibling pages (same parent
 * path) that are still in the back history must stay mounted, so going back
 * shows the same page with its state.
 *
 * https://github.com/ionic-team/ionic-framework/issues/31815
 */
test.describe("replace to a sibling route", () => {
  test("should swipe back to the page behind a replaced page", async ({
    page,
  }, testInfo) => {
    testInfo.annotations.push({
      type: "issue",
      description: "https://github.com/ionic-team/ionic-framework/issues/31815",
    });
    // Real animations are needed for the swipe gesture, so no testing mode.
    await page.goto("/replace-sibling/home?ionic:mode=ios");
    await ionPageVisible(page, "replace-sibling-home");

    const home = page.locator('[data-pageid="replace-sibling-home"]');
    await home.locator('[data-testid="increment"]').click();
    await expect(home.locator('[data-testid="home-count"]')).toHaveText("1");
    const mountBefore = await home
      .locator('[data-testid="home-mount"]')
      .textContent();

    await home.locator('[data-testid="open-new"]').click();
    await ionPageVisible(page, "replace-sibling-new");

    await page.locator('[data-testid="save"]').click();
    await ionPageVisible(page, "replace-sibling-list");
    await page.waitForTimeout(500);

    await ionSwipeToGoBack(page, true);
    await ionPageVisible(page, "replace-sibling-home");
    await expect(page).toHaveURL(/\/replace-sibling\/home(\?|$)/);
    await expect(home.locator('[data-testid="home-mount"]')).toHaveText(
      mountBefore!,
    );
    await expect(home.locator('[data-testid="home-count"]')).toHaveText("1");
  });
});
