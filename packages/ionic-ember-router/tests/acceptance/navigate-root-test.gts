/** Port of `react-router/test/base/tests/e2e/playwright/navigate-root.spec.ts`. */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageDoesNotExist,
  assertIonPageVisible,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { navigateRoot } from '../helpers/react-app/playwright.gts';

module('navigate-root | Navigate Root', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, navigateRoot);
  });

  test('clears navigation stack and unmounts previous views', async function (assert) {
    await visit('/navigate-root/page-a');
    assertIonPageVisible('navigate-root-page-a');
    assert.dom('#page-a-can-go-back').hasText('no');

    // 1. Push to page B, then page C to build up history
    await click('#go-to-page-b');
    assertIonPageVisible('navigate-root-page-b');

    await click('#go-to-page-c');
    assertIonPageVisible('navigate-root-page-c');
    assert.dom('#page-c-can-go-back').hasText('yes');

    // 2. Navigate root — should clear stack and unmount previous views
    await click('#navigate-root-to-page-a');
    assertIonPageVisible('navigate-root-page-a');
    assert.true(/\/navigate-root\/page-a/.test(currentURL()));
    assertIonPageDoesNotExist('navigate-root-page-b');
    assertIonPageDoesNotExist('navigate-root-page-c');
    assert.dom('#page-a-can-go-back').hasText('no');
  });
});
