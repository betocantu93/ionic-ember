/**
 * Port of `react-router/test/base/tests/e2e/specs/content-change-navigation.cy.js` (issue 28878) and
 * `e2e/playwright/content-change-navigation.spec.ts` (the animated case is tier E).
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageVisible,
  browserBack,
  browserForward,
  findByText,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { contentChangeNavigation } from '../helpers/react-app/misc.gts';

/** Cypress `be.visible`: rendered, not `visibility: hidden`, no ancestor at opacity 0. */
function isVisible(selector: string): boolean {
  const el = document.querySelector(selector);
  return (
    !!el &&
    el.checkVisibility({ opacityProperty: true, visibilityProperty: true })
  );
}

/** `ion-item`s of the shown pages (Playwright's `toHaveCount` counts every match; hidden pages hold none here). */
function itemCount(): number {
  return document.querySelectorAll('[data-pageid="list-page"] ion-item').length;
}

module(
  'content-change-navigation | Content Change Navigation Tests',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      setupApp(this, contentChangeNavigation);
    });

    test('should navigate to list page correctly', async function (assert) {
      await visit('/content-change-navigation');
      assertIonPageVisible('content-nav-home');

      await click('[data-testid="go-to-list"]');
      assertIonPageVisible('list-page');
      assert.true(currentURL().includes('/content-change-navigation/list'));
    });

    test('when clearing items and navigating, should show home page, not empty view', async function (assert) {
      await visit('/content-change-navigation');
      assertIonPageVisible('content-nav-home');

      await click('[data-testid="go-to-list"]');
      assertIonPageVisible('list-page');

      await click('[data-testid="clear-and-navigate"]');
      assert.true(currentURL().includes('/content-change-navigation/home'));
      assert.false(currentURL().includes('/content-change-navigation/list'));
      assertIonPageVisible('content-nav-home');
      assert.true(
        isVisible('[data-testid="home-content"]'),
        'home content is visible',
      );
      assert.dom('[data-testid="empty-view"]').exists();
      assert.false(
        isVisible('[data-testid="empty-view"]'),
        'the empty view is not visible',
      );
    });

    test('direct navigation to home should work correctly', async function (assert) {
      await visit('/content-change-navigation/home');
      assertIonPageVisible('content-nav-home');
      assert.true(isVisible('[data-testid="home-content"]'));
    });

    test('direct navigation to list should work correctly', async function (assert) {
      await visit('/content-change-navigation/list');
      assertIonPageVisible('list-page');
      assert.true(
        findByText('ion-label', 'Item 1').checkVisibility({
          opacityProperty: true,
        }),
      );
    });

    // e2e/playwright/content-change-navigation.spec.ts

    test('clearing content then navigating away should preserve cleared state on revisit', async function (assert) {
      await visit('/content-change-navigation');
      assertIonPageVisible('content-nav-home');

      await click('[data-testid="go-to-list"]');
      assertIonPageVisible('list-page');
      assert.strictEqual(itemCount(), 3);

      await click('[data-testid="clear-and-navigate"]');
      assertIonPageVisible('content-nav-home');

      await click('[data-testid="go-to-list"]');
      assertIonPageVisible('list-empty-page');
      assert.true(isVisible('[data-testid="empty-view"]'));
    });

    test('browser back should preserve React state of the leaving view', async function (assert) {
      await visit('/content-change-navigation');
      assertIonPageVisible('content-nav-home');

      await click('[data-testid="go-to-list"]');
      assertIonPageVisible('list-page');
      assert.strictEqual(itemCount(), 3);

      await click('[data-testid="clear-and-navigate"]');
      assertIonPageVisible('content-nav-home');

      await browserBack();
      assert.strictEqual(currentURL(), '/content-change-navigation/list');
      assertIonPageVisible('list-empty-page');
      assert.true(isVisible('[data-testid="empty-view"]'));
      assert.dom('ion-item').doesNotExist();
    });

    test('browser forward should restore list view after back', async function (assert) {
      await visit('/content-change-navigation');
      assertIonPageVisible('content-nav-home');

      await click('[data-testid="go-to-list"]');
      assertIonPageVisible('list-page');
      assert.strictEqual(itemCount(), 3);

      await browserBack();
      assert.strictEqual(currentURL(), '/content-change-navigation/home');
      assertIonPageVisible('content-nav-home');

      await browserForward();
      assert.strictEqual(currentURL(), '/content-change-navigation/list');
      assertIonPageVisible('list-page');
      assert.strictEqual(itemCount(), 3);
    });
  },
);
