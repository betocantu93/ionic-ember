/** Port of `react-router/test/base/tests/e2e/playwright/stale-register.spec.ts` (issue 31696). */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { assertIonPageVisible } from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import {
  staleRegisterCatchAll,
  staleRegisterNoCatchAll,
} from '../helpers/react-app/playwright.gts';

const wait = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

for (const { base, label, feature } of [
  {
    base: '/stale-register',
    label: 'with a catch-all sibling',
    feature: staleRegisterCatchAll,
  },
  {
    base: '/stale-register-no-catch-all',
    label: 'without a catch-all sibling',
    feature: staleRegisterNoCatchAll,
  },
]) {
  module(
    `stale-register | page that mounts during navigation, ${label}`,
    function (hooks) {
      setupApplicationTest(hooks);
      hooks.beforeEach(function (this: TestContext) {
        setupApp(this, feature);
      });

      test('should show the join page after each logout', async function () {
        await visit(`${base}/join`);
        assertIonPageVisible('stale-register-join');

        for (let i = 0; i < 3; i++) {
          await click('[data-testid="log-in"]');
          assertIonPageVisible('stale-register-verify');

          await click('[data-testid="log-out"]');
          assertIonPageVisible('stale-register-join');
        }

        // The page used to be hidden a render after it appeared, so check it stays visible.
        await wait(500);
        assertIonPageVisible('stale-register-join');
      });
    },
  );
}
