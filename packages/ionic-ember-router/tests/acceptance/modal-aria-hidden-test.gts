/** Port of `react-router/test/base/tests/e2e/specs/modal-aria-hidden.cy.js`. */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { waitForOverlay } from 'ionic-ember/test-support';
import { assertIonPageVisible } from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { modalAriaHidden } from '../helpers/react-app/overlays.gts';

module('modal-aria-hidden | Modal Aria Hidden Cleanup', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, modalAriaHidden);
  });

  test('should not leave aria-hidden on root outlet when modal is removed via navigation', async function (assert) {
    await visit('/modal-aria-hidden');
    assertIonPageVisible('modal-page-a');

    await click('#openModal');
    await waitForOverlay('ion-modal', 'didPresent');
    assert.dom('ion-modal').exists();

    assert.dom('ion-router-outlet').hasAttribute('aria-hidden', 'true');

    await click('#navigateToB');
    assertIonPageVisible('modal-page-b');
    assert.dom('ion-modal').doesNotExist();
    assert.dom('ion-router-outlet').doesNotHaveAttribute('aria-hidden');
  });
});
