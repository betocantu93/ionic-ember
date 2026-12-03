/**
 * Port of `react-router/test/base/tests/e2e/playwright/nested-outlet2-revisit.spec.ts`: navigate from a nested
 * outlet child page to another nested outlet's child page, go back, then forward again. The two cases with the
 * back button check run in Playwright (`e2e/specs/nested-outlet2-revisit.spec.ts`).
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageVisible,
  browserBack,
  ionNav,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { nestedOutlet2 } from '../helpers/react-app/nested-outlet.gts';

module(
  'nested-outlet2-revisit | Nested outlet 2: revisit cross-outlet navigation',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      setupApp(this, nestedOutlet2);
    });

    test('should load list page on second forward navigation from welcome', async function (assert) {
      await visit('/nested-outlet2/home/welcome');
      assertIonPageVisible('welcome');

      // First navigation: Welcome -> List
      await ionNav('ion-item', 'Go to list from Welcome');
      assertIonPageVisible('list');
      assert.true(/nested-outlet2\/list/.test(currentURL()));

      // Go back to Welcome
      await browserBack();
      assert.true(currentURL().includes('nested-outlet2/home/welcome'));
      assertIonPageVisible('welcome');

      // Second navigation: Welcome -> List again
      await ionNav('ion-item', 'Go to list from Welcome');
      assertIonPageVisible('list');
      assert.true(/nested-outlet2\/list/.test(currentURL()));
    });
  },
);
