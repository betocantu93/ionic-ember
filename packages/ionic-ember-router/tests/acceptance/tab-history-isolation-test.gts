/** Port of `react-router/test/base/tests/e2e/specs/tab-history-isolation.cy.js`. */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageHidden,
  assertIonPageVisible,
  browserBack,
  browserForward,
  ionBackClick,
  ionTabClick,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { tabHistoryIsolation } from '../helpers/react-app/misc.gts';

/** `cy.get('div.ion-page[data-pageid=...]').find('ion-back-button').click({ force: true })`. */
function forceBack(pageId: string): Promise<void> {
  return click(`div.ion-page[data-pageid="${pageId}"] ion-back-button`);
}

module('tab-history-isolation | Tab History Isolation', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(async function (this: TestContext) {
    setupApp(this, tabHistoryIsolation);
    await visit('/tab-history-isolation/a');
    assertIonPageVisible('tab-a');
  });

  test('should NOT navigate back to previous tab when using back button after tab bar switch', async function (assert) {
    await ionTabClick('Tab B');
    assertIonPageHidden('tab-a');
    assertIonPageVisible('tab-b');

    await forceBack('tab-b');
    assertIonPageVisible('tab-b');
    assertIonPageHidden('tab-a');
    assert.true(currentURL().includes('/tab-history-isolation/b'));
  });

  test('should NOT allow back navigation through multiple tab switches', async function (assert) {
    await ionTabClick('Tab B');
    assertIonPageHidden('tab-a');
    assertIonPageVisible('tab-b');

    await ionTabClick('Tab C');
    assertIonPageHidden('tab-b');
    assertIonPageVisible('tab-c');

    await forceBack('tab-c');
    assertIonPageVisible('tab-c');
    assert.true(currentURL().includes('/tab-history-isolation/c'));
  });

  test('should navigate back within the same tab when using back button', async function (assert) {
    await click('#go-to-a-details');
    assertIonPageHidden('tab-a');
    assertIonPageVisible('tab-a-details');

    await ionBackClick('tab-a-details');
    assertIonPageHidden('tab-a-details');
    assertIonPageVisible('tab-a');
    assert.true(currentURL().includes('/tab-history-isolation/a'));
    assert.false(currentURL().includes('/details'));
  });

  test('should only navigate back within current tab after switching tabs and navigating', async function (assert) {
    await ionTabClick('Tab B');
    assertIonPageHidden('tab-a');
    assertIonPageVisible('tab-b');

    await click('#go-to-b-details');
    assertIonPageHidden('tab-b');
    assertIonPageVisible('tab-b-details');

    await ionBackClick('tab-b-details');
    assertIonPageHidden('tab-b-details');
    assertIonPageVisible('tab-b');
    assert.true(currentURL().includes('/tab-history-isolation/b'));
    assert.false(currentURL().includes('/details'));

    await forceBack('tab-b');
    assertIonPageVisible('tab-b');
    assert.true(currentURL().includes('/tab-history-isolation/b'));
  });

  test('should preserve tab history when switching away and back', async function () {
    await click('#go-to-a-details');
    assertIonPageHidden('tab-a');
    assertIonPageVisible('tab-a-details');

    await ionTabClick('Tab B');
    assertIonPageHidden('tab-a-details');
    assertIonPageVisible('tab-b');

    await ionTabClick('Tab A');
    assertIonPageHidden('tab-b');
    assertIonPageVisible('tab-a-details');

    await ionBackClick('tab-a-details');
    assertIonPageHidden('tab-a-details');
    assertIonPageVisible('tab-a');
  });

  test('should have no back navigation when first visiting a tab', async function (assert) {
    await forceBack('tab-a');
    assertIonPageVisible('tab-a');
    assert.true(currentURL().includes('/tab-history-isolation/a'));
  });

  test('should preserve tab context through browser back from detail page within a tab', async function (assert) {
    await click('#go-to-a-details');
    assertIonPageHidden('tab-a');
    assertIonPageVisible('tab-a-details');

    await browserBack();
    assertIonPageVisible('tab-a');
    assert.true(currentURL().includes('/tab-history-isolation/a'));
    assert.false(currentURL().includes('/details'));
  });

  test('should handle browser forward after browser back within a tab', async function (assert) {
    await click('#go-to-a-details');
    assertIonPageHidden('tab-a');
    assertIonPageVisible('tab-a-details');

    await browserBack();
    assertIonPageVisible('tab-a');
    assert.false(currentURL().includes('/details'));

    await browserForward();
    assertIonPageVisible('tab-a-details');
    assert.true(currentURL().includes('/tab-history-isolation/a/details'));
  });

  test('should preserve per-tab history when using browser back after navigating within a tab and switching tabs', async function (assert) {
    await click('#go-to-a-details');
    assertIonPageHidden('tab-a');
    assertIonPageVisible('tab-a-details');

    await ionTabClick('Tab B');
    assertIonPageHidden('tab-a-details');
    assertIonPageVisible('tab-b');

    await click('#go-to-b-details');
    assertIonPageHidden('tab-b');
    assertIonPageVisible('tab-b-details');

    await browserBack();
    assertIonPageVisible('tab-b');
    assert.true(currentURL().includes('/tab-history-isolation/b'));
    assert.false(currentURL().includes('/details'));

    await ionTabClick('Tab A');
    assertIonPageHidden('tab-b');
    assertIonPageVisible('tab-a-details');
    assert.true(currentURL().includes('/tab-history-isolation/a/details'));
  });
});
