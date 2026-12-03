// Ported from `IONIC/packages/react-router/test/base/tests/e2e/playwright/param-swipe-back.spec.ts` (its tier-E rows in docs/TEST-PLAN.md).
import { test } from "@playwright/test";
import {
  ionPageVisible,
  ionPageHidden,
  ionPageDoesNotExist,
} from "./utils/test-utils.ts";
import { ionSwipeToGoBack } from "./utils/drag-utils.ts";

const IOS_MODE = "ionic:mode=ios";

/**
 * Tests for issue #27900:
 * Swipe back gesture breaks with Ionic React Router on certain parameterized route changes.
 *
 * Two reproductions from the issue:
 * A) /foo/alex -> /baz -> /foo/sean -> swipe back (ok) -> swipe back (broken)
 * B) /one -> replace /two -> /two/details -> swipe back (broken)
 */
test.describe("Param Back Navigation (#27900)", () => {
  test("Repro A: swipe back through param routes with non-param in between", async ({
    page,
  }) => {
    await page.goto(`/param-swipe-back?${IOS_MODE}`);
    await ionPageVisible(page, "psb-start");

    await page.locator('[data-pageid="psb-start"] #go-to-alex').click();
    await page.waitForTimeout(250);
    await ionPageVisible(page, "psb-user-alex");
    await ionPageHidden(page, "psb-start");

    await page.locator('[data-pageid="psb-user-alex"] #go-to-middle').click();
    await page.waitForTimeout(250);
    await ionPageVisible(page, "psb-middle");
    await ionPageHidden(page, "psb-user-alex");

    await page.locator('[data-pageid="psb-middle"] #go-to-sean').click();
    await page.waitForTimeout(250);
    await ionPageVisible(page, "psb-user-sean");
    await ionPageHidden(page, "psb-middle");

    // 4. Swipe back → /middle
    await ionSwipeToGoBack(page, true, "ion-router-outlet#param-swipe-back");
    await ionPageVisible(page, "psb-middle");
    await ionPageDoesNotExist(page, "psb-user-sean");

    // 5. Swipe back → /user/alex
    await ionSwipeToGoBack(page, true, "ion-router-outlet#param-swipe-back");
    await ionPageVisible(page, "psb-user-alex");
    await ionPageDoesNotExist(page, "psb-middle");
  });

  test("Repro B: swipe back after replace + parameterized details route", async ({
    page,
  }) => {
    // 1. Go to /item/one
    await page.goto(`/param-swipe-back-b/item/one?${IOS_MODE}`);
    await ionPageVisible(page, "psb-item-one");

    // 2. Replace route with /item/two
    await page.locator("#replace-with-two").click();
    await page.waitForTimeout(250);
    await ionPageVisible(page, "psb-item-two");

    // 3. Go to /item/two/details
    await page.locator('[data-pageid="psb-item-two"] #go-to-details').click();
    await page.waitForTimeout(250);
    await ionPageVisible(page, "psb-item-two-details");
    await ionPageHidden(page, "psb-item-two");

    // 4. Swipe back → should return to /item/two
    await ionSwipeToGoBack(page, true, "ion-router-outlet#param-swipe-back-b");
    await ionPageVisible(page, "psb-item-two");
    await ionPageDoesNotExist(page, "psb-item-two-details");
  });
});
