/** Port of `react-router/test/base/tests/e2e/specs/tab-search-params.cy.js` (issue 25470). */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { assertIonPageVisible, ionTabClick } from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { tabSearchParams } from '../helpers/react-app/misc.gts';

module(
  'tab-search-params | Tab Button Search Params (Issue #25470)',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      setupApp(this, tabSearchParams);
    });

    test('should preserve query params when navigating to a tab for the first time', async function (assert) {
      await visit('/tab-search-params');
      assertIonPageVisible('tab-search-tab1');
      assert.strictEqual(currentURL(), '/tab-search-params/tab1?foo=bar');
      assert.dom('#tab1-foo-value').hasText('bar');
    });

    test('should preserve query params when switching to another tab', async function (assert) {
      await visit('/tab-search-params/tab1?foo=bar');
      assertIonPageVisible('tab-search-tab1');

      await ionTabClick('Tab2');
      assertIonPageVisible('tab-search-tab2');
      assert.strictEqual(currentURL(), '/tab-search-params/tab2?baz=qux');
      assert.dom('#tab2-baz-value').hasText('qux');
    });

    test('should preserve query params when switching back to a previously visited tab', async function (assert) {
      await visit('/tab-search-params/tab1?foo=bar');
      assertIonPageVisible('tab-search-tab1');

      await ionTabClick('Tab2');
      assertIonPageVisible('tab-search-tab2');

      await ionTabClick('Tab1');
      assertIonPageVisible('tab-search-tab1');
      assert.strictEqual(currentURL(), '/tab-search-params/tab1?foo=bar');
      assert.dom('#tab1-foo-value').hasText('bar');
    });

    test('should preserve query params when clicking the already active tab', async function (assert) {
      await visit('/tab-search-params/tab1?foo=bar');
      assertIonPageVisible('tab-search-tab1');

      await ionTabClick('Tab1');
      assert.strictEqual(currentURL(), '/tab-search-params/tab1?foo=bar');
      assert.dom('#tab1-foo-value').hasText('bar');
    });
  },
);
