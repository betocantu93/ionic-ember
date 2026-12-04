import { test, expect } from '@playwright/test';

/**
 * Not about substates: what `transition.promise` means for the DOM, for emberjs/rfcs#1183 (`Transition.waitFor`). Its
 * example resolves a view transition's update callback with `await transition.promise`, as "the new page is in
 * place". It is not: when the promise settles, and at `routeDidChange`, the destination's element is not in the DOM
 * yet. It is there by the next animation frame. Same on 7.4.2 and 7.5.0-beta.4.
 */
async function observe(page, start, selector, release) {
  await page.evaluate((sel) => {
    const router = window.__router;
    const seen = (window.__seen = []);
    const inDom = () => Boolean(document.querySelector(sel));
    let watching = false;
    const willChange = (transition) => {
      if (transition.isIntermediate || watching) return;
      watching = true;
      (async () => {
        await transition.promise;
        seen.push(['await transition.promise', inDom()]);
      })();
    };
    const didChange = () => {
      seen.push(['routeDidChange', inDom()]);
      router.off('routeWillChange', willChange);
      router.off('routeDidChange', didChange);
      requestAnimationFrame(() => seen.push(['next animation frame', inDom()]));
    };
    router.on('routeWillChange', willChange);
    router.on('routeDidChange', didChange);
  }, selector);
  await page.evaluate(start);
  if (release) {
    await page.waitForFunction(() => typeof window.__releaseSlow === 'function');
    await page.evaluate(release);
  }
  await page.waitForFunction(() => window.__seen.length === 3);
  return Object.fromEntries(await page.evaluate(() => window.__seen));
}

const notYet = {
  routeDidChange: false,
  'await transition.promise': false,
  'next animation frame': true,
};

test.describe('transition.promise and the DOM', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/?resolver=builtin#/');
    await expect(page.locator('#index')).toBeVisible();
  });

  test('a route with an async model is not rendered when transition.promise resolves', async ({ page }) => {
    const seen = await observe(
      page,
      () => void window.__router.transitionTo('slow'),
      '#slow',
      () => window.__releaseSlow(),
    );
    expect(seen).toEqual(notYet);
  });

  test('a route without a model is not rendered when transition.promise resolves', async ({ page }) => {
    await page.evaluate(() => void window.__router.transitionTo('broken').catch(() => {}));
    await expect(page.locator('#broken-error')).toBeVisible();
    const seen = await observe(page, () => void window.__router.transitionTo('index'), '#index');
    expect(seen).toEqual(notYet);
  });
});
