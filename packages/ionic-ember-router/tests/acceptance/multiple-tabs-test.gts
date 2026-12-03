/** Port of `react-router/test/base/tests/e2e/specs/multiple-tabs.cy.js` (issue 21336). */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageVisible,
  ionMenuClick,
  ionMenuNav,
  ionTabClick,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { multipleTabs } from '../helpers/react-app/small.gts';

module('multiple-tabs | Multiple Tabs', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, multipleTabs);
  });

  test('/multiple-tabs > PageA should be visible', async function () {
    await visit('/multiple-tabs');
    assertIonPageVisible('PageA');
  });

  test('/multiple-tabs > Page B Tab, PageB should be visible', async function () {
    await visit('/multiple-tabs');
    assertIonPageVisible('PageA');
    await ionTabClick('Page B');
    assertIonPageVisible('PageB');
  });

  test('/multiple-tabs > Menu > Tab 2, Page C should be visible', async function () {
    await visit('/multiple-tabs');
    assertIonPageVisible('PageA');
    await ionMenuClick();
    await ionMenuNav('Tab 2');
    assertIonPageVisible('PageC');
  });

  test('/multiple-tabs > Page B Tab > Menu > Tab 2, Page D, Menu > Tab 1, Page A should be visible', async function () {
    await visit('/multiple-tabs');
    assertIonPageVisible('PageA');
    await ionTabClick('Page B');
    assertIonPageVisible('PageB');
    await ionMenuClick();
    await ionMenuNav('Tab 2');
    assertIonPageVisible('PageC');
    await ionTabClick('Page D');
    assertIonPageVisible('PageD');
    await ionMenuClick();
    await ionMenuNav('Tab 1');
    assertIonPageVisible('PageA');
  });
});
