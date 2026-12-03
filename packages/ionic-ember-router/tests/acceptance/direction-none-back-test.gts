/** Port of `react-router/test/base/tests/e2e/specs/direction-none-back.cy.js` (issue 24074). */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageVisible,
  assertIonPageDoesNotExist,
  ionBackClick,
  ionNav,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { directionNoneBack } from '../helpers/react-app/small.gts';

module(
  'direction-none-back | routerDirection="none" Back Button',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      setupApp(this, directionNoneBack);
    });

    test('back button should return to Page A after navigating with direction "forward"', async function (assert) {
      await visit('/direction-none-back/a');
      assertIonPageVisible('direction-none-page-a');

      await ionNav('ion-button#go-forward', 'Go to B (forward)');
      assertIonPageVisible('direction-none-page-b');

      await ionBackClick('direction-none-page-b');
      assertIonPageDoesNotExist('direction-none-fallback');
      assertIonPageVisible('direction-none-page-a');
      assert.true(currentURL().includes('/direction-none-back/a'));
    });

    test('back button should return to Page A after navigating with direction "none"', async function (assert) {
      await visit('/direction-none-back/a');
      assertIonPageVisible('direction-none-page-a');

      await ionNav('ion-button#go-none', 'Go to B (none)');
      assertIonPageVisible('direction-none-page-b');

      await ionBackClick('direction-none-page-b');
      assertIonPageDoesNotExist('direction-none-fallback');
      assertIonPageVisible('direction-none-page-a');
      assert.true(currentURL().includes('/direction-none-back/a'));
    });
  },
);
