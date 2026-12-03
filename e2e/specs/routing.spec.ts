// Ported from `IONIC/packages/react-router/test/base/tests/e2e/specs/routing.cy.js` (its tier-E rows in docs/TEST-PLAN.md).
/**
 * Tier E rows of `react-router/test/base/tests/e2e/specs/routing.cy.js` (the other rows are QUnit acceptance tests).
 * `cy.window().then(...)` → `page.evaluate(...)`. `cy.contains(selector, text).click()` clicks the visible match:
 * Cypress's desktop viewport shows the split pane's menu, which has its own "Other Page" item; at this viewport the
 * menu is closed, and Cypress would refuse to click a hidden element.
 */
import { test, expect } from "@playwright/test";
import { ionPageVisible } from "./utils/test-utils.ts";

/** Records whether `ion-page-hidden` is ever added to the page, like the Cypress test's observer. */
async function observePageHidden(
  page: import("@playwright/test").Page,
  pageId: string,
): Promise<void> {
  await page.evaluate((id) => {
    const win = window as any;
    const tabPage = document.querySelector(`[data-pageid="${id}"]`)!;
    win.__ionPageHiddenApplied = false;
    const observer = new MutationObserver((mutations) => {
      for (const mutation of mutations) {
        if (
          (mutation.target as HTMLElement).classList &&
          (mutation.target as HTMLElement).classList.contains("ion-page-hidden")
        ) {
          win.__ionPageHiddenApplied = true;
        }
      }
    });
    observer.observe(tabPage, { attributes: true, attributeFilter: ["class"] });
    win.__tabPageObserver = observer;
  }, pageId);
}

async function pageHiddenWasApplied(
  page: import("@playwright/test").Page,
): Promise<boolean> {
  return page.evaluate(() => {
    const win = window as any;
    win.__tabPageObserver.disconnect();
    return win.__ionPageHiddenApplied;
  });
}

test.describe("Routing", () => {
  test("Tab 3 > Other Page, tab page should not flash blank during transition", async ({
    page,
  }) => {
    // Verifies fix for https://github.com/ionic-team/ionic-framework/issues/25477
    // Tests that navigating from a tab page to a non-tab page does not cause
    // the tab page content to vanish before the transition animation completes.
    // Bug: handleOutOfScopeOutlet immediately applied ion-page-hidden (display: none)
    // to tab views, causing the leaving page to flash blank during the forward transition.
    await page.goto("/routing/tabs/tab3?ionic:mode=ios");
    await ionPageVisible(page, "tab3-page");

    // Set up a MutationObserver BEFORE navigating to detect if ion-page-hidden
    // (display: none) is ever applied to the tab page during the transition.
    await observePageHidden(page, "tab3-page");

    // Navigate to non-tab page
    await page
      .locator("ion-button")
      .filter({ hasText: "Go to Other Page", visible: true })
      .first()
      .click();
    await ionPageVisible(page, "other-page");

    // Verify ion-page-hidden was never applied during the transition
    expect(await pageHiddenWasApplied(page)).toBe(false);
  });

  test("Home > Other Page, tab page should not flash blank during transition", async ({
    page,
  }) => {
    // Verifies fix for https://github.com/ionic-team/ionic-framework/issues/25477
    // Same test as above but from the Home tab using routerLink navigation
    await page.goto("/routing/tabs/home?ionic:mode=ios");
    await ionPageVisible(page, "home-page");

    await observePageHidden(page, "home-page");

    await page
      .locator("ion-item")
      .filter({ hasText: "Other Page", visible: true })
      .first()
      .click();
    await ionPageVisible(page, "other-page");

    expect(await pageHiddenWasApplied(page)).toBe(false);
  });
});
