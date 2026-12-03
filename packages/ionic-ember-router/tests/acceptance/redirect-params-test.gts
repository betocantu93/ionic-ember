/**
 * Port of `react-router/test/base/tests/e2e/specs/redirect-params.cy.js` (issue 23743) and
 * `e2e/playwright/redirect-params.spec.ts` (issue 30081). `<Navigate>` is a `replaceWith` in `beforeModel`.
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageVisible,
  browserBack,
  ionTabClick,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { redirectParams } from '../helpers/react-app/misc.gts';

function isVisible(selector: string): boolean {
  const el = document.querySelector(selector);
  return (
    !!el &&
    el.checkVisibility({ opacityProperty: true, visibilityProperty: true })
  );
}

module('redirect-params | Redirect Params', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, redirectParams);
  });

  module('Tabs with catch-all Navigate redirect', function () {
    test('should have correct params after redirect then tab navigation', async function (assert) {
      await visit('/redirect-params/tabs');
      assert.true(isVisible('[data-testid="tab2-loaded"]'));
      assert.true(currentURL().includes('/redirect-params/tabs/tab2'));

      // `cy.get('ion-tab-button[tab="tab1"]')`: React's wrapper also writes `tab` as an attribute; `@tab` is a property.
      await ionTabClick('Tab1');
      assertIonPageVisible('tab1-with-param');
      assert.dom('[data-testid="param-value"]').hasText('TESTING');
      assert.dom('#param-display').includesText('Tab 1 with param: TESTING');
    });

    test('should have correct params after redirect then button navigation', async function (assert) {
      await visit('/redirect-params/tabs');
      assert.true(isVisible('[data-testid="tab2-loaded"]'));

      await click('#go-to-tab1');
      assertIonPageVisible('tab1-with-param');
      assert.dom('[data-testid="param-value"]').hasText('TESTING');
    });

    test('an unknown tab path redirects to tab2 (catch-all)', async function (assert) {
      await visit('/redirect-params/tabs/unknown');
      assertIonPageVisible('tab2-page');
      assert.strictEqual(currentURL(), '/redirect-params/tabs/tab2');
    });
  });

  module('Flat outlet with catch-all Navigate redirect', function () {
    test('should have correct params after redirect then navigation to parameterized route', async function (assert) {
      await visit('/redirect-params/flat');
      assert.true(isVisible('[data-testid="home-loaded"]'));
      assert.true(currentURL().includes('/redirect-params/flat/home'));

      await click('#go-to-details-42');
      assertIonPageVisible('details-page');
      assert.dom('[data-testid="detail-param-value"]').hasText('42');
      assert.dom('#detail-display').includesText('Detail ID: 42');
    });

    test('should have correct params for multiple different parameterized navigations after redirect', async function (assert) {
      await visit('/redirect-params/flat');
      assert.true(isVisible('[data-testid="home-loaded"]'));

      await click('#go-to-details-42');
      assert.dom('[data-testid="detail-param-value"]').hasText('42');

      await browserBack();
      assert.true(isVisible('[data-testid="home-loaded"]'));

      await click('#go-to-details-99');
      assert.dom('[data-testid="detail-param-value"]').hasText('99');
    });

    // e2e/playwright/redirect-params.spec.ts
    test('should redirect to home when navigating to a non-existing route covered by catch-all', async function (assert) {
      await visit('/redirect-params/flat');
      assertIonPageVisible('home-page');
      assert.true(currentURL().includes('/redirect-params/flat/home'));

      await click('#go-to-non-existing');
      assert.true(currentURL().includes('/redirect-params/flat/home'));
      assertIonPageVisible('home-page');
    });
  });
});
