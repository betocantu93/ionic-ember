/**
 * Port of `react-router/test/base/tests/e2e/specs/tab-context.cy.js`. `useContext(IonTabsContext)` is the context
 * `<IonTabs as |tabs|>` yields.
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { assertIonPageVisible, ionNav } from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { tabContext } from '../helpers/react-app/cy.gts';
import { assertSomeContains } from '../helpers/contains.ts';

/*
  This spec tests the IonTabsContext API
*/
module('tab-context | Tab Context', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, tabContext);
  });

  test('/tab-context > Go to tab2 > should be on tab2', async function (assert) {
    await visit('/tab-context');
    assertIonPageVisible('tab1');
    assertSomeContains(assert, 'div', 'Page: tab1');
    await ionNav('ion-button', 'Go to tab2');
    assertIonPageVisible('tab2');
    assertSomeContains(assert, 'div', 'Page: tab2');
  });

  test('/tab-context/tab1 > Go to tab1 > should be on tab1', async function (assert) {
    await visit('/tab-context/tab2');
    assertIonPageVisible('tab2');
    assertSomeContains(assert, 'div', 'Page: tab2');
    await ionNav('ion-button', 'Go to tab1');
    assertIonPageVisible('tab1');
    assertSomeContains(assert, 'div', 'Page: tab1');
  });
});
