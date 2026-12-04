import { test, expect } from '@playwright/test';

/**
 * Same app, same route files, three resolvers. The only thing that changes whether Ember builds `slow_loading` and
 * `broken_error` is `resolver.moduleBasedResolver` (`EmberRouter#_hasModuleBasedResolver`, read by `_buildDSL`).
 *
 * The `events` assertions record what the router service shows of a substate (see README, "What an app can see").
 */
const variants = [
  { resolver: 'strict', substates: false },
  { resolver: 'classic', substates: true },
  { resolver: 'strict-flagged', substates: true },
  { resolver: 'builtin', substates: true },
];

const events = (page) => page.evaluate(() => window.__routerEvents.map(({ event, to, isIntermediate }) => ({ event, to, isIntermediate })));
const currentRouteName = (page) => page.evaluate(() => window.__router.currentRouteName);

for (const { resolver, substates } of variants) {
  test.describe(`resolver=${resolver}`, () => {
    test.beforeEach(async ({ page }) => {
      await page.goto(`/?resolver=${resolver}#/`);
      await expect(page.locator('#index')).toBeVisible();
      await page.evaluate(() => (window.__routerEvents.length = 0));
    });

    test(`loading substate ${substates ? 'renders' : 'is missing'}`, async ({ page }) => {
      await page.click('#to-slow');
      await page.waitForFunction(() => typeof window.__releaseSlow === 'function');
      await page.waitForTimeout(300); // let a render happen while the model is pending

      if (substates) {
        await expect(page.locator('#slow-loading')).toBeVisible();
        expect(await currentRouteName(page)).toBe('slow_loading');
        // Entering the substate: a routeWillChange marked intermediate, and no routeDidChange for it.
        expect(await events(page)).toEqual([
          { event: 'routeWillChange', to: 'slow', isIntermediate: false },
          { event: 'routeWillChange', to: 'slow_loading', isIntermediate: true },
        ]);
      } else {
        await expect(page.locator('#slow-loading')).toHaveCount(0);
        await expect(page.locator('#index')).toBeVisible();
        expect(await currentRouteName(page)).toBe('index');
        expect(await events(page)).toEqual([{ event: 'routeWillChange', to: 'slow', isIntermediate: false }]);
      }

      await page.evaluate(() => window.__releaseSlow());
      await expect(page.locator('#slow')).toHaveText('slow model loaded');
      await expect(page.locator('#slow-loading')).toHaveCount(0);
      expect((await events(page)).at(-1)).toEqual({ event: 'routeDidChange', to: 'slow', isIntermediate: false });
    });

    test(`error substate ${substates ? 'renders' : 'is missing'}`, async ({ page }) => {
      const uncaught = [];
      page.on('pageerror', (e) => uncaught.push(e.message));

      await page.click('#to-broken');
      await page.waitForTimeout(300);

      if (substates) {
        await expect(page.locator('#broken-error')).toHaveText('broken-error substate: broken model failed');
        expect(await currentRouteName(page)).toBe('broken_error');
        // The transition to `broken` failed, yet routeDidChange reports `to: broken` while the app shows `broken_error`.
        expect(await events(page)).toEqual([
          { event: 'routeWillChange', to: 'broken', isIntermediate: false },
          { event: 'routeWillChange', to: 'broken_error', isIntermediate: true },
          { event: 'routeDidChange', to: 'broken', isIntermediate: false },
        ]);
        expect(uncaught).toEqual([]);
      } else {
        await expect(page.locator('#broken-error')).toHaveCount(0);
        await expect(page.locator('#index')).toBeVisible();
        expect(await currentRouteName(page)).toBe('index');
        // Nothing handles the rejection: it reaches the page as an uncaught error.
        expect(uncaught).toEqual(['broken model failed']);
      }
    });
  });
}
