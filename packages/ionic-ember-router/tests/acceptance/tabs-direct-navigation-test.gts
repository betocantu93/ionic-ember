/** Port of `react/test/base/tests/e2e/specs/components/tabs-direct-navigation.cy.ts`. */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { setupApp } from '../helpers/react-app/index.gts';
import { tabsDirectNavigation } from '../helpers/react-app/react-package.gts';

module('tabs-direct-navigation | Tabs Direct Navigation', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, tabsDirectNavigation);
  });

  for (const tab of ['home', 'radio', 'library', 'search']) {
    test(`should select the correct tab when navigating directly to ${tab} route`, async function (assert) {
      await visit(`/tabs-direct-navigation/${tab}`);
      assert.dom(`[data-testid="${tab}-tab"]`).hasClass('tab-selected');
      assert.dom(`[data-testid="${tab}-content"]`).isVisible();
    });
  }

  test('should update tab selection when navigating between tabs', async function (assert) {
    await visit('/tabs-direct-navigation/home');
    assert.dom('[data-testid="home-tab"]').hasClass('tab-selected');
    await click('[data-testid="radio-tab"]');
    assert.dom('[data-testid="radio-tab"]').hasClass('tab-selected');
    assert.dom('[data-testid="home-tab"]').doesNotHaveClass('tab-selected');
    assert.dom('[data-testid="radio-content"]').isVisible();
  });
});
