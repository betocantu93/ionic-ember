/** Port of `react-router/test/base/tests/e2e/specs/dynamic-ionpage-classnames.cy.js` (issue 22631). */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { assertIonPageVisible, findByText, ionNav } from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { dynamicIonpageClassnames } from '../helpers/react-app/misc.gts';

module(
  'dynamic-ionpage-classnames | Dynamic IonPage Classnames',
  function (hooks) {
    setupApplicationTest(hooks);
    hooks.beforeEach(function (this: TestContext) {
      setupApp(this, dynamicIonpageClassnames);
    });

    test('/dynamic-ionpage-classnames, when a class is added to an IonPage, the class should be applied to the element and the page should still be visible', async function (assert) {
      await visit('/dynamic-ionpage-classnames');
      assertIonPageVisible('dynamic-ionpage-classnames');
      assert.dom('.initial-class').exists();

      await click(findByText('button', 'Add Class'));
      assert.dom('.other-class').exists();
      assertIonPageVisible('dynamic-ionpage-classnames');
    });

    test('should preserve framework-added classes like can-go-back when className prop changes', async function (assert) {
      const page = '[data-pageid="dynamic-ionpage-classnames"]';
      await visit('/');
      assertIonPageVisible('home');
      await ionNav('ion-item', 'Dynamic IonPage Classnames');
      assertIonPageVisible('dynamic-ionpage-classnames');

      assert.dom(page).hasClass('initial-class');
      assert.dom(page).hasClass('can-go-back');

      await click(findByText('button', 'Add Class'));
      assert.dom(page).hasClass('other-class');
      assert.dom(page).doesNotHaveClass('initial-class');
      assert.dom(page).hasClass('can-go-back');
      assertIonPageVisible('dynamic-ionpage-classnames');
    });
  },
);
