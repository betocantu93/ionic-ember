/** Port of `react-router/test/base/tests/e2e/playwright/tab-lifecycle.spec.ts` (FW-6788, issue 31479). */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageVisible,
  ionTabClick,
  lifecycleLog,
  type LifecycleLog,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { tabLifecycle } from '../helpers/react-app/playwright.gts';
import { trackPeakMatchCount } from '../helpers/peak.ts';

/** The pages' `pushLifecycleEvent('home:...')` / `('settings:...')` hooks. */
const PAGES: Record<string, string> = {
  'tab-lifecycle-home': 'home',
  'tab-lifecycle-settings': 'settings',
};

function events(log: LifecycleLog): string[] {
  return log.entries
    .map((e) => e.split(':') as [string, string])
    .filter(([id]) => id in PAGES)
    .map(([id, name]) => `${PAGES[id]}:${name}`);
}

module('tab-lifecycle | Tab Lifecycle Events', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, tabLifecycle);
  });

  test('ionViewDidLeave should fire on active tab child page when navigating away from tabs', async function (assert) {
    await visit('/tab-lifecycle/home');
    assertIonPageVisible('tab-lifecycle-home');

    const log = lifecycleLog();

    await click('#go-outside');
    assertIonPageVisible('tab-lifecycle-outside');

    const list = events(log);
    assert.true(list.includes('home:ionViewWillLeave'), list.join());
    assert.true(list.includes('home:ionViewDidLeave'), list.join());
  });

  test('ionViewDidLeave should fire on active tab child page when navigating from non-default tab', async function (assert) {
    await visit('/tab-lifecycle/home');
    assertIonPageVisible('tab-lifecycle-home');

    await ionTabClick('Settings');
    assertIonPageVisible('tab-lifecycle-settings');

    const log = lifecycleLog();

    await click('#go-outside-settings');
    assertIonPageVisible('tab-lifecycle-outside');

    const list = events(log);
    assert.true(list.includes('settings:ionViewWillLeave'), list.join());
    assert.true(list.includes('settings:ionViewDidLeave'), list.join());
  });

  test('ionViewDidEnter should fire on tab child page when navigating back to tabs', async function (assert) {
    await visit('/tab-lifecycle/home');
    assertIonPageVisible('tab-lifecycle-home');

    await click('#go-outside');
    assertIonPageVisible('tab-lifecycle-outside');

    const log = lifecycleLog();

    await click('#go-back-to-tabs');
    assertIonPageVisible('tab-lifecycle-home');

    const list = events(log);
    assert.true(list.includes('home:ionViewWillEnter'), list.join());
    assert.true(list.includes('home:ionViewDidEnter'), list.join());
  });

  test('should fire enter and leave events when switching tabs', async function (assert) {
    await visit('/tab-lifecycle/home');
    assertIonPageVisible('tab-lifecycle-home');

    const log = lifecycleLog();

    await ionTabClick('Settings');
    assertIonPageVisible('tab-lifecycle-settings');

    assert.deepEqual(events(log), [
      'home:ionViewWillLeave',
      'settings:ionViewWillEnter',
      'settings:ionViewDidEnter',
      'home:ionViewDidLeave',
    ]);
  });

  test('should fire enter and leave events when switching back to a visited tab', async function (assert) {
    await visit('/tab-lifecycle/home');
    assertIonPageVisible('tab-lifecycle-home');

    await ionTabClick('Settings');
    assertIonPageVisible('tab-lifecycle-settings');

    const log = lifecycleLog();

    await ionTabClick('Home');
    assertIonPageVisible('tab-lifecycle-home');

    assert.deepEqual(events(log), [
      'settings:ionViewWillLeave',
      'home:ionViewWillEnter',
      'home:ionViewDidEnter',
      'settings:ionViewDidLeave',
    ]);
  });

  // A duplicate tab page, even briefly, fails this spec's page assertions on a strict mode violation.
  test('should not duplicate the tab page in the DOM while returning to the tabs', async function (assert) {
    await visit('/tab-lifecycle/home');
    assertIonPageVisible('tab-lifecycle-home');

    await click('#go-outside');
    assertIonPageVisible('tab-lifecycle-outside');

    const peakHomePages = trackPeakMatchCount(
      'div.ion-page[data-pageid="tab-lifecycle-home"]',
    );

    await click('#go-back-to-tabs');
    assertIonPageVisible('tab-lifecycle-home');

    assert.strictEqual(peakHomePages(), 1);
  });
});
