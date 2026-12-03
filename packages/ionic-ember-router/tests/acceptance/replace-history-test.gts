/**
 * Port of `react-router/test/base/tests/e2e/playwright/replace-history.spec.ts`. The case with animations runs in
 * Playwright (`e2e/specs/replace-history.spec.ts`).
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageDoesNotExist,
  assertIonPageVisible,
  browserBack,
  browserForward,
  ionBackClick,
  ionNav,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { replaceAction } from '../helpers/react-app/small.gts';

const wait = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

module('replace-history | Replace History Entries', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, replaceAction);
  });

  /** home -> page1 -> push page2 -> replace page3 */
  async function toPage3(): Promise<void> {
    await visit('/');
    assertIonPageVisible('home');

    // Navigate to the replace-action test
    await ionNav('ion-item', 'Replace Action');
    assertIonPageVisible('page1');

    // Push to page2
    await click('#go-to-page2');
    assertIonPageVisible('page2');

    // Replace page2 with page3
    await click('#go-to-page3');
    assertIonPageVisible('page3');
    assertIonPageDoesNotExist('page2');
  }

  test('replace should not create duplicate history entries with browser back', async function (assert) {
    await toPage3();

    // Browser back from page3 -> page1 (page2 was replaced)
    await browserBack();
    assert.true(currentURL().includes('/replace-action/page1'));
    assertIonPageVisible('page1');

    // Browser back from page1 -> home, NOT page1 again
    await browserBack();
    assert.true(currentURL().includes('/'));
    assertIonPageVisible('home');
  });

  test('ionic back button after replace should not create duplicate history entries', async function (assert) {
    await toPage3();

    // Use the IonBackButton (not browser back) from page3
    await ionBackClick('page3');
    assertIonPageVisible('page1');
    assert.true(/\/replace-action\/page1/.test(currentURL()));

    // Browser back from page1 -> should go to home, NOT page1 again
    await browserBack();
    assert.false(currentURL().includes('/replace-action/page1'));
    assertIonPageVisible('home');
  });

  test('browser forward should work after going back from replaced page', async function (assert) {
    await toPage3();

    // Browser back -> page1
    await browserBack();
    assert.true(currentURL().includes('/replace-action/page1'));
    assertIonPageVisible('page1');

    // Browser forward -> page3 (forward history should be preserved)
    await browserForward();
    assertIonPageVisible('page3');
  });

  test('ionRouter.push with replace should not create duplicate history entries', async function (assert) {
    await toPage3();

    // Replace page3 back to page1 using ionRouter.push
    await click('#replace-to-page1');
    assertIonPageVisible('page1');
    assert.true(/\/replace-action\/page1/.test(currentURL()));

    // Browser back from page1 should go to home, NOT page1 again.
    await browserBack();
    assert.false(currentURL().includes('/replace-action'));
    assertIonPageVisible('home');
  });

  // Revisiting a Navigate-replace redirect route after the pop-preserve path kept the target view alive must not
  // unmount that view mid-transition.
  test('revisiting a navigate-replace redirect after back should keep target page mounted', async function () {
    await visit('/');
    assertIonPageVisible('home');

    await ionNav('ion-item', 'Replace Action');
    assertIonPageVisible('page1');

    await click('#go-to-page2');
    assertIonPageVisible('page2');

    await click('#go-to-page3');
    assertIonPageVisible('page3');

    await ionBackClick('page3');
    assertIonPageVisible('page1');

    await ionBackClick('page1');
    assertIonPageVisible('home');

    // Revisit the replace-action route. page1 was kept alive by pop-preserve and must survive the push-cleanup
    // path once the redirect re-enters it.
    await ionNav('ion-item', 'Replace Action');
    assertIonPageVisible('page1');

    // Wait past the 250ms unmount delay and assert page1 is still present.
    await wait(500);
    assertIonPageVisible('page1');
  });
});
