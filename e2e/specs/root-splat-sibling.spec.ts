// Ported from `IONIC/packages/react-router/test/base/tests/e2e/playwright/root-splat-sibling.spec.ts` (its tier-E rows in docs/TEST-PLAN.md).
import { test, expect } from "@playwright/test";

import { ionSwipeToGoBack } from "./utils/drag-utils.ts";
import { ionPageHidden, ionPageVisible } from "./utils/test-utils.ts";

/**
 * A splat route can be the outlet's container page rather than a 404. When a more specific
 * sibling is pushed over it, the container must stay mounted behind so back reveals the same
 * page with its state intact. splat-sibling.spec.ts covers that one level down; this covers
 * it in the root outlet, which is served under its own basename.
 *
 * https://github.com/ionic-team/ionic-framework/issues/31477
 */
test.describe("root splat route with a more specific sibling", () => {
  // Animations stay on here, so the gesture reveals the page underneath rather than a
  // commit doing it.
  test("reveals the tabs page while swiping back", async ({
    page,
  }, testInfo) => {
    testInfo.annotations.push({
      type: "issue",
      description: "https://github.com/ionic-team/ionic-framework/issues/31477",
    });

    await page.goto("/root-splat-sibling/feed?ionic:mode=ios");
    await ionPageVisible(page, "root-splat-sibling-feed");

    await page.locator('[data-testid="increment"]').click();
    await expect(page.locator('[data-testid="count"]')).toHaveText("1");

    await page.locator('[data-testid="open-detail"]').click();
    await ionPageVisible(page, "root-splat-sibling-detail");
    // ionPageHidden resolves early here, because the deactivation scan applies
    // ion-page-hidden at render time rather than on commit, so wait out the push
    // transition before starting the gesture.
    await ionPageHidden(page, "root-splat-sibling-tabs");
    await page.waitForTimeout(600);

    await ionSwipeToGoBack(
      page,
      true,
      "ion-router-outlet#root-splat-sibling-outlet",
    );

    await ionPageVisible(page, "root-splat-sibling-tabs");
    await expect(page.locator('[data-testid="count"]')).toHaveText("1");
  });
});
