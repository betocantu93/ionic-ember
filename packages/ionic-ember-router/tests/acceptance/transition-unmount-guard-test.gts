/**
 * Port of `react-router/test/base/tests/e2e/specs/transition-unmount-guard.cy.js`, rows 2-3 (row 1 is tier E).
 * `win.history.go(-n)` goes through the router's history adapter while the tab switches are still animating.
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import {
  visit,
  click,
  currentURL,
  settled,
  waitUntil,
} from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageHidden,
  assertIonPageVisible,
  ionRouterService,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { tabs } from '../helpers/react-app/tabs.gts';

/**
 * Clicks and waits for the URL only, not for the page transition: React Router pushes the URL synchronously in the
 * click, so Cypress's next command runs with the URL changed and the tab switch in flight.
 */
async function clickNow(selector: string, url: string): Promise<void> {
  void click(selector);
  await waitUntil(() => currentURL() === url);
}

module('transition-unmount-guard | Transition Unmount Guard', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, tabs);
  });

  test('should recover cleanly after unmount during transition and re-navigate to tabs', async function () {
    await visit('/');
    assertIonPageVisible('home');

    await click('#go-to-tabs');
    assertIonPageVisible('tab1');
    await clickNow('ion-tab-button#tab-button-tab2', '/tabs/tab2');
    ionRouterService().history.go(-2);
    await settled();
    assertIonPageVisible('home');

    await click('#go-to-tabs');
    assertIonPageVisible('tab1');

    await click('ion-tab-button#tab-button-tab2');
    assertIonPageVisible('tab2');
    assertIonPageHidden('tab1');

    await click('ion-tab-button#tab-button-tab1');
    assertIonPageVisible('tab1');
    assertIonPageHidden('tab2');
  });

  test('should handle rapid repeated tab switches followed by unmount', async function () {
    await visit('/');
    assertIonPageVisible('home');
    await click('#go-to-tabs');
    assertIonPageVisible('tab1');

    await clickNow('ion-tab-button#tab-button-tab2', '/tabs/tab2');
    await clickNow('ion-tab-button#tab-button-tab1', '/tabs/tab1');
    await clickNow('ion-tab-button#tab-button-tab2', '/tabs/tab2');

    ionRouterService().history.go(-4);
    await settled();
    assertIonPageVisible('home');

    await click('#go-to-tabs');
    assertIonPageVisible('tab1');
  });
});
