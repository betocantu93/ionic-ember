/** Port of `react-router/test/base/tests/e2e/specs/stale-view-cleanup.cy.js`. */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { setupApp } from '../helpers/react-app/index.gts';
import { staleViewCleanup } from '../helpers/react-app/misc.gts';

module('stale-view-cleanup | Stale View Cleanup', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, staleViewCleanup);
  });

  test('should clean up stale non-IonPage view after navigating to another non-IonPage view', async function (assert) {
    await visit('/stale-view-cleanup/non-ionpage');
    assert.dom('[data-testid="non-ionpage-source"]').exists();

    await click('#go-to-target');
    assert.dom('[data-testid="target-loaded"]').exists();
    assert.dom('[data-testid="non-ionpage-source"]').doesNotExist();
  });
});
