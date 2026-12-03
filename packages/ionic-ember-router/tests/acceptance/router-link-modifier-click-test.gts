/** Port of `react-router/test/base/tests/e2e/playwright/router-link-modifier-click.spec.ts` (issue 26394). */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageDoesNotExist,
  assertIonPageVisible,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { routerLinkModifierClick } from '../helpers/react-app/playwright.gts';

const wait = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

module(
  'router-link-modifier-click | Router Link Modifier Click',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      setupApp(this, routerLinkModifierClick);
    });

    test('normal click should trigger SPA navigation', async function () {
      await visit('/router-link-modifier-click');
      assertIonPageVisible('router-link-modifier-click');

      await click('#nav-to-target');

      assertIonPageVisible('router-link-modifier-click-target');
    });

    for (const [name, modifier] of [
      ['meta', { metaKey: true }],
      ['ctrl', { ctrlKey: true }],
      ['shift', { shiftKey: true }],
    ] as const) {
      test(`${name}+click should not trigger SPA navigation on the current page`, async function () {
        await visit('/router-link-modifier-click');
        assertIonPageVisible('router-link-modifier-click');

        await click('#nav-to-target', modifier);
        await wait(500);

        // The current page should NOT have navigated to the target via SPA
        assertIonPageVisible('router-link-modifier-click');
        assertIonPageDoesNotExist('router-link-modifier-click-target');
      });
    }
  },
);
