/**
 * Port of the routed tier-A rows of `@ionic/react`'s `react/test/base/tests/e2e/specs/tabs/tabs.cy.ts` (issue 30448).
 * The rows without an outlet are integration tests of `ionic-ember`.
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { setupApp } from '../helpers/react-app/index.gts';
import {
  reactTabs,
  tabsSimilarPrefixes,
} from '../helpers/react-app/react-tabs.gts';

function isVisible(selector: string): boolean {
  const el = document.querySelector(selector);
  return (
    !!el &&
    el.checkVisibility({ opacityProperty: true, visibilityProperty: true })
  );
}

module('tabs-basic | IonTabs > Similar Route Prefixes', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, tabsSimilarPrefixes);
  });

  test('should select the correct tab when routes have similar prefixes', async function (assert) {
    await visit('/tabs-similar-prefixes/home2');
    assert.true(isVisible('[data-testid="home2-content"]'));
    assert.dom('[data-testid="home2-tab"]').hasClass('tab-selected');
    assert.dom('[data-testid="home-tab"]').doesNotHaveClass('tab-selected');
  });

  test('should select the correct tab when navigating via tab buttons', async function (assert) {
    await visit('/tabs-similar-prefixes/home');
    assert.dom('[data-testid="home-tab"]').hasClass('tab-selected');
    assert.dom('[data-testid="home2-tab"]').doesNotHaveClass('tab-selected');

    await click('[data-testid="home2-tab"]');
    assert.dom('[data-testid="home2-tab"]').hasClass('tab-selected');
    assert.dom('[data-testid="home-tab"]').doesNotHaveClass('tab-selected');

    await click('[data-testid="home3-tab"]');
    assert.dom('[data-testid="home3-tab"]').hasClass('tab-selected');
    assert.dom('[data-testid="home-tab"]').doesNotHaveClass('tab-selected');
    assert.dom('[data-testid="home2-tab"]').doesNotHaveClass('tab-selected');
  });

  test('should select the correct tab when directly navigating to home3', async function (assert) {
    await visit('/tabs-similar-prefixes/home3');
    assert.true(isVisible('[data-testid="home3-content"]'));
    assert.dom('[data-testid="home3-tab"]').hasClass('tab-selected');
    assert.dom('[data-testid="home-tab"]').doesNotHaveClass('tab-selected');
    assert.dom('[data-testid="home2-tab"]').doesNotHaveClass('tab-selected');
  });
});

module('tabs-basic | IonTabs > With IonRouterOutlet', function (hooks) {
  setupApplicationTest(hooks);
  const calls: string[] = [];
  hooks.beforeEach(async function (this: TestContext) {
    calls.length = 0;
    // `window.alert('Tab was clicked')`, recorded instead of shown.
    setupApp(
      this,
      reactTabs(() => calls.push('Tab was clicked')),
    );
    await visit('/tabs/tab1');
  });

  test('should handle onClick handlers on IonTabButton', async function (assert) {
    await click('ion-tab-button#tab-button-tab1');
    assert.deepEqual(calls, ['Tab was clicked']);
  });
});
