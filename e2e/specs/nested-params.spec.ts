// Ported from `IONIC/packages/react-router/test/base/tests/e2e/specs/nested-params.cy.js` (its tier-E rows in docs/TEST-PLAN.md).
/**
 * Tier E rows of `react-router/test/base/tests/e2e/specs/nested-params.cy.js` (the other rows are QUnit acceptance
 * tests). Cypress commands map to the Playwright utils: `cy.visit` → `page.goto` (Cypress ran a desktop viewport,
 * md mode), `cy.go('back')` → `page.goBack()`, `cy.window().then(...)` → `page.evaluate(...)`.
 */
import { test, expect } from "@playwright/test";
import { ionPageVisible, md } from "./utils/test-utils.ts";

test.describe("Nested Params", () => {
  test("/nested-params > Navigate to user then back > No visual overlap during transition", async ({
    page,
  }) => {
    await page.goto(md("/nested-params"));
    await ionPageVisible(page, "nested-params-landing");

    // Navigate to user 99
    await page.locator("#go-to-user-99").click();
    await expect(
      page.locator('[data-testid="user-layout-param"]'),
    ).toContainText("Layout sees user: 99");

    // Install an overlap detector that runs every animation frame.
    // It checks whether the landing page and user page IonPage elements are
    // simultaneously visible — which is the root cause of the overlap bug.
    // We check the IonPage elements directly (not descendants) because CSS
    // display is not inherited — a child's computed display can be 'block'
    // even when a parent has display:none.
    await page.evaluate(() => {
      const win = window as any;
      win.__overlapDetected = false;
      const check = () => {
        const landing = win.document.querySelector(
          '[data-pageid="nested-params-landing"]',
        );
        const userPage = win.document.querySelector(
          '[data-pageid^="nested-params-user-"]',
        );
        if (landing && userPage) {
          const landingStyle = win.getComputedStyle(landing);
          const userStyle = win.getComputedStyle(userPage);
          const landingVisible =
            landingStyle.display !== "none" &&
            landingStyle.visibility !== "hidden" &&
            landingStyle.opacity !== "0";
          const userVisible =
            userStyle.display !== "none" &&
            userStyle.visibility !== "hidden" &&
            userStyle.opacity !== "0";
          if (landingVisible && userVisible) {
            win.__overlapDetected = true;
          }
        }
        if (!win.__overlapCheckDone) {
          requestAnimationFrame(check);
        }
      };
      requestAnimationFrame(check);
    });

    // Go back to landing
    await page.goBack();
    await ionPageVisible(page, "nested-params-landing");
    await expect(page.locator('[data-testid="user-layout-param"]')).toHaveCount(
      0,
    );

    // Stop the observer and verify no overlap was detected
    const overlapDetected = await page.evaluate(() => {
      const win = window as any;
      win.__overlapCheckDone = true;
      return win.__overlapDetected;
    });
    expect(overlapDetected).toBe(false);
  });

  test("/nested-params > Sibling route transitions (details <-> settings) > No visual overlap", async ({
    page,
  }) => {
    // Start directly on the details page
    await page.goto(md("/nested-params/user/99/details"));
    await expect(
      page.locator('[data-testid="user-details-param"]'),
    ).toContainText("Details view user: 99");

    // Install overlap detector that checks whether details and settings IonPage
    // elements are simultaneously visible inside the nested outlet.
    await page.evaluate(() => {
      const win = window as any;
      win.__siblingOverlapDetected = false;
      const check = () => {
        const details = win.document.querySelector(
          '[data-pageid="nested-params-details"]',
        );
        const settings = win.document.querySelector(
          '[data-pageid="nested-params-settings"]',
        );
        if (details && settings) {
          const detailsStyle = win.getComputedStyle(details);
          const settingsStyle = win.getComputedStyle(settings);
          const detailsVisible =
            detailsStyle.display !== "none" &&
            detailsStyle.visibility !== "hidden" &&
            detailsStyle.opacity !== "0";
          const settingsVisible =
            settingsStyle.display !== "none" &&
            settingsStyle.visibility !== "hidden" &&
            settingsStyle.opacity !== "0";
          if (detailsVisible && settingsVisible) {
            win.__siblingOverlapDetected = true;
          }
        }
        if (!win.__siblingOverlapCheckDone) {
          requestAnimationFrame(check);
        }
      };
      requestAnimationFrame(check);
    });

    // Navigate details -> settings
    await page.locator("#go-to-settings").click();
    await expect(
      page.locator('[data-testid="user-settings-param"]'),
    ).toContainText("Settings view user: 99");

    // Navigate settings -> details
    await page
      .locator("ion-button", { hasText: "Back to Details" })
      .first()
      .click();
    await expect(
      page.locator('[data-testid="user-details-param"]'),
    ).toContainText("Details view user: 99");

    // Stop the observer and verify no overlap was detected in either direction
    const overlapDetected = await page.evaluate(() => {
      const win = window as any;
      win.__siblingOverlapCheckDone = true;
      return win.__siblingOverlapDetected;
    });
    expect(overlapDetected).toBe(false);
  });

  test("/nested-params > Sibling route transitions > No nested scrollbars during transition", async ({
    page,
  }) => {
    // Start directly on the details page
    await page.goto(md("/nested-params/user/99/details"));
    await expect(
      page.locator('[data-testid="user-details-param"]'),
    ).toContainText("Details view user: 99");

    // Install a detector that checks for multiple visible ion-content elements
    // inside the nested outlet. Multiple visible ion-content elements cause
    // nested scrollbars during transitions.
    await page.evaluate(() => {
      const win = window as any;
      win.__nestedScrollbarsDetected = false;
      const check = () => {
        const outlet = win.document.querySelector("#nested-params-user-outlet");
        if (outlet) {
          const contents = outlet.querySelectorAll("ion-content");
          let visibleCount = 0;
          contents.forEach((content: Element) => {
            // Check the parent IonPage element's visibility
            const page = content.closest(".ion-page");
            if (page) {
              const style = win.getComputedStyle(page);
              if (
                style.display !== "none" &&
                style.visibility !== "hidden" &&
                style.opacity !== "0"
              ) {
                visibleCount++;
              }
            }
          });
          if (visibleCount > 1) {
            win.__nestedScrollbarsDetected = true;
          }
        }
        if (!win.__nestedScrollbarsCheckDone) {
          requestAnimationFrame(check);
        }
      };
      requestAnimationFrame(check);
    });

    // Navigate details -> settings
    await page.locator("#go-to-settings").click();
    await expect(
      page.locator('[data-testid="user-settings-param"]'),
    ).toContainText("Settings view user: 99");

    // Navigate settings -> details
    await page
      .locator("ion-button", { hasText: "Back to Details" })
      .first()
      .click();
    await expect(
      page.locator('[data-testid="user-details-param"]'),
    ).toContainText("Details view user: 99");

    // Stop the observer and verify no nested scrollbars were detected
    const nestedScrollbarsDetected = await page.evaluate(() => {
      const win = window as any;
      win.__nestedScrollbarsCheckDone = true;
      return win.__nestedScrollbarsDetected;
    });
    expect(nestedScrollbarsDetected).toBe(false);
  });
});
