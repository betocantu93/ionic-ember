/** Port of `react-router/test/base/tests/e2e/playwright/replace-params.spec.ts` (issues 25640, 31815). */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageDoesNotExist,
  assertIonPageVisible,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { replaceParams } from '../helpers/react-app/replace.gts';

const wait = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));
const text = (selector: string) =>
  document.querySelector(selector)?.textContent?.trim();

module('replace-params | Replace Params', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, replaceParams);
  });

  test('replaced views with params should be unmounted and fresh on revisit', async function (assert) {
    await visit('/replace-params/step1');
    assertIonPageVisible('replace-params-step1');

    await click('#go-step2-first');
    assertIonPageVisible('replace-params-step2');
    assert.dom('[data-testid="step2-param"]').hasText('first');

    await click('#go-step3');
    assertIonPageVisible('replace-params-step3');
    assert.dom('[data-testid="step3-param"]').hasText('first');

    // Record mount ID to verify we get a fresh component later
    const firstMountId = text('[data-testid="step3-mount-id"]');

    await click('#go-step4');
    assertIonPageVisible('replace-params-step4');

    await click('#go-to-step1');
    assertIonPageVisible('replace-params-step1');

    await click('#go-step2-second');

    // Wait for the old page to go away before validating there's only one
    assert
      .dom('[data-pageid="replace-params-step2"].ion-page-hidden')
      .doesNotExist();
    assertIonPageVisible('replace-params-step2');
    assert.dom('[data-testid="step2-param"]').hasText('second');

    // Wait for previously replaced views to be fully removed from the DOM
    assertIonPageDoesNotExist('replace-params-step4');
    assertIonPageDoesNotExist('replace-params-step3');

    // Critical assertion: step3 should show 'second' params, not stale 'first'
    await click('#go-step3');
    assertIonPageVisible('replace-params-step3');
    assert.dom('[data-testid="step3-param"]').hasText('second');

    // Verify it's a fresh component instance, not the cached one
    const secondMountId = text('[data-testid="step3-mount-id"]');
    assert.notStrictEqual(secondMountId, firstMountId);
  });

  test('should keep the old view mounted and show a fresh one when the old params are still in history', async function (assert) {
    await visit('/replace-params/step1');
    assertIonPageVisible('replace-params-step1');

    await click('#go-step2-first');
    assertIonPageVisible('replace-params-step2');
    await click('#go-step3');
    assertIonPageVisible('replace-params-step3');
    const firstMountId = text('[data-testid="step3-mount-id"]');

    await click('#go-step4');
    assertIonPageVisible('replace-params-step4');

    // A plain push keeps step3/first in the back history
    await click('#push-to-step1');
    assertIonPageVisible('replace-params-step1');

    await click('[data-pageid="replace-params-step1"] #go-step2-second');
    const visibleStep2 =
      '[data-pageid="replace-params-step2"]:not(.ion-page-hidden)';
    assert.dom(`${visibleStep2} [data-testid="step2-param"]`).hasText('second');
    await click(`${visibleStep2} #go-step3`);

    const visibleStep3 =
      '[data-pageid="replace-params-step3"]:not(.ion-page-hidden)';
    assert.dom(`${visibleStep3} [data-testid="step3-param"]`).hasText('second');
    assert
      .dom(`${visibleStep3} [data-testid="step3-mount-id"]`)
      .doesNotHaveTextContaining(firstMountId!);

    // Wait past the deferred unmount so a pending cleanup has run.
    await wait(500);
    assert.dom('[data-pageid="replace-params-step3"]').exists({ count: 2 });
    const hiddenStep3 = '[data-pageid="replace-params-step3"].ion-page-hidden';
    assert.dom(`${hiddenStep3} [data-testid="step3-param"]`).hasText('first');
    assert.dom(hiddenStep3).hasAttribute('aria-hidden', 'true');
  });

  test('simple replace chain should clean up replaced views', async function () {
    await visit('/replace-params/step1');
    assertIonPageVisible('replace-params-step1');

    await click('#go-step2-first');
    assertIonPageVisible('replace-params-step2');
    assertIonPageDoesNotExist('replace-params-step1');

    await click('#go-step3');
    assertIonPageVisible('replace-params-step3');
    assertIonPageDoesNotExist('replace-params-step2');
  });
});
