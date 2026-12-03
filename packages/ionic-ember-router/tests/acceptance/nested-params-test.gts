/**
 * Port of `react-router/test/base/tests/e2e/specs/nested-params.cy.js` and `e2e/playwright/nested-params.spec.ts`.
 * The three layout checks ("no visual overlap", "no nested scrollbars") are tier E and not ported.
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageVisible,
  browserBack,
  browserForward,
  ionNav,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { nestedParams } from '../helpers/react-app/nested-params.gts';
import { trackPeakMatchCount } from '../helpers/peak.ts';

/** `cy.get(selector)` for an id that hidden pages may also have: the one in a shown page. */
function shown(selector: string): HTMLElement {
  const all = Array.from(document.querySelectorAll<HTMLElement>(selector));
  const el =
    all.find(
      (e) =>
        !e.closest('.ion-page-hidden') && !e.closest('.ion-page-invisible'),
    ) ?? all[0];
  if (!el) throw new Error(`no ${selector}`);
  return el;
}

const LAYOUT = '[data-testid="user-layout-param"]';
const DETAILS = '[data-testid="user-details-param"]';
const SETTINGS = '[data-testid="user-settings-param"]';

module('nested-params | Nested Params', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, nestedParams);
  });

  test('/nested-params > Landing page should be visible', async function () {
    await visit('/nested-params');
    assertIonPageVisible('nested-params-landing');
  });

  test('/nested-params > Navigate to user details > Params should be available', async function (assert) {
    await visit('/nested-params');
    assertIonPageVisible('nested-params-landing');

    await click('#go-to-user-42');
    assert.dom(LAYOUT).includesText('Layout sees user: 42');
    assert.dom(DETAILS).includesText('Details view user: 42');
  });

  test('/nested-params > Navigate between sibling routes > Params should be maintained', async function (assert) {
    await visit('/nested-params');
    assertIonPageVisible('nested-params-landing');

    await click('#go-to-user-42');
    assert.dom(LAYOUT).includesText('Layout sees user: 42');
    assert.dom(DETAILS).includesText('Details view user: 42');

    await click(shown('#go-to-settings'));
    assert.dom(LAYOUT).includesText('Layout sees user: 42');
    assert.dom(SETTINGS).includesText('Settings view user: 42');

    await ionNav('ion-button', 'Back to Details');
    assert.dom(LAYOUT).includesText('Layout sees user: 42');
    assert.dom(DETAILS).includesText('Details view user: 42');
  });

  test('/nested-params > Direct navigation to nested route > Params should be available', async function (assert) {
    await visit('/nested-params/user/123/settings');
    assert.dom(LAYOUT).includesText('Layout sees user: 123');
    assert.dom(SETTINGS).includesText('Settings view user: 123');
  });

  test('/nested-params > Deep link to child then navigate to landing > Landing should show correctly', async function (assert) {
    await visit('/nested-params/user/42/details');
    assert.dom(DETAILS).includesText('Details view user: 42');

    await click('#back-to-landing');
    assertIonPageVisible('nested-params-landing');

    const userPages = document.querySelectorAll(
      '[data-pageid^="nested-params-user-"]',
    );
    assert.ok(userPages.length > 0);
    for (const page of userPages) assert.dom(page).hasClass('ion-page-hidden');
  });

  test('/nested-params > Deep link then navigate to landing and back > Round-trip should work', async function (assert) {
    await visit('/nested-params/user/42/details');
    assert.dom(DETAILS).includesText('Details view user: 42');

    await click('#back-to-landing');
    assertIonPageVisible('nested-params-landing');

    await click('#go-to-user-42');
    assert.dom(shown(DETAILS)).includesText('Details view user: 42');
    assert.dom(shown(LAYOUT)).includesText('Layout sees user: 42');
  });

  test('/nested-params > Navigate to user, back, forward, back > Pages should not persist', async function (assert) {
    await visit('/nested-params');
    assertIonPageVisible('nested-params-landing');

    await click('#go-to-user-99');
    assert.dom(LAYOUT).includesText('Layout sees user: 99');

    await browserBack();
    assert.strictEqual(currentURL(), '/nested-params');
    assertIonPageVisible('nested-params-landing');

    await browserForward();
    assert.strictEqual(currentURL(), '/nested-params/user/99/details');
    assert.dom(LAYOUT).includesText('Layout sees user: 99');

    await browserBack();
    assertIonPageVisible('nested-params-landing');
    assert.dom(LAYOUT).doesNotExist();
  });

  test('/nested-params > Different users should have different params', async function (assert) {
    await visit('/nested-params');
    assertIonPageVisible('nested-params-landing');

    await click('#go-to-user-42');
    assert.dom(LAYOUT).includesText('Layout sees user: 42');
    assert.dom(DETAILS).includesText('Details view user: 42');

    await browserBack();
    assertIonPageVisible('nested-params-landing');

    await click('#go-to-user-99');
    assert.dom(shown(LAYOUT)).includesText('Layout sees user: 99');
    assert.dom(shown(DETAILS)).includesText('Details view user: 99');
  });

  test('/nested-params > Full back navigation from sibling routes to root > Root page should show', async function (assert) {
    await visit('/');
    assertIonPageVisible('home');

    await ionNav('ion-item', 'Nested Params');
    assertIonPageVisible('nested-params-landing');

    await click('#go-to-user-99');
    assert.dom(LAYOUT).includesText('Layout sees user: 99');
    assert.dom(DETAILS).includesText('Details view user: 99');

    await click(shown('#go-to-settings'));
    assert.dom(SETTINGS).includesText('Settings view user: 99');

    await ionNav('ion-button', 'Back to Details');
    assert.dom(DETAILS).includesText('Details view user: 99');

    await browserBack();
    assert.strictEqual(currentURL(), '/nested-params/user/99/settings');
    assert.dom(SETTINGS).includesText('Settings view user: 99');

    await browserBack();
    assert.strictEqual(currentURL(), '/nested-params/user/99/details');
    assert.dom(DETAILS).includesText('Details view user: 99');

    await browserBack();
    assertIonPageVisible('nested-params-landing');

    await browserBack();
    assertIonPageVisible('home');
    assert.dom(LAYOUT).doesNotExist();
  });

  test('/nested-params > Deep nesting > Navigate to profile edit (4 levels deep)', async function (assert) {
    await visit('/nested-params');
    assertIonPageVisible('nested-params-landing');

    await click('#go-to-user-42');
    assert.dom(DETAILS).includesText('Details view user: 42');

    await click(shown('#go-to-profile-edit'));
    assert
      .dom('[data-testid="profile-layout-param"]')
      .includesText('Profile layout user: 42');
    assert
      .dom('[data-testid="profile-edit-param"]')
      .includesText('Profile edit user: 42');
    assert.strictEqual(currentURL(), '/nested-params/user/42/profile/edit');
  });

  test('/nested-params > Deep nesting > Direct navigation to 4th level route', async function (assert) {
    await visit('/nested-params/user/42/profile/edit');
    assert
      .dom('[data-testid="profile-layout-param"]')
      .includesText('Profile layout user: 42');
    assert
      .dom('[data-testid="profile-edit-param"]')
      .includesText('Profile edit user: 42');
  });

  test('/nested-params > Deep nesting > Navigate between 4th level siblings (edit <-> view)', async function (assert) {
    await visit('/nested-params/user/42/profile/edit');
    assert
      .dom('[data-testid="profile-edit-param"]')
      .includesText('Profile edit user: 42');

    await click(shown('#go-to-profile-view'));
    assert
      .dom('[data-testid="profile-view-param"]')
      .includesText('Profile view user: 42');
    assert.strictEqual(currentURL(), '/nested-params/user/42/profile/view');

    await click(shown('#back-to-profile-edit'));
    assert
      .dom(shown('[data-testid="profile-edit-param"]'))
      .includesText('Profile edit user: 42');
    assert.strictEqual(currentURL(), '/nested-params/user/42/profile/edit');
  });

  test('/nested-params > Deep nesting > Back navigation from 4th level to root', async function (assert) {
    await visit('/');
    assertIonPageVisible('home');

    await ionNav('ion-item', 'Nested Params');
    assertIonPageVisible('nested-params-landing');

    await click('#go-to-user-42');
    assert.dom(DETAILS).includesText('Details view user: 42');

    await click(shown('#go-to-profile-edit'));
    assert
      .dom('[data-testid="profile-edit-param"]')
      .includesText('Profile edit user: 42');

    await click(shown('#go-to-profile-view'));
    assert
      .dom('[data-testid="profile-view-param"]')
      .includesText('Profile view user: 42');

    await browserBack();
    assert.strictEqual(currentURL(), '/nested-params/user/42/profile/edit');
    assert
      .dom(shown('[data-testid="profile-edit-param"]'))
      .includesText('Profile edit user: 42');

    await browserBack();
    assert.strictEqual(currentURL(), '/nested-params/user/42/details');
    assert.dom(shown(DETAILS)).includesText('Details view user: 42');

    await browserBack();
    assertIonPageVisible('nested-params-landing');

    await browserBack();
    assertIonPageVisible('home');
  });

  // e2e/playwright/nested-params.spec.ts

  test('should not infinite loop when revisiting a parameterized route after visiting a different param', async function (assert) {
    await visit('/nested-params');
    assertIonPageVisible('nested-params-landing');

    await click('#go-to-user-99');
    assert.dom(shown(DETAILS)).includesText('Details view user: 99');

    await click(
      '[data-pageid="nested-params-user-99"]:not(.ion-page-hidden) #back-to-landing',
    );
    assertIonPageVisible('nested-params-landing');

    await click('#go-to-user-42');
    assert.dom(shown(DETAILS)).includesText('Details view user: 42');

    await click(
      '[data-pageid="nested-params-user-42"]:not(.ion-page-hidden) #back-to-landing',
    );
    assertIonPageVisible('nested-params-landing');

    await click('#go-to-user-42');
    assert.dom(shown(DETAILS)).includesText('Details view user: 42');
    assert.dom(shown(LAYOUT)).includesText('Layout sees user: 42');
  });

  test('should not duplicate the details page while switching params', async function (assert) {
    await visit('/nested-params');
    assertIonPageVisible('nested-params-landing');

    await click('#go-to-user-99');
    assert.dom(shown(DETAILS)).includesText('Details view user: 99');

    await click(
      '[data-pageid="nested-params-user-99"]:not(.ion-page-hidden) #back-to-landing',
    );
    assertIonPageVisible('nested-params-landing');

    const peak = trackPeakMatchCount(DETAILS, '42');
    await click('#go-to-user-42');
    assert.dom(shown(DETAILS)).includesText('Details view user: 42');
    assert.strictEqual(peak(), 1);
  });
});
