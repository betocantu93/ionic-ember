/** Port of `react-router/test/base/tests/e2e/specs/nonlinear-forward.cy.js`. Pages: `pages/routing`. */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageVisible,
  browserBack,
  browserForward,
  ionNav,
  ionTabClick,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { routing } from '../helpers/react-app/routing.gts';

module(
  'nonlinear-forward | Non-linear POP Forward Navigation',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      setupApp(this, routing);
    });

    test('Home > D1 > Settings Tab > Browser Back > Browser Forward, should correctly detect forward after non-linear POP back', async function (assert) {
      await visit('/routing/tabs/home');
      assertIonPageVisible('home-page');

      await ionNav('ion-item', 'Details 1');
      assertIonPageVisible('home-details-page-1');

      await ionTabClick('Settings');
      assertIonPageVisible('settings-page');

      await browserBack();
      assert.true(currentURL().includes('/routing/tabs/home/details/1'));
      assertIonPageVisible('home-details-page-1');
      assert.dom('ion-tab-button.tab-selected').containsText('Home');

      await browserForward();
      assert.true(currentURL().includes('/routing/tabs/settings'));
      assertIonPageVisible('settings-page');
      assert.dom('ion-tab-button.tab-selected').containsText('Settings');
    });

    test('Home > D1 > Settings Tab > Browser Back > Browser Forward > Browser Back, forward stack should not be corrupted', async function (assert) {
      await visit('/routing/tabs/home');
      assertIonPageVisible('home-page');

      await ionNav('ion-item', 'Details 1');
      assertIonPageVisible('home-details-page-1');

      await ionTabClick('Settings');
      assertIonPageVisible('settings-page');

      await browserBack();
      assert.true(currentURL().includes('/routing/tabs/home/details/1'));
      assertIonPageVisible('home-details-page-1');

      await browserForward();
      assert.true(currentURL().includes('/routing/tabs/settings'));
      assertIonPageVisible('settings-page');

      await browserBack();
      assert.true(currentURL().includes('/routing/tabs/home/details/1'));
      assertIonPageVisible('home-details-page-1');
      assert.dom('ion-tab-button.tab-selected').containsText('Home');

      await browserForward();
      assert.true(currentURL().includes('/routing/tabs/settings'));
      assertIonPageVisible('settings-page');
      assert.dom('ion-tab-button.tab-selected').containsText('Settings');

      await browserBack();
      assert.true(currentURL().includes('/routing/tabs/home/details/1'));
      assertIonPageVisible('home-details-page-1');
      assert.dom('ion-tab-button.tab-selected').containsText('Home');
    });

    test('Home > D1 > Settings Tab > Browser Back > Browser Forward, forward navigation should have correct routeDirection', async function (assert) {
      await visit('/routing/tabs/home');
      assertIonPageVisible('home-page');

      await ionNav('ion-item', 'Details 1');
      assertIonPageVisible('home-details-page-1');

      await ionTabClick('Settings');
      assertIonPageVisible('settings-page');

      await browserBack();
      assert.true(currentURL().includes('/routing/tabs/home/details/1'));
      assertIonPageVisible('home-details-page-1');

      await browserForward();
      assert.true(currentURL().includes('/routing/tabs/settings'));
      assertIonPageVisible('settings-page');

      await browserBack();
      assert.true(currentURL().includes('/routing/tabs/home/details/1'));
      assertIonPageVisible('home-details-page-1');

      await browserBack();
      assert.true(currentURL().includes('/routing/tabs/home'));
      assertIonPageVisible('home-page');
      assert.dom('[data-pageid=home-page]').containsText('"routeAction":"pop"');
      assert
        .dom('[data-pageid=home-page]')
        .containsText('"pathname":"/routing/tabs/home"');
    });
  },
);
