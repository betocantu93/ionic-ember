/**
 * Port of `react/test/base/tests/e2e/specs/overlay-components/IonModalSheetChildRoute.cy.ts` (issue 30700): a
 * sheet modal with `showBackdrop=false` in a child route must not block the parent page. Cypress's `click()`
 * fails on a covered element; `clickable` checks the same before each click.
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, waitUntil } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { setupApp } from '../helpers/react-app/index.gts';
import { modalSheetChildRoute } from '../helpers/react-app/react-package.gts';

/** The element at the button's centre is the button or inside it, so a real pointer would hit it. */
function assertClickable(assert: Assert, selector: string): void {
  const el = document.querySelector(selector)!;
  const rect = el.getBoundingClientRect();
  const hit = document.elementFromPoint(
    rect.left + rect.width / 2,
    rect.top + rect.height / 2,
  );
  assert.true(
    !!hit &&
      (el === hit || el.contains(hit) || el.shadowRoot?.contains(hit) === true),
    `${selector} is not covered (hit ${hit?.tagName.toLowerCase()})`,
  );
}

async function clickable(assert: Assert, selector: string): Promise<void> {
  assertClickable(assert, selector);
  await click(selector);
}

module(
  'modal-sheet-child-route | IonModal: Sheet in Child Route with Nested Routing',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(async function (this: TestContext) {
      setupApp(this, modalSheetChildRoute);
      await visit('/overlay-components/modal-sheet-child-route/child');
    });

    const modalShown = () =>
      waitUntil(() => document.querySelector('ion-modal.show-modal'));

    test('should render parent content and child modal', async function (assert) {
      assert.dom('#increment-btn').exists();
      assert.dom('#decrement-btn').exists();
      assert.dom('#background-action-count').hasText('0');
      await modalShown();
      assert.dom('ion-modal.show-modal').exists();
      assert.dom('#modal-content-loaded').exists();
    });

    test('should allow interacting with parent content while modal is open in child route', async function (assert) {
      // Wait for modal to be presented
      await modalShown();

      // Click the increment button in the parent content
      await clickable(assert, '#increment-btn');
      assert.dom('#background-action-count').hasText('1');
    });

    test('should allow multiple interactions with parent content while modal is open', async function (assert) {
      await modalShown();

      await clickable(assert, '#increment-btn');
      await clickable(assert, '#increment-btn');
      assert.dom('#background-action-count').hasText('2');

      await clickable(assert, '#decrement-btn');
      assert.dom('#background-action-count').hasText('1');
    });
  },
);
