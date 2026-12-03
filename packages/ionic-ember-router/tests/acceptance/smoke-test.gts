/** Port of `react-router/test/base/src/App.test.tsx`: the whole test app renders. */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { setupApp } from '../helpers/react-app/index.gts';
import { ALL_FEATURES } from '../helpers/react-app/all.ts';

module('smoke', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, ...ALL_FEATURES);
  });

  test('renders without crashing', async function (assert) {
    await visit('/');
    assert.dom('ion-app').exists();
    assert.dom('.ion-page[data-pageid="home"]').exists();
  });
});
