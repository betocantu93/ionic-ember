/**
 * Port of `react-router/test/base/tests/e2e/playwright/splat-sibling.spec.ts` (issue 31477). The swipe-back case is
 * in `e2e/specs/splat-sibling.spec.ts`.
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
import { setupApp } from '../helpers/react-app/index.gts';
import { splatSibling } from '../helpers/react-app/playwright.gts';

module(
  'splat-sibling | splat route with a more specific sibling',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      setupApp(this, splatSibling);
    });

    test('keeps the splat page mounted behind a pushed sibling', async function (assert) {
      await visit('/splat-sibling');
      assertIonPageVisible('splat-sibling-home');

      await click('[data-testid="open-detail"]');

      assertIonPageVisible('splat-sibling-detail');
      assert.dom('[data-testid="detail-id"]').hasText('12');
      assertIonPageHidden('splat-sibling-home');
    });

    test('restores the same splat page with its state on back', async function (assert) {
      await visit('/splat-sibling');
      assertIonPageVisible('splat-sibling-home');

      await click('[data-testid="increment"]');
      await click('[data-testid="increment"]');
      await click('[data-testid="increment"]');
      assert.dom('[data-testid="count"]').hasText('3');

      await click('[data-testid="open-detail"]');
      assertIonPageVisible('splat-sibling-detail');

      await ionBackClick('splat-sibling-detail');

      assertIonPageVisible('splat-sibling-home');
      assert.dom('[data-testid="count"]').hasText('3');
    });
  },
);
