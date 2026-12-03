/**
 * Port of `react-router/test/base/tests/e2e/specs/overlays.cy.js` and `e2e/playwright/overlays.spec.ts` (FW-6444).
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, waitUntil } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { waitForOverlay } from 'ionic-ember/test-support';
import {
  assertIonPageHidden,
  assertIonPageVisible,
  ionNav,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { overlays } from '../helpers/react-app/overlays.gts';

module('overlays | Overlays', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, overlays);
  });

  test('should remove the overlay when going back to the previous route', async function (assert) {
    // Requires navigation history to perform a pop.
    await visit('/');
    await ionNav('ion-item', 'Overlays');

    await click('#openModal');
    await waitForOverlay('ion-modal', 'didPresent');
    assert.dom('ion-modal').exists();

    await click('#goBack');
    assert.dom('ion-modal').doesNotExist();
    assertIonPageVisible('home');
  });

  test('should remove the overlay when pushing to a new route', async function (assert) {
    await visit('/overlays');

    await click('#openModal');
    await waitForOverlay('ion-modal', 'didPresent');
    assert.dom('ion-modal').exists();

    await click('#push');
    assert.dom('ion-modal').doesNotExist();
    assertIonPageVisible('home');
  });

  test('should remove the overlay when replacing the route', async function (assert) {
    await visit('/overlays');

    await click('#openModal');
    await waitForOverlay('ion-modal', 'didPresent');
    assert.dom('ion-modal').exists();

    await click('#replace');
    assert.dom('ion-modal').doesNotExist();
    assertIonPageVisible('home');
  });

  test('should hide the page after a modal with an IonPage was dismissed', async function (assert) {
    await visit('/overlays/modal-ionpage');
    assertIonPageVisible('modal-ionpage');

    await click('#openModal');
    await waitForOverlay('ion-modal', 'didPresent');
    // Core adds `show-modal` in a write task; Playwright's `toHaveClass` retries.
    await waitUntil(() =>
      document.querySelector('ion-modal')?.classList.contains('show-modal'),
    );
    assert.dom('ion-modal').hasClass('show-modal');
    await click('#closeModal');
    await waitForOverlay('ion-modal', 'didDismiss');
    assert.dom('ion-modal').hasClass('overlay-hidden');

    await click('#push');
    assertIonPageVisible('home');
    assertIonPageHidden('modal-ionpage');
  });

  for (const { name, trigger } of [
    { name: 'an IonRouterOutlet', trigger: '#openModal' },
    { name: 'an IonRouterOutlet with ionPage', trigger: '#openIonPageModal' },
  ]) {
    test(`should navigate within ${name} inside a modal`, async function (assert) {
      await visit('/overlays/modal-outlet');
      assertIonPageVisible('modal-outlet');

      await click(trigger);
      await waitForOverlay('ion-modal.show-modal', 'didPresent');
      assert.dom('ion-modal.show-modal').exists();
      assert
        .dom('ion-modal ion-router-outlet')
        .doesNotHaveClass('ion-page-invisible');
      assertIonPageVisible('modal-outlet-one');

      await click('#goToTwo');
      assertIonPageVisible('modal-outlet-two');
      assertIonPageHidden('modal-outlet-one');
      assertIonPageVisible('modal-outlet');

      await click('#goBackToOne');
      assertIonPageVisible('modal-outlet-one');
      assertIonPageVisible('modal-outlet');
    });
  }
});
