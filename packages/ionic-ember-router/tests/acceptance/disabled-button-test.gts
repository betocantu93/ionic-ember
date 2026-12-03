/** Port of `react-router/test/base/tests/e2e/playwright/disabled-button.spec.ts` (issue 27930). */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, settled, waitUntil } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { assertIonPageVisible } from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { disabledButton } from '../helpers/react-app/playwright.gts';

function button(selector: string): HTMLIonButtonElement {
  return document.querySelector(selector) as HTMLIonButtonElement;
}

/** The native `<button>` ion-button renders in its shadow root. */
async function nativeButton(selector: string): Promise<HTMLButtonElement> {
  const host = button(selector);
  await waitUntil(() => host.shadowRoot?.querySelector('button'));
  return host.shadowRoot!.querySelector('button')!;
}

module(
  'disabled-button | IonButton disabled boolean attribute',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(async function (this: TestContext) {
      setupApp(this, disabledButton);
      await visit('/disabled-button');
      assertIonPageVisible('disabled-button');
    });

    test('disabled={false} should not render a disabled attribute', async function (assert) {
      const el = button('#btn-false');
      assert.false(el.disabled);
      assert.dom(el).doesNotHaveAttribute('disabled');
      // The inner native button must be interactive.
      assert.false((await nativeButton('#btn-false')).disabled);
    });

    test('disabled={true} should render a disabled, non-interactive button', async function (assert) {
      const el = button('#btn-true');
      assert.true(el.disabled);
      assert.dom(el).hasAttribute('disabled', '');
      assert.true((await nativeButton('#btn-true')).disabled);
    });

    test('aria-expanded={false} should be preserved (meaningful, not a boolean attribute)', async function (assert) {
      // ion-button relocates aria-* from the host onto its inner native button.
      assert
        .dom(await nativeButton('#btn-aria'))
        .hasAttribute('aria-expanded', 'false');
    });

    test('toggling disabled false -> true should disable the button', async function (assert) {
      const el = button('#btn-toggle');
      assert.dom(el).doesNotHaveAttribute('disabled');

      await click('#btn-do-toggle');
      await settled();

      assert.dom(el).hasAttribute('disabled', '');
      assert.true(el.disabled);
    });
  },
);
