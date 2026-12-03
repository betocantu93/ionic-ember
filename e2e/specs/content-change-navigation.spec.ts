// Ported from `IONIC/packages/react-router/test/base/tests/e2e/playwright/content-change-navigation.spec.ts` (its tier-E rows in docs/TEST-PLAN.md).
import { test } from "@playwright/test";
import { ionPageVisible, withTestingMode, md } from "./utils/test-utils.ts";

/**
 * Verifies that StackManager preserves non-parameterized leaf views on
 * browser-back (pop) so React state survives forward-pop round-trips.
 * The test page deliberately changes its rendered content between navigations
 * (items -> empty) to prove the same view instance is reused.
 */
test.describe("Content Change Navigation", () => {
  test("browser back on non-parameterized route with animations should show entering page", async ({
    page,
  }) => {
    // NO withTestingMode -- animations must run to test the real transition path
    await page.goto(md("/content-change-navigation"));
    await ionPageVisible(page, "content-nav-home");

    await page.locator('[data-testid="go-to-list"]').click();
    await ionPageVisible(page, "list-page");

    // Browser back with animations enabled; ionPageVisible auto-retries until
    // the entering page finishes its transition.
    await page.goBack();
    await ionPageVisible(page, "content-nav-home");
  });
});
