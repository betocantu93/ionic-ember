/** Port of `react-router/test/base/tests/e2e/playwright/direction-none-lifecycle.spec.ts` (issue 31479). */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageVisible,
  lifecycleLog,
  type LifecycleLog,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { directionNoneBack } from '../helpers/react-app/small.gts';

/** The page's own `pushLifecycleEvent('a:...')` / `('b:...')` hooks. */
const PAGES: Record<string, string> = {
  'direction-none-page-a': 'a',
  'direction-none-page-b': 'b',
};

function events(log: LifecycleLog): string[] {
  return log.entries
    .map((e) => e.split(':') as [string, string])
    .filter(([id]) => id in PAGES)
    .map(([id, name]) => `${PAGES[id]}:${name}`);
}

module(
  'direction-none-lifecycle | routerDirection="none" lifecycle events',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      setupApp(this, directionNoneBack);
    });

    const expectedEvents = [
      'a:ionViewWillLeave',
      'b:ionViewWillEnter',
      'b:ionViewDidEnter',
      'a:ionViewDidLeave',
    ];

    async function goToPageA(): Promise<LifecycleLog> {
      await visit('/direction-none-back/a');
      assertIonPageVisible('direction-none-page-a');
      return lifecycleLog();
    }

    test('should fire enter and leave events on a routerDirection="none" navigation', async function (assert) {
      const log = await goToPageA();

      await click('#go-none');
      assertIonPageVisible('direction-none-page-b');

      assert.deepEqual(events(log), expectedEvents);
    });

    test('should fire the same events for a forward navigation', async function (assert) {
      const log = await goToPageA();

      await click('#go-forward');
      assertIonPageVisible('direction-none-page-b');

      assert.deepEqual(events(log), expectedEvents);
    });
  },
);
