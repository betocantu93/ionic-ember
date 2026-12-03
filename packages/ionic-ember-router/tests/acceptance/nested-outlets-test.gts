/** Port of `react-router/test/base/tests/e2e/specs/nested-outlets.cy.js` (issues 20597, 20219). */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageVisible,
  assertIonPageDoesNotExist,
  browserBack,
  browserForward,
  ionBackClick,
  ionNav,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import {
  nestedOutlet,
  nestedOutlet2,
} from '../helpers/react-app/nested-outlet.gts';

module('nested-outlets | Nested Outlets', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, nestedOutlet);
  });

  test('/nested-outlet > First Page should be visible', async function () {
    await visit('/nested-outlet');
    assertIonPageVisible('firstpage');
  });

  test('/nested-outlet > Go to second page Button click, Second Page should be visible', async function () {
    await visit('/nested-outlet');
    assertIonPageVisible('firstpage');
    await ionNav('ion-button', 'Go to second page');
    assertIonPageVisible('secondpage');
  });

  test('/nested-outlet > Go to second page Button click, Back with direction "back" Button click, FirstPage should be visible', async function () {
    await visit('/nested-outlet');
    assertIonPageVisible('firstpage');
    await ionNav('ion-button', 'Go to second page');
    assertIonPageVisible('secondpage');
    await ionNav('ion-button', 'Back with direction "back"');
    assertIonPageVisible('firstpage');
  });

  test('/nested-outlet > Go to second page Button click, Back with direction "root" Button click, FirstPage should be visible', async function () {
    await visit('/nested-outlet');
    assertIonPageVisible('firstpage');
    await ionNav('ion-button', 'Go to second page');
    assertIonPageVisible('secondpage');
    await ionNav('ion-button', 'Back with direction "root"');
    assertIonPageVisible('firstpage');
  });

  test('/nested-outlet/secondpage > Back with direction "root" Button click, FirstPage should be visible', async function () {
    await visit('/nested-outlet/secondpage');
    assertIonPageVisible('secondpage');
    await ionNav('ion-button', 'Back with direction "root"');
    assertIonPageVisible('firstpage');
  });
});

module('nested-outlets | Nested Outlets 2', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, nestedOutlet2);
  });

  test('/nested-outlet2 > First Page should be visible', async function () {
    await visit('/nested-outlet2');
    assertIonPageVisible('home');
  });

  test('/nested-outlet2 > Go to Welcome IonItem click > Welcome page should be visible', async function () {
    await visit('/nested-outlet2');
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Go to Welcome');
    assertIonPageVisible('welcome');
  });

  test('/nested-outlet2 > Go to Welcome IonItem click > Go to list from Welcome IonItem click > List page should be visible', async function () {
    await visit('/nested-outlet2');
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Go to Welcome');
    assertIonPageVisible('welcome');
    await ionNav('ion-item', 'Go to list from Welcome');
    assertIonPageVisible('list');
  });

  test('/nested-outlet2 > Go to Welcome IonItem click > Go to list from Welcome IonItem click > Item#1 IonItem Click > Item page should be visible', async function () {
    await visit('/nested-outlet2');
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Go to Welcome');
    assertIonPageVisible('welcome');
    await ionNav('ion-item', 'Go to list from Welcome');
    assertIonPageVisible('list');
    await ionNav('ion-item', 'Item #1');
    assertIonPageVisible('item');
  });

  test('/nested-outlet2 > Go to list from Home IonItem click > Item#1 IonItem Click > Item page should be visible > Back > List page should be visible', async function () {
    await visit('/nested-outlet2');
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Go to list from Home');
    assertIonPageVisible('list');
    await ionNav('ion-item', 'Item #1');
    assertIonPageVisible('item');
    await ionBackClick('item');
    assertIonPageVisible('list');
  });

  test('/nested-outlet2 > Go to list from Home IonItem click > Item#1 IonItem Click > Item page should be visible > Back > List page should be visible > Back > Home page should be visible', async function () {
    await visit('/nested-outlet2');
    assertIonPageVisible('home');
    await ionNav('ion-item', 'Go to list from Home');
    assertIonPageVisible('list');
    await ionNav('ion-item', 'Item #1');
    assertIonPageVisible('item');
    await ionBackClick('item');
    assertIonPageVisible('list');
    await ionBackClick('list');
    assertIonPageVisible('home');
  });

  test('/nested-outlet2 > Browser back/forward across nested outlets should show correct page', async function (assert) {
    await visit('/nested-outlet2');
    assertIonPageVisible('home');

    await ionNav('ion-item', 'Go to Welcome');
    assertIonPageVisible('welcome');
    await ionNav('ion-item', 'Go to list from Welcome');
    assertIonPageVisible('list');
    await ionNav('ion-item', 'Item #1');
    assertIonPageVisible('item');
    assert.strictEqual(currentURL(), '/nested-outlet2/list/1');

    await browserBack();
    assertIonPageVisible('list');
    assert.strictEqual(currentURL(), '/nested-outlet2/list');

    await browserForward();
    assertIonPageVisible('item');
    assert.strictEqual(currentURL(), '/nested-outlet2/list/1');
    assertIonPageDoesNotExist('welcome');
  });
});
