/** Port of `react-router/test/base/tests/e2e/specs/index-route-reuse.cy.js`. */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { assertIonPageVisible, ionTabClick } from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { indexRouteReuse } from '../helpers/react-app/misc.gts';

function assertVisibleContent(
  assert: Assert,
  testId: string,
  text?: string,
): void {
  const el = document.querySelector(`[data-testid="${testId}"]`);
  assert.true(
    !!el?.checkVisibility({ opacityProperty: true, visibilityProperty: true }),
    `${testId} is visible`,
  );
  if (text) assert.dom(el).includesText(text);
}

module(
  'index-route-reuse | Index Route Reuse - Nested Outlet Index Routes',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      setupApp(this, indexRouteReuse);
    });

    test('should show tab1 index content by default', async function (assert) {
      await visit('/index-route-reuse');
      assertIonPageVisible('irr-tab1-home');
      assertVisibleContent(
        assert,
        'irr-tab1-home-content',
        'Tab 1 Index Route Content',
      );
    });

    test('should show tab2 index content when switching to tab2', async function (assert) {
      await visit('/index-route-reuse/tab1');
      assertIonPageVisible('irr-tab1-home');

      await ionTabClick('Tab 2');
      assert.true(currentURL().includes('/index-route-reuse/tab2'));
      assertIonPageVisible('irr-tab2-home');
      assertVisibleContent(
        assert,
        'irr-tab2-home-content',
        'Tab 2 Index Route Content',
      );
    });

    test('should show tab3 index content when switching to tab3', async function (assert) {
      await visit('/index-route-reuse/tab1');
      assertIonPageVisible('irr-tab1-home');

      await ionTabClick('Tab 3');
      assert.true(currentURL().includes('/index-route-reuse/tab3'));
      assertIonPageVisible('irr-tab3-home');
      assertVisibleContent(
        assert,
        'irr-tab3-home-content',
        'Tab 3 Index Route Content',
      );
    });

    test('should correctly show each tab index when cycling through all tabs', async function (assert) {
      await visit('/index-route-reuse/tab1');
      assertIonPageVisible('irr-tab1-home');
      assertVisibleContent(assert, 'irr-tab1-home-content');

      await ionTabClick('Tab 2');
      assert.true(currentURL().includes('/index-route-reuse/tab2'));
      assertIonPageVisible('irr-tab2-home');
      assertVisibleContent(
        assert,
        'irr-tab2-home-content',
        'Tab 2 Index Route Content',
      );

      await ionTabClick('Tab 3');
      assert.true(currentURL().includes('/index-route-reuse/tab3'));
      assertIonPageVisible('irr-tab3-home');
      assertVisibleContent(
        assert,
        'irr-tab3-home-content',
        'Tab 3 Index Route Content',
      );

      await ionTabClick('Tab 1');
      assert.true(currentURL().includes('/index-route-reuse/tab1'));
      assertIonPageVisible('irr-tab1-home');
      assertVisibleContent(
        assert,
        'irr-tab1-home-content',
        'Tab 1 Index Route Content',
      );
    });

    test('should preserve tab1 detail navigation and return correctly', async function (assert) {
      await visit('/index-route-reuse/tab1');
      assertIonPageVisible('irr-tab1-home');

      await click('#irr-tab1-detail-btn');
      assertIonPageVisible('irr-tab1-detail');
      assertVisibleContent(assert, 'irr-tab1-detail-content');

      await ionTabClick('Tab 2');
      assert.true(currentURL().includes('/index-route-reuse/tab2'));
      assertIonPageVisible('irr-tab2-home');
      assertVisibleContent(assert, 'irr-tab2-home-content');

      await ionTabClick('Tab 1');
      assert.true(currentURL().includes('/index-route-reuse/tab1'));
      assertIonPageVisible('irr-tab1-detail');
      assertVisibleContent(assert, 'irr-tab1-detail-content');
    });

    test('should show correct content after rapid tab switching', async function (assert) {
      await visit('/index-route-reuse/tab1');
      assertIonPageVisible('irr-tab1-home');

      await ionTabClick('Tab 2');
      assert.true(currentURL().includes('/index-route-reuse/tab2'));
      assertIonPageVisible('irr-tab2-home');

      await ionTabClick('Tab 3');
      assert.true(currentURL().includes('/index-route-reuse/tab3'));
      assertIonPageVisible('irr-tab3-home');

      await ionTabClick('Tab 2');
      assert.true(currentURL().includes('/index-route-reuse/tab2'));
      assertIonPageVisible('irr-tab2-home');
      assertVisibleContent(
        assert,
        'irr-tab2-home-content',
        'Tab 2 Index Route Content',
      );

      await ionTabClick('Tab 1');
      assert.true(currentURL().includes('/index-route-reuse/tab1'));
      assertIonPageVisible('irr-tab1-home');
      assertVisibleContent(
        assert,
        'irr-tab1-home-content',
        'Tab 1 Index Route Content',
      );
    });
  },
);
