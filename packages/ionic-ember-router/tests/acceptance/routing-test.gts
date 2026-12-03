/**
 * Port of `react-router/test/base/tests/e2e/specs/routing.cy.js` (and the same scenarios in
 * `playwright/routing.spec.ts`). Pages: `react-router/test/base/src/pages/routing/*`.
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, currentURL, fillIn } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageVisible,
  assertIonPageHidden,
  assertIonPageDoesNotExist,
  browserBack,
  browserForward,
  ionNav,
  ionTabClick,
  ionBackClick,
  ionMenuClick,
  ionMenuNav,
  ionRouterService,
} from '#src/test-support.ts';
import type { MemoryHistoryAdapter } from '#src/history/memory.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { routing } from '../helpers/react-app/routing.gts';

const detailsInput = (pageId: string) =>
  `div.ion-page[data-pageid=${pageId}] [data-testid="details-input"]`;

module('routing | Routing Tests', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, routing);
  });

  test('/ > Details 1, the details screen should appear', async function (assert) {
    await visit('/routing');
    assertIonPageVisible('home-page');
    await ionNav('ion-item', 'Details 1');
    assert
      .dom('[data-pageid=home-details-page-1] ion-label')
      .containsText('Details 1');
  });

  test('/ > Details 1 > Back, should go back to home', async function (assert) {
    await visit('/routing');
    await ionNav('ion-item', 'Details 1');
    assert
      .dom('[data-pageid=home-details-page-1] ion-label')
      .containsText('Details 1');
    await ionBackClick('home-details-page-1');
    assert.dom('[data-pageid=home-page] ion-title').containsText('Home');
    assertIonPageVisible('home-page');
  });

  test('/ > Details 1 > Settings Tab > Home Tab, should go back to details 1 on home tab', async function () {
    await visit('/routing');
    await ionNav('ion-item', 'Details 1');
    assertIonPageVisible('home-details-page-1');
    await ionTabClick('Settings');
    assertIonPageVisible('settings-page');
    await ionTabClick('Home');
    assertIonPageVisible('home-details-page-1');
  });

  test('/ > Details 1 > Settings Tab > Home Tab > Home Tab, should go back to home', async function (assert) {
    await visit('/routing');
    await ionNav('ion-item', 'Details 1');
    assert
      .dom('[data-pageid=home-details-page-1] ion-label')
      .containsText('Details 1');
    await ionTabClick('Settings');
    assertIonPageVisible('settings-page');
    await ionTabClick('Home');
    assertIonPageVisible('home-details-page-1');
    await ionTabClick('Home');
    assertIonPageVisible('home-page');
  });

  test('When going directly to /tabs, it should load home page', async function () {
    await visit('/routing/tabs');
    assertIonPageVisible('home-page');
  });

  test('When going directly to /tabs/home, it should load home page', async function () {
    await visit('/routing/tabs/home');
    assertIonPageVisible('home-page');
  });

  test('When going directly to /tabs/settings, it should load settings page', async function () {
    await visit('/routing/tabs/settings');
    assertIonPageVisible('settings-page');
  });

  test('Home Details 1 > Settings Tab > Home Tab, details 1 page should still be active', async function () {
    await visit('/routing/tabs/home/details/1');
    await ionTabClick('Settings');
    assertIonPageVisible('settings-page');
    await ionTabClick('Home');
    assertIonPageVisible('home-details-page-1');
  });

  test('/ > Home Details 1+2+3 > Settings Tab > Setting Details 1+2+3 > Home Tab > Back * 3 > Settings Tab > Back * 3, should be at settings page', async function (assert) {
    // This was a bug when loading the root of the app and not going directly to the home tab
    await visit('/routing/');
    await ionNav('ion-item', 'Details 1');
    await ionNav('ion-button', 'Go to Details 2');
    await ionNav('ion-button', 'Go to Details 3');
    assert
      .dom('[data-pageid=home-details-page-3] ion-label')
      .containsText('Details 3');
    await ionTabClick('Settings');
    await ionNav('ion-item', 'Settings Details 1');
    await ionNav('ion-button', 'Go to Settings Details 2');
    await ionNav('ion-button', 'Go to Settings Details 3');
    assert
      .dom('[data-pageid=settings-details-page-3] ion-label')
      .containsText('Details 3');
    await ionTabClick('Home');
    assert
      .dom('[data-pageid=home-details-page-3] ion-label')
      .containsText('Details 3');
    await ionBackClick('home-details-page-3');
    assert
      .dom('[data-pageid=home-details-page-2] ion-label')
      .containsText('Details 2');
    await ionBackClick('home-details-page-2');
    assert
      .dom('[data-pageid=home-details-page-1] ion-label')
      .containsText('Details 1');
    await ionBackClick('home-details-page-1');
    assertIonPageVisible('home-page');
  });

  test('/ > Details 1 with Query Param > Details 2 > Back,  Query param should show on screen', async function (assert) {
    await visit('/routing/');
    await ionNav('ion-item', 'Details 1 with Query Params');
    assert
      .dom('[data-pageid=home-details-page-1] [data-testid=query-label]')
      .containsText('Query Params: ');
    await ionNav('ion-button', 'Go to Details 2');
    assert
      .dom('[data-pageid=home-details-page-2] ion-label')
      .containsText('Details 2');
    await ionBackClick('home-details-page-2');
    assert
      .dom('[data-pageid=home-details-page-1] [data-testid=query-label]')
      .containsText('Query Params: ');
  });

  test('/ > Details 1 with Query Param > Settings Tab > Home Tab > Query param should show on screen', async function (assert) {
    await visit('/routing/');
    await ionNav('ion-item', 'Details 1 with Query Params');
    assert
      .dom('[data-pageid=home-details-page-1] [data-testid=query-label]')
      .containsText('Query Params: ');
    await ionTabClick('Settings');
    assertIonPageVisible('settings-page');
    await ionTabClick('Home');
    assert
      .dom('[data-pageid=home-details-page-1] [data-testid=query-label]')
      .containsText('Query Params: ');
    assert.strictEqual(
      currentURL(),
      '/routing/tabs/home/details/1?hello=there',
    );
  });

  test('Home Details 1 > Home Tab > Details 1 > Home Tab, should be on home page', async function () {
    // Tests a bug when landing directly on a page thats not the originalHref and going back to home
    await visit('/routing/tabs/home/details/1');
    await ionTabClick('Home');
    assertIonPageVisible('home-page');
    await ionNav('ion-item', 'Details 1');
    assertIonPageVisible('home-details-page-1');
    await ionTabClick('Home');
    assertIonPageVisible('home-page');
  });

  test('Home > Session Details Link > Session Details 2 > Back > Back, should be at home page', async function () {
    await visit('/routing/tabs/home');
    await ionNav('a', 'Go to details 1 on settings');
    assertIonPageVisible('settings-details-page-1');
    await ionNav('ion-button', 'Go to Settings Details 2');
    assertIonPageVisible('settings-details-page-2');
    await ionBackClick('settings-details-page-2');
    assertIonPageVisible('settings-details-page-1');
    await ionBackClick('settings-details-page-1');
    assertIonPageVisible('home-page');
  });

  test('Tab 3 > Other Page > Back, should be back on Tab 3', async function () {
    // Tests transferring from one outlet to another and back again with animation
    await visit('/routing/tabs/tab3');
    await ionNav('ion-button', 'Go to Other Page');
    assertIonPageVisible('other-page');
    await ionBackClick('other-page');
    assertIonPageVisible('tab3-page');
  });

  test('/ > Menu > Favorites > Menu > Tabs, should be back on Home', async function () {
    // Tests transferring from one outlet to another and back again via menu
    await visit('/routing');
    assertIonPageVisible('home-page');
    await ionMenuClick();
    await ionMenuNav('Favorites');
    assertIonPageVisible('favorites-page');
    await ionMenuClick();
    await ionMenuNav('Tabs');
    assertIonPageVisible('home-page');
  });

  test('/ > Session Details > Details 2 > Details 3 > Browser Back * 3, should be back on home', async function () {
    await visit('/routing/');
    await ionNav('ion-item', 'Details 1');
    assertIonPageVisible('home-details-page-1');
    await ionNav('ion-button', 'Go to Details 2');
    assertIonPageVisible('home-details-page-2');
    await ionNav('ion-button', 'Go to Details 3');
    assertIonPageVisible('home-details-page-3');
    await browserBack();
    assertIonPageVisible('home-details-page-2');
    await browserBack();
    assertIonPageVisible('home-details-page-1');
    await browserBack();
    assertIonPageVisible('home-page');
  });

  test('/ > Details 1 > Details 2 > Details 3 > Settings Tab > Home Tab > Browser Back, should be back on home', async function (assert) {
    await visit('/routing/');
    await ionNav('ion-item', 'Details 1');
    assertIonPageVisible('home-details-page-1');
    await ionNav('ion-button', 'Go to Details 2');
    assertIonPageVisible('home-details-page-2');
    await ionNav('ion-button', 'Go to Details 3');
    assertIonPageVisible('home-details-page-3');
    await ionTabClick('Settings');
    assertIonPageVisible('settings-page');
    await ionTabClick('Home');
    assertIonPageVisible('home-details-page-3');
    await browserBack();
    assertIonPageVisible('home-details-page-2');
    assert.dom('ion-tab-button.tab-selected').containsText('Home');
  });

  test('/ > Details 1 > Details 2 > Details 3 > Browser Back > Back > Back, should be back on home', async function () {
    await visit('/routing/');
    await ionNav('ion-item', 'Details 1');
    assertIonPageVisible('home-details-page-1');
    await ionNav('ion-button', 'Go to Details 2');
    assertIonPageVisible('home-details-page-2');
    await ionNav('ion-button', 'Go to Details 3');
    assertIonPageVisible('home-details-page-3');
    await browserBack();
    assertIonPageVisible('home-details-page-2');
    await ionBackClick('home-details-page-2');
    assertIonPageVisible('home-details-page-1');
    await ionBackClick('home-details-page-1');
    assertIonPageVisible('home-page');
  });

  test('/ > Details 1 > Details 2 > Details 3 > Browser Back > Browser Forward, should be back on Details 3', async function (assert) {
    await visit('/routing/');
    await ionNav('ion-item', 'Details 1');
    assertIonPageVisible('home-details-page-1');
    await ionNav('ion-button', 'Go to Details 2');
    assertIonPageVisible('home-details-page-2');
    await ionNav('ion-button', 'Go to Details 3');
    assertIonPageVisible('home-details-page-3');
    await browserBack();
    assert.true(currentURL().includes('/routing/tabs/home/details/2'));
    assertIonPageVisible('home-details-page-2');
    await browserForward();
    assert.true(currentURL().includes('/routing/tabs/home/details/3'));
    assertIonPageVisible('home-details-page-3');
  });

  test('/ > Details 1 > Settings Details 1 > Browser Back > Browser Forward, should show Settings Details 1', async function (assert) {
    await visit('/routing/');
    await ionNav('ion-item', 'Details 1');
    assertIonPageVisible('home-details-page-1');
    await ionNav('ion-button', 'Go to Settings Details 1');
    assertIonPageVisible('settings-details-page-1');
    await browserBack();
    assert.true(currentURL().includes('/routing/tabs/home/details/1'));
    assertIonPageVisible('home-details-page-1');
    await browserForward();
    assert.true(currentURL().includes('/routing/tabs/settings/details/1'));
    assertIonPageVisible('settings-details-page-1');
  });

  test('when props get passed into a route render, the component should update', async function (assert) {
    await visit('/routing/propstest');
    assertIonPageVisible('props-test');
    assert.dom('div[data-testid=count-label]').containsText('1');
    await click(findButton('Increment'));
    assert.dom('div[data-testid=count-label]').containsText('2');
    await click(findButton('Increment'));
    assert.dom('div[data-testid=count-label]').containsText('3');
  });

  test('/routing/asdf, when accessing a route not defined from root outlet, should show not found page', async function (assert) {
    await visit('/routing/asdf');
    assertIonPageVisible('not-found');
    assert.dom('[data-pageid=not-found] div').containsText('Not found');
  });

  test('/tabs/home > Details 1 on settings > Home Tab, should be back on home page', async function () {
    await visit('/routing/tabs/home');
    await ionNav('ion-item', 'Details 1 on settings');
    assertIonPageVisible('settings-details-page-1');
    await ionTabClick('Home');
    assertIonPageVisible('home-page');
  });

  test('/ > Details 1 on settings > Back > Settings Tab, should be on setting home', async function () {
    // For bug https://github.com/ionic-team/ionic-framework/issues/21031
    await visit('/routing/');
    await ionNav('ion-item', 'Details 1 on settings');
    assertIonPageVisible('settings-details-page-1');
    await ionBackClick('settings-details-page-1');
    assertIonPageVisible('home-page');
    await ionTabClick('Settings');
    assertIonPageVisible('settings-page');
  });

  test('/routing/tabs/redirect > Should be on settings page > Home Tab > Should be on home page', async function () {
    // fixes bug https://github.com/ionic-team/ionic-framework/issues/21830
    await visit('/routing/tabs/redirect');
    assertIonPageVisible('settings-page');
    await ionTabClick('Home');
    assertIonPageVisible('home-page');
  });

  test('/routing/ > Details 1 > Details 2 > Details 3 > Back > Settings Tab > Home Tab > Should be at details 2 page', async function () {
    // For bug https://github.com/ionic-team/ionic-framework/issues/21834
    await visit('/routing');
    assertIonPageVisible('home-page');
    await ionNav('ion-item', 'Details 1');
    assertIonPageVisible('home-details-page-1');
    await ionNav('ion-button', 'Go to Details 2');
    assertIonPageVisible('home-details-page-2');
    await ionNav('ion-button', 'Go to Details 3');
    assertIonPageVisible('home-details-page-3');
    await ionBackClick('home-details-page-3');
    assertIonPageVisible('home-details-page-2');
    await ionTabClick('Settings');
    assertIonPageVisible('settings-page');
    await ionTabClick('Home');
    assertIonPageVisible('home-details-page-2');
  });

  test('/routing/tabs/home Menu > Favorites > Menu > Home with redirect, Home page should be visible, and Favorites should be hidden', async function () {
    await visit('/routing/tabs/home');
    await ionMenuClick();
    await ionMenuNav('Favorites');
    assertIonPageVisible('favorites-page');
    await ionMenuClick();
    await ionMenuNav('Home with redirect');
    assertIonPageVisible('home-page');
    assertIonPageHidden('favorites-page');
  });

  test('/routing/tabs/home Menu > Favorites > Menu > Home with router, Home page should be visible, and Favorites should be hidden', async function () {
    await visit('/routing/tabs/home');
    await ionMenuClick();
    await ionMenuNav('Favorites');
    assertIonPageVisible('favorites-page');
    await ionMenuClick();
    await ionMenuNav('Home with router');
    assertIonPageVisible('home-page');
    assertIonPageHidden('favorites-page');
  });

  test('should remove pages that left the history when a menu link opens tabs', async function () {
    // playwright/routing.spec.ts: Favorites > Other Page (direction none) > Tabs
    await visit('/routing/favorites');
    await ionMenuClick();
    await ionMenuNav('Other Page');
    assertIonPageVisible('other-page');
    await ionMenuClick();
    await ionMenuNav('Tabs');
    assertIonPageVisible('home-page');
  });

  test('should show back button when going back to a pushed page', async function () {
    await visit('/routing/tabs/home');

    await ionNav('ion-item', 'Details 1');
    assertIonPageHidden('home-page');
    assertIonPageVisible('home-details-page-1');

    await click('ion-tab-button#tab-button-settings');
    assertIonPageHidden('home-details-page-1');
    assertIonPageVisible('settings-page');

    await click('ion-tab-button#tab-button-home');
    assertIonPageHidden('settings-page');
    assertIonPageVisible('home-details-page-1');

    await ionBackClick('home-details-page-1');

    assertIonPageDoesNotExist('home-details-page-1');
    assertIonPageVisible('home-page');
  });

  test('should mount new view item instances of parameterized routes', async function (assert) {
    await visit('/routing/tabs/home/details/1');

    assert.dom(detailsInput('home-details-page-1')).hasValue('');
    await fillIn(detailsInput('home-details-page-1'), '1');

    await ionNav('ion-button', 'Go to Details 2');
    assertIonPageVisible('home-details-page-2');
    assert.dom(detailsInput('home-details-page-2')).hasValue('');
    await fillIn(detailsInput('home-details-page-2'), '2');

    await ionNav('ion-button', 'Go to Details 3');
    assertIonPageVisible('home-details-page-3');
    assert.dom(detailsInput('home-details-page-3')).hasValue('');
    await fillIn(detailsInput('home-details-page-3'), '3');

    await ionBackClick('home-details-page-3');
    assertIonPageVisible('home-details-page-2');
    assert.dom(detailsInput('home-details-page-2')).hasValue('2');

    await ionBackClick('home-details-page-2');
    assertIonPageVisible('home-details-page-1');
    assert.dom(detailsInput('home-details-page-1')).hasValue('1');
  });

  test('should complete chained Navigate redirects from root to /routing/tabs/home', async function (assert) {
    await visit('/');
    await ionNav('ion-item', 'Routing');
    assertIonPageVisible('home-page');
    assert.true(currentURL().includes('/routing/tabs/home'));
  });

  test('Details 1 with Query Params > pop a same-URL history entry, should stay on details 1', async function (assert) {
    // For bug https://github.com/ionic-team/ionic-framework/issues/31152
    await visit('/routing');
    await ionNav('ion-item', 'Details 1 with Query Params');
    assertIonPageVisible('home-details-page-1');
    assert.strictEqual(
      currentURL(),
      '/routing/tabs/home/details/1?hello=there',
    );

    pushSameUrlEntry(this);
    await browserBack();

    assertIonPageVisible('home-details-page-1');
    assertIonPageHidden('home-page');
    assert.strictEqual(
      currentURL(),
      '/routing/tabs/home/details/1?hello=there',
    );
  });

  test('Details 1 > Settings Details 1 > Back > Settings Tab > pop a same-URL history entry, should stay on settings', async function (assert) {
    // For bug https://github.com/ionic-team/ionic-framework/issues/31152
    await visit('/routing');
    await ionNav('ion-item', 'Details 1');
    assertIonPageVisible('home-details-page-1');

    await ionNav('ion-button', 'Go to Settings Details 1');
    assertIonPageVisible('settings-details-page-1');

    await browserBack();
    assert.true(currentURL().includes('/routing/tabs/home/details/1'));
    assertIonPageVisible('home-details-page-1');

    await ionTabClick('Settings');
    assertIonPageVisible('settings-page');
    assert.strictEqual(currentURL(), '/routing/tabs/settings');

    pushSameUrlEntry(this);
    await browserBack();

    assertIonPageVisible('settings-page');
    assertIonPageHidden('home-details-page-1');
    assert.strictEqual(currentURL(), '/routing/tabs/settings');
  });
});

function findButton(text: string): Element {
  const el = Array.from(document.querySelectorAll('ion-button')).find((b) =>
    (b.textContent ?? '').includes(text),
  );
  if (!el) throw new Error(`no ion-button "${text}"`);
  return el;
}

/** `history.pushState(state, '', location.href)`: an entry with the URL we are on, outside the router. */
function pushSameUrlEntry(context: TestContext): void {
  (ionRouterService(context).history as MemoryHistoryAdapter).pushState(
    currentURL(),
  );
}
