/** Port of `react-router/test/base/tests/e2e/specs/multi-step-back.cy.js` (issue 23775). */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageVisible,
  browserForward,
  ionNav,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { multiStepBack } from '../helpers/react-app/small.gts';

module('multi-step-back | Multi-Step Back Navigation', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, multiStepBack);
  });

  test('A > B > C > navigate(-2) should show Page A', async function (assert) {
    await visit('/multi-step-back/a');
    assertIonPageVisible('multi-step-page-a');

    await ionNav('ion-button#go-to-b', 'Go to Page B');
    assertIonPageVisible('multi-step-page-b');

    await ionNav('ion-button#go-to-c', 'Go to Page C');
    assertIonPageVisible('multi-step-page-c');

    await ionNav('ion-button#page-c-go-back-2', 'Go Back 2 (to A)');
    assertIonPageVisible('multi-step-page-a');
    assert.true(currentURL().includes('/multi-step-back/a'));
  });

  test('A > B > C > D > navigate(-2) should show Page B', async function (assert) {
    await visit('/multi-step-back/a');
    assertIonPageVisible('multi-step-page-a');

    await ionNav('ion-button#go-to-b', 'Go to Page B');
    assertIonPageVisible('multi-step-page-b');

    await ionNav('ion-button#go-to-c', 'Go to Page C');
    assertIonPageVisible('multi-step-page-c');

    await ionNav('ion-button#go-to-d', 'Go to Page D');
    assertIonPageVisible('multi-step-page-d');

    await ionNav('ion-button#page-d-go-back-2', 'Go Back 2 (to B)');
    assertIonPageVisible('multi-step-page-b');
    assert.true(currentURL().includes('/multi-step-back/b'));
  });

  test('A > B > C > D > navigate(-3) should show Page A', async function (assert) {
    await visit('/multi-step-back/a');
    assertIonPageVisible('multi-step-page-a');

    await ionNav('ion-button#go-to-b', 'Go to Page B');
    assertIonPageVisible('multi-step-page-b');

    await ionNav('ion-button#go-to-c', 'Go to Page C');
    assertIonPageVisible('multi-step-page-c');

    await ionNav('ion-button#go-to-d', 'Go to Page D');
    assertIonPageVisible('multi-step-page-d');

    await ionNav('ion-button#page-d-go-back-3', 'Go Back 3 (to A)');
    assertIonPageVisible('multi-step-page-a');
    assert.true(currentURL().includes('/multi-step-back/a'));
  });

  test('A > B > C > navigate(-2) > Browser Forward should show Page B', async function (assert) {
    await visit('/multi-step-back/a');
    assertIonPageVisible('multi-step-page-a');

    await ionNav('ion-button#go-to-b', 'Go to Page B');
    assertIonPageVisible('multi-step-page-b');

    await ionNav('ion-button#go-to-c', 'Go to Page C');
    assertIonPageVisible('multi-step-page-c');

    await ionNav('ion-button#page-c-go-back-2', 'Go Back 2 (to A)');
    assertIonPageVisible('multi-step-page-a');
    assert.true(currentURL().includes('/multi-step-back/a'));

    await browserForward();
    assert.true(currentURL().includes('/multi-step-back/b'));
    assertIonPageVisible('multi-step-page-b');

    await browserForward();
    assert.true(currentURL().includes('/multi-step-back/c'));
    assertIonPageVisible('multi-step-page-c');
  });
});
