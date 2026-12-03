/**
 * Port of `react-router/test/base/tests/e2e/specs/root-splat-tabs.cy.js`: tabs with nested routes, and relative
 * links in them. React Router's `<Link to="page-a">` is `<IonRouterLink @routerLink="page-a">`.
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageVisible,
  ionBackClick,
  ionTabClick,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { rootSplatTabs } from '../helpers/react-app/relative-links.gts';
import { linkHref } from '../helpers/link-href.ts';

module(
  'root-splat-tabs | Root Splat Tabs - Customer Reproduction',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      setupApp(this, rootSplatTabs);
    });

    test('should navigate to tab1 by default when visiting /root-splat-tabs', async function (assert) {
      await visit('/root-splat-tabs');
      // Should redirect to tab1 and show tab1 content
      assertIonPageVisible('root-splat-tab1');
      assert.dom('[data-testid="root-splat-tab1-content"]').exists();
    });

    test('should load tab1 when directly visiting /root-splat-tabs/tab1', async function (assert) {
      await visit('/root-splat-tabs/tab1');
      // This should show tab1 content, NOT 404
      assertIonPageVisible('root-splat-tab1');
      assert.dom('[data-testid="root-splat-tab1-content"]').exists();
      assert.dom('[data-testid="root-splat-not-found"]').doesNotExist();
    });

    test('should load Page A when directly visiting /root-splat-tabs/tab1/page-a', async function (assert) {
      await visit('/root-splat-tabs/tab1/page-a');
      // This should show Page A, NOT 404
      assertIonPageVisible('root-splat-page-a');
      assert.dom('[data-testid="root-splat-page-a-content"]').exists();
      assert.dom('[data-testid="root-splat-not-found"]').doesNotExist();
    });

    test('should navigate to Page A via relative link', async function (assert) {
      await visit('/root-splat-tabs/tab1');
      assertIonPageVisible('root-splat-tab1');

      // Click the relative link
      await click('[data-testid="link-relative-page-a"]');

      // Should be at Page A (not 404)
      assertIonPageVisible('root-splat-page-a');
      assert.dom('[data-testid="root-splat-page-a-content"]').exists();
      assert.dom('[data-testid="root-splat-not-found"]').doesNotExist();

      // URL should be correct
      assert.true(currentURL().includes('/root-splat-tabs/tab1/page-a'));
    });

    test('should navigate to Page A via absolute link', async function (assert) {
      await visit('/root-splat-tabs/tab1');
      assertIonPageVisible('root-splat-tab1');

      // Click the absolute link
      await click('[data-testid="link-absolute-page-a"]');

      // Should be at Page A (not 404)
      assertIonPageVisible('root-splat-page-a');
      assert.dom('[data-testid="root-splat-page-a-content"]').exists();
      assert.dom('[data-testid="root-splat-not-found"]').doesNotExist();
    });

    test('should have correct href for relative link', async function (assert) {
      await visit('/root-splat-tabs/tab1');
      assertIonPageVisible('root-splat-tab1');

      // The relative link should resolve to the correct absolute href
      assert.strictEqual(
        await linkHref('[data-testid="link-relative-page-a"]'),
        '/root-splat-tabs/tab1/page-a',
      );
    });

    test('should navigate between tabs correctly', async function () {
      await visit('/root-splat-tabs/tab1');
      assertIonPageVisible('root-splat-tab1');

      // Switch to Tab 2
      await ionTabClick('Tab 2');
      assertIonPageVisible('root-splat-tab2');

      // Switch back to Tab 1
      await ionTabClick('Tab 1');
      assertIonPageVisible('root-splat-tab1');
    });

    test('should navigate to Page A and back to Tab 1', async function () {
      await visit('/root-splat-tabs/tab1');
      assertIonPageVisible('root-splat-tab1');

      // Navigate to Page A
      await click('[data-testid="link-relative-page-a"]');
      assertIonPageVisible('root-splat-page-a');

      // Go back
      await ionBackClick('root-splat-page-a');
      assertIonPageVisible('root-splat-tab1');
    });
  },
);
