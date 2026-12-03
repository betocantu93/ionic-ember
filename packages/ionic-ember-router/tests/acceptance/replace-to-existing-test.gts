/** Port of `react-router/test/base/tests/e2e/playwright/replace-to-existing.spec.ts` (issue 30086). */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageDoesNotExist,
  assertIonPageVisible,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { replaceAction } from '../helpers/react-app/small.gts';

module('replace-to-existing | Replace to Existing Page', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, replaceAction);
  });

  // Route sequence: /page1 --(push)--> /page2 --(replace)--> /page3. From /page3, replace back to /page1.
  test('replace navigate to a page already in location history should succeed', async function (assert) {
    await visit('/replace-action/page1');
    assertIonPageVisible('page1');

    // 1. Push to page2
    await click('#go-to-page2');
    assertIonPageVisible('page2');

    // 2. Replace page2 with page3
    await click('#go-to-page3');
    assertIonPageVisible('page3');
    assertIonPageDoesNotExist('page2');

    // 3. Replace page3 back to page1 — destination matches the previous() entry, which was the bug trigger.
    await click('#replace-to-page1');
    assertIonPageVisible('page1');
    assert.true(/\/replace-action\/page1/.test(currentURL()));
    assertIonPageDoesNotExist('page3');
  });
});
