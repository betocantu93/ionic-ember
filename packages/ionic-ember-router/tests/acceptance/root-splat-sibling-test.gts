/**
 * Port of `react-router/test/base/tests/e2e/playwright/root-splat-sibling.spec.ts` (issue 31477). React serves the
 * app under `/root-splat-sibling`; here it is its own app at the root. The swipe-back case is in
 * `e2e/specs/root-splat-sibling.spec.ts`.
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageHidden,
  assertIonPageVisible,
  ionBackClick,
} from '#src/test-support.ts';
import { setupRootSplatSiblingApp } from '../helpers/react-app/root-splat-sibling.gts';

const TABS_PAGE = 'div.ion-page[data-pageid="root-splat-sibling-tabs"]';

module(
  'root-splat-sibling | root splat route with a more specific sibling',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      setupRootSplatSiblingApp(this);
    });

    test('keeps the root splat tabs mounted behind a pushed sibling', async function (assert) {
      await visit('/feed');
      assertIonPageVisible('root-splat-sibling-tabs');
      assertIonPageVisible('root-splat-sibling-feed');

      await click('[data-testid="open-detail"]');

      assertIonPageVisible('root-splat-sibling-detail');
      assert.dom('[data-testid="detail-id"]').hasText('12');

      // The tabs are the page underneath, so they stay in the DOM and are just hidden.
      assertIonPageHidden('root-splat-sibling-tabs');
      assert.dom('ion-tabs').exists({ count: 1 });
    });

    test('reveals the same tabs page with its state on back', async function (assert) {
      await visit('/feed');
      assertIonPageVisible('root-splat-sibling-feed');

      // Pins the default spelling, so inverting the ternary fails here and not only in the bare test.
      assert.dom(TABS_PAGE).hasAttribute('data-splat', '/*');
      const originalInstance = document
        .querySelector(TABS_PAGE)!
        .getAttribute('data-instance')!;

      await click('[data-testid="increment"]');
      await click('[data-testid="increment"]');
      assert.dom('[data-testid="count"]').hasText('2');

      await click('[data-testid="open-detail"]');
      assertIonPageVisible('root-splat-sibling-detail');

      await ionBackClick('root-splat-sibling-detail');

      assertIonPageVisible('root-splat-sibling-tabs');
      assertIonPageVisible('root-splat-sibling-feed');
      // A replacement page would carry a fresh instance id and a counter back at 0.
      assert.dom(TABS_PAGE).hasAttribute('data-instance', originalInstance);
      assert.dom('[data-testid="count"]').hasText('2');
    });

    // A bare "*" fails differently from "/*" in React. Ember has one spelling, so this runs the same flow again.
    test('keeps a bare "*" container mounted and restores it on back', async function (assert) {
      await visit('/feed?splat=bare');
      assertIonPageVisible('root-splat-sibling-feed');

      assert.dom(TABS_PAGE).hasAttribute('data-splat', '*');
      const originalInstance = document
        .querySelector(TABS_PAGE)!
        .getAttribute('data-instance')!;

      await click('[data-testid="increment"]');
      assert.dom('[data-testid="count"]').hasText('1');

      await click('[data-testid="open-detail"]');
      assertIonPageVisible('root-splat-sibling-detail');
      assertIonPageHidden('root-splat-sibling-tabs');

      await ionBackClick('root-splat-sibling-detail');

      assertIonPageVisible('root-splat-sibling-tabs');
      assert.dom(TABS_PAGE).hasAttribute('data-instance', originalInstance);
      assert.dom('[data-testid="count"]').hasText('1');
    });

    // Revealing the container isn't enough on its own, the tabs underneath have to still route after back.
    test('leaves the revealed container routable through its tab bar', async function (assert) {
      await visit('/feed');
      assertIonPageVisible('root-splat-sibling-feed');

      await click('[data-testid="increment"]');
      assert.dom('[data-testid="count"]').hasText('1');

      await click('[data-testid="open-detail"]');
      assertIonPageVisible('root-splat-sibling-detail');

      await ionBackClick('root-splat-sibling-detail');
      assertIonPageVisible('root-splat-sibling-feed');

      await click('[data-testid="tab-profile"]');
      assertIonPageVisible('root-splat-sibling-profile');
      assert.dom('[data-testid="profile-content"]').isVisible();

      await click('[data-testid="tab-feed"]');
      assertIonPageVisible('root-splat-sibling-feed');
      // Tabs keep their pages mounted, so the counter survives the round trip too.
      assert.dom('[data-testid="count"]').hasText('1');
    });
  },
);
