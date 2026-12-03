/**
 * Port of `react-router/test/base/tests/e2e/playwright/param-swipe-back.spec.ts` (issue 27900), browser-back
 * cases. The swipe cases run in Playwright (`e2e/specs/param-swipe-back.spec.ts`).
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageDoesNotExist,
  assertIonPageHidden,
  assertIonPageVisible,
  browserBack,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { paramSwipeBack } from '../helpers/react-app/replace.gts';

module('param-swipe-back | Param Back Navigation (#27900)', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, paramSwipeBack);
  });

  // Routes: /user/:name and /middle. Navigate /user/alex -> /middle -> /user/sean -> back -> back.
  test('Repro A: browser back through param routes with non-param in between', async function (assert) {
    await visit('/param-swipe-back');
    assertIonPageVisible('psb-start');

    // 1. Navigate /user/alex
    await click('[data-pageid="psb-start"] #go-to-alex');
    assertIonPageVisible('psb-user-alex');

    // 2. Navigate /middle
    await click('[data-pageid="psb-user-alex"] #go-to-middle');
    assertIonPageVisible('psb-middle');

    // 3. Navigate /user/sean
    await click('[data-pageid="psb-middle"] #go-to-sean');
    assertIonPageVisible('psb-user-sean');

    // 4. Back → /middle
    await browserBack();
    assert.true(currentURL().includes('/param-swipe-back/middle'));
    assertIonPageVisible('psb-middle');
    assertIonPageDoesNotExist('psb-user-sean');

    // 5. Back → /user/alex (this is the step that broke in #27900)
    await browserBack();
    assert.true(currentURL().includes('/param-swipe-back/user/alex'));
    assertIonPageVisible('psb-user-alex');
    assertIonPageHidden('psb-middle');
  });

  // Routes: /item/:name and /item/:name/details. /item/one -> replace /item/two -> /item/two/details -> back.
  test('Repro B: browser back after replace + parameterized details route', async function (assert) {
    // 1. Go to /item/one
    await visit('/param-swipe-back-b/item/one');
    assertIonPageVisible('psb-item-one');

    // 2. Replace route with /item/two
    await click('#replace-with-two');
    assertIonPageVisible('psb-item-two');

    // 3. Go to /item/two/details
    await click('[data-pageid="psb-item-two"] #go-to-details');
    assertIonPageVisible('psb-item-two-details');

    // 4. Back → should return to /item/two
    await browserBack();
    assert.true(currentURL().includes('/param-swipe-back-b/item/two'));
    assertIonPageVisible('psb-item-two');
    assertIonPageDoesNotExist('psb-item-two-details');
  });
});
