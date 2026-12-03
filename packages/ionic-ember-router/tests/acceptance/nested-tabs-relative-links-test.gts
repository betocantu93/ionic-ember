/**
 * Port of `react-router/test/base/tests/e2e/specs/nested-tabs-relative-links.cy.js`: relative links inside nested
 * outlets in a tabs layout. React Router's `<Link to="page-a">` is `<IonRouterLink @routerLink="page-a">`.
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageHidden,
  assertIonPageVisible,
  ionBackClick,
  ionNav,
  ionTabClick,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { nestedTabsRelativeLinks } from '../helpers/react-app/relative-links.gts';
import { linkHref } from '../helpers/link-href.ts';

/*
  The expected behavior is:
  - <Link to="page-a"> at /nested-tabs-relative-links/tab1 should produce
    href="/nested-tabs-relative-links/tab1/page-a" (not /tab1/tab1/page-a)
  - <Link to="/nested-tabs-relative-links/tab1/page-a"> should work and not 404
*/
module(
  'nested-tabs-relative-links | Nested Tabs with Relative Links',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      setupApp(this, nestedTabsRelativeLinks);
    });

    test('should navigate to tab1 by default', async function (assert) {
      await visit('/nested-tabs-relative-links');
      assertIonPageVisible('nested-tabs-relative-tab1');
      assert.dom('[data-testid="tab1-content"]').exists();
    });

    test('should have correct href for relative link', async function (assert) {
      await visit('/nested-tabs-relative-links/tab1');
      assertIonPageVisible('nested-tabs-relative-tab1');

      // It should be /nested-tabs-relative-links/tab1/page-a, NOT /tab1/tab1/page-a
      assert.strictEqual(
        await linkHref('[data-testid="link-relative-page-a"]'),
        '/nested-tabs-relative-links/tab1/page-a',
      );
    });

    test('should navigate to Page A via relative link', async function (assert) {
      await visit('/nested-tabs-relative-links/tab1');
      assertIonPageVisible('nested-tabs-relative-tab1');

      // Click the relative link
      await click('[data-testid="link-relative-page-a"]');

      // Should be at Page A
      assertIonPageVisible('nested-tabs-relative-page-a');
      assert.dom('[data-testid="page-a-content"]').exists();

      // URL should be correct
      assert.true(
        currentURL().includes('/nested-tabs-relative-links/tab1/page-a'),
      );
      // URL should NOT have duplicate path segments
      assert.false(currentURL().includes('/tab1/tab1/'));
    });

    test('should navigate to Page A via absolute link', async function (assert) {
      await visit('/nested-tabs-relative-links/tab1');
      assertIonPageVisible('nested-tabs-relative-tab1');

      // Click the absolute link
      await click('[data-testid="link-absolute-page-a"]');

      // Should be at Page A (not 404)
      assertIonPageVisible('nested-tabs-relative-page-a');
      assert.dom('[data-testid="page-a-content"]').exists();

      // Should NOT show 404
      assert.dom('[data-testid="not-found"]').doesNotExist();
    });

    test('should navigate to Page B via relative link', async function (assert) {
      await visit('/nested-tabs-relative-links/tab1');
      assertIonPageVisible('nested-tabs-relative-tab1');

      // Click the relative link to page B
      await click('[data-testid="link-relative-page-b"]');

      // Should be at Page B
      assertIonPageVisible('nested-tabs-relative-page-b');
      assert.dom('[data-testid="page-b-content"]').exists();

      // URL should be correct
      assert.true(
        currentURL().includes('/nested-tabs-relative-links/tab1/page-b'),
      );
    });

    test('should navigate to Page A and back', async function () {
      await visit('/nested-tabs-relative-links/tab1');
      assertIonPageVisible('nested-tabs-relative-tab1');

      // Navigate to Page A
      await click('[data-testid="link-relative-page-a"]');
      assertIonPageVisible('nested-tabs-relative-page-a');

      // Go back
      await ionBackClick('nested-tabs-relative-page-a');

      // Should be back at Tab 1
      assertIonPageVisible('nested-tabs-relative-tab1');
    });

    test('should directly visit Page A via URL', async function (assert) {
      await visit('/nested-tabs-relative-links/tab1/page-a');

      // Should be at Page A (not 404)
      assertIonPageVisible('nested-tabs-relative-page-a');
      assert.dom('[data-testid="page-a-content"]').exists();
    });

    /**
     * Navigates from the home page (/) to nested-tabs-relative-links via routerLink, rather than visiting the URL
     * directly: the container route renders IonRouterOutlet without an IonPage, and the index redirect runs while
     * the root outlet waits for a page.
     */
    test('should navigate from home page to nested tabs', async function (assert) {
      await visit('/');
      assertIonPageVisible('home');

      // Click the Nested Tabs Relative Links item
      await ionNav('ion-item', 'Nested Tabs Relative Links');

      // Should navigate to tab1 (via index redirect)
      assertIonPageVisible('nested-tabs-relative-tab1');
      assert.dom('[data-testid="tab1-content"]').exists();

      // Home page should be hidden
      assertIonPageHidden('home');

      // URL should be correct
      assert.true(currentURL().includes('/nested-tabs-relative-links/tab1'));

      // The container renders IonRouterOutlet without an IonPage: no [data-pageid] ancestor wraps ion-tabs.
      assert.strictEqual(
        document
          .querySelector('ion-tabs')!
          .parentElement!.closest('[data-pageid]'),
        null,
      );
    });

    test('should switch tabs and maintain correct relative link resolution', async function (assert) {
      await visit('/nested-tabs-relative-links/tab1');
      assertIonPageVisible('nested-tabs-relative-tab1');

      // Switch to Tab 2
      await ionTabClick('Tab 2');
      assertIonPageVisible('nested-tabs-relative-tab2');

      // Switch back to Tab 1
      await ionTabClick('Tab 1');
      assertIonPageVisible('nested-tabs-relative-tab1');

      // The relative link should still have correct href
      assert.strictEqual(
        await linkHref('[data-testid="link-relative-page-a"]'),
        '/nested-tabs-relative-links/tab1/page-a',
      );
    });
  },
);
