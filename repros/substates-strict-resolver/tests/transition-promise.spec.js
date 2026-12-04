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

/**
 * The same, through a view transition: the update callback ends on `await transition.promise`, as in RFC 1183's
 * example (`waitFor` is not in Ember, so the transition starts inside the callback; the end of the callback, which
 * is what decides the captured new state, is the same). Each page carries its own `view-transition-name`; the
 * `::view-transition-new(<name>)` pseudo-elements say which page the browser captured as the new state.
 */
test.describe('view transition ending on transition.promise', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/?resolver=builtin#/');
    await expect(page.locator('#index')).toBeVisible();
    await page.addStyleTag({ content: '#index { view-transition-name: index-page } #slow { view-transition-name: slow-page }' });
  });

  async function captured(page, to, { waitForElement }) {
    return page.evaluate(
      async ([to, waitForElement]) => {
        const router = window.__router;
        const releaseWhenAsked = async () => {
          while (!window.__releaseSlow) await new Promise((resolve) => setTimeout(resolve, 10));
          window.__releaseSlow();
          window.__releaseSlow = undefined;
        };
        const viewTransition = document.startViewTransition(async () => {
          const transition = router.transitionTo(to);
          if (to === 'slow') void releaseWhenAsked();
          await transition.promise;
          if (waitForElement) {
            while (!document.querySelector(`#${to}`)) await new Promise((resolve) => setTimeout(resolve, 0));
          }
        });
        await viewTransition.ready;
        const names = document.getAnimations().map((animation) => animation.effect?.pseudoElement);
        await viewTransition.finished;
        return names.includes(`::view-transition-new(${to}-page)`);
      },
      [to, waitForElement],
    );
  }

  test('to a route with an async model: the new page is not captured', async ({ page }) => {
    expect(await captured(page, 'slow', { waitForElement: false })).toBe(false);
  });

  test('to a route with an async model, waiting for its element: the new page is captured', async ({ page }) => {
    expect(await captured(page, 'slow', { waitForElement: true })).toBe(true);
  });

  test('to a route without a model: the new page is captured', async ({ page }) => {
    await page.evaluate(async () => {
      const transition = window.__router.transitionTo('slow');
      while (!window.__releaseSlow) await new Promise((resolve) => setTimeout(resolve, 10));
      window.__releaseSlow();
      window.__releaseSlow = undefined;
      await transition.promise;
    });
    await expect(page.locator('#slow')).toBeVisible();
    expect(await captured(page, 'index', { waitForElement: false })).toBe(true);
  });
});
