/** Port of `react-router/test/base/tests/e2e/playwright/outlet-unmount-before-ready.spec.ts` (issue 31513). */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, settled } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { assertIonPageVisible } from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { outletUnmountBeforeReady } from '../helpers/react-app/playwright.gts';

module(
  'outlet-unmount-before-ready | Outlet Unmount Before Ready',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      setupApp(this, outletUnmountBeforeReady);
    });

    test('should not throw when an ionPage outlet unmounts before it is ready', async function (assert) {
      // Playwright's `pageerror`: uncaught errors and unhandled rejections.
      const errors: string[] = [];
      const onError = (event: ErrorEvent) => errors.push(event.message);
      const onRejection = (event: PromiseRejectionEvent) =>
        errors.push(String(event.reason));
      window.addEventListener('error', onError);
      window.addEventListener('unhandledrejection', onRejection);
      try {
        await visit('/outlet-unmount-before-ready');
        assertIonPageVisible('outlet-unmount-before-ready');

        for (let attempt = 1; attempt <= 3; attempt++) {
          await click('#mount-transient-outlet');
          assert.dom('#attempts').hasText(String(attempt));
        }

        // Give the async ready callback time to fire.
        await new Promise((resolve) => setTimeout(resolve, 500));
        await settled();

        assert.deepEqual(errors, []);
        assertIonPageVisible('outlet-unmount-before-ready');
      } finally {
        window.removeEventListener('error', onError);
        window.removeEventListener('unhandledrejection', onRejection);
      }
    });
  },
);
