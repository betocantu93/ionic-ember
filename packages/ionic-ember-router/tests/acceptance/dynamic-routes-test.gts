/**
 * Port of `react-router/test/base/tests/e2e/specs/dynamic-routes.cy.js` (issue 21329). Routes cannot be added at
 * runtime in Ember (ROUTER-REQUIREMENTS R12), so the case that adds one is not here; the link to a route that was
 * never added lands on the `*path` fallback, React's path-less `<Route element={<Failed />}>`.
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { assertIonPageVisible, findByText } from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { dynamicRoutes } from '../helpers/react-app/cy.gts';

module('dynamic-routes | Dynamic Routes', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, dynamicRoutes);
  });

  test('/dynamic-routes/home loads directly', async function () {
    await visit('/dynamic-routes/home');
    assertIonPageVisible('dynamic-routes-home');
  });

  test('/dynamic-routes, when trying to navigate to a route that has not been added, it should fail', async function () {
    await visit('/dynamic-routes');
    assertIonPageVisible('dynamic-routes-home');
    await click(findByText('a', 'Take me to the newRoute'));
    assertIonPageVisible('dynamic-routes-failed');
  });
});
