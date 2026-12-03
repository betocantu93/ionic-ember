/** Port of `react-router/test/base/tests/e2e/specs/replace-actions.cy.js`. */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageVisible,
  assertIonPageDoesNotExist,
  browserBack,
  browserForward,
  ionNav,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { replaceAction } from '../helpers/react-app/small.gts';

module('replace-actions | Replace Action', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, replaceAction);
  });

  test('/replace-action > Goto Page2 > Goto Page3 > Browser Back > Page1 should be visible and Page2 should be gone', async function () {
    await visit('/replace-action');
    assertIonPageVisible('page1');
    await ionNav('ion-button', 'Goto Page2');
    assertIonPageVisible('page2');
    await ionNav('ion-button', 'Goto Page3');
    assertIonPageVisible('page3');
    await browserBack();
    assertIonPageVisible('page1');
    assertIonPageDoesNotExist('page2');
  });

  test('/replace-action > Goto Page2 > Goto Page3 > Browser Back > Browser Forward > Page3 should be visible', async function (assert) {
    await visit('/replace-action');
    assertIonPageVisible('page1');
    await ionNav('ion-button', 'Goto Page2');
    assertIonPageVisible('page2');
    await ionNav('ion-button', 'Goto Page3');
    assertIonPageVisible('page3');
    await browserBack();
    assert.true(currentURL().includes('/replace-action/page1'));
    assertIonPageVisible('page1');
    await browserForward();
    assert.true(currentURL().includes('/replace-action/page3'));
    assertIonPageVisible('page3');
  });
});
