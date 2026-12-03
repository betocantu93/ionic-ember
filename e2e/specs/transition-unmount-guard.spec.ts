// Ported from `IONIC/packages/react-router/test/base/tests/e2e/specs/transition-unmount-guard.cy.js` (its tier-E rows in docs/TEST-PLAN.md).
/**
 * Tier E row of `react-router/test/base/tests/e2e/specs/transition-unmount-guard.cy.js` (the other rows are QUnit
 * acceptance tests). Cypress ran a desktop viewport, so md mode; `cy.window().then((win) => win.history.go(-2))` →
 * `page.evaluate`.
 */
import { test } from "@playwright/test";
import { ionPageVisible, md } from "./utils/test-utils.ts";

test.describe("Transition Unmount Guard", () => {
  /**
   * Tests that rapid navigation away from a tabs view during a non-animated
   * tab switch transition does not cause errors or stale state.
   */
  test("should handle unmount during non-animated tab switch without errors", async ({
    page,
  }) => {
    const errors: Error[] = [];
    // Cypress fails a test on an uncaught exception in the page.
    page.on("pageerror", (error) => errors.push(error));

    // Navigate to tabs from home (pushes /tabs/tab1 onto history)
    await page.goto(md("/"));
    await ionPageVisible(page, "home");
    await page.locator("#go-to-tabs").click();
    await ionPageVisible(page, "tab1");

    // Start a tab switch (non-animated transition) and immediately go back to home.
    // History: /, /tabs/tab1, /tabs/tab2 — go(-2) jumps back to /
    // This unmounts the tabs StackManager while the tab switch transition is in flight.
    await page.locator("ion-tab-button#tab-button-tab2").click();
    await page.evaluate(() => window.history.go(-2));

    // Home page should be visible and functional after the rapid unmount
    await ionPageVisible(page, "home");
    test.expect(errors).toEqual([]);
  });
});
