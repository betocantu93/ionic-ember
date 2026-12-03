/** Port of `react-router/test/base/tests/e2e/specs/search-params.cy.js`. Query params live on the controller. */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import {
  visit,
  click,
  currentURL,
  currentRouteName,
} from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { assertIonPageVisible, browserBack } from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { searchParams } from '../helpers/react-app/misc.gts';

module('search-params | Search Params Navigation', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(async function (this: TestContext) {
    setupApp(this, searchParams);
    await visit('/search-params');
    assertIonPageVisible('search-params');
  });

  test('should navigate when adding search params to the same path', async function (assert) {
    assert.dom('#current-path').hasText('/search-params');
    assert.dom('#query-value').hasText('');

    await click('#add-search');
    assert.strictEqual(currentURL(), '/search-params?q=test');
    assert.dom('#current-path').hasText('/search-params?q=test');
    assert.dom('#query-value').hasText('test');
  });

  test('should navigate when changing search params on the same path', async function (assert) {
    await click('#add-search');
    assert.dom('#query-value').hasText('test');

    await click('#change-search');
    assert.strictEqual(currentURL(), '/search-params?q=changed');
    assert.dom('#current-path').hasText('/search-params?q=changed');
    assert.dom('#query-value').hasText('changed');
  });

  test('should navigate when removing search params from the same path', async function (assert) {
    await click('#add-search');
    assert.dom('#query-value').hasText('test');

    await click('#remove-search');
    assert.strictEqual(currentURL(), '/search-params');
    assert.dom('#current-path').hasText('/search-params');
    assert.dom('#query-value').hasText('');
  });

  test('should restore search params when navigating back from another page', async function (assert) {
    await click('#add-search');
    assert.dom('#query-value').hasText('test');
    assert.strictEqual(currentURL(), '/search-params?q=test');

    await click('#go-home');
    assertIonPageVisible('home');
    assert.strictEqual(currentRouteName(), 'index');

    await browserBack();
    assertIonPageVisible('search-params');
    assert.strictEqual(currentURL(), '/search-params?q=test');
    assert.dom('#query-value').hasText('test');
  });

  test('should support back through multiple search param changes', async function (assert) {
    await click('#add-search');
    assert.dom('#query-value').hasText('test');
    await click('#change-search');
    assert.dom('#query-value').hasText('changed');

    await browserBack();
    assert.strictEqual(currentURL(), '/search-params?q=test');
    assert.dom('#query-value').hasText('test');

    await browserBack();
    assert.strictEqual(currentURL(), '/search-params');
    assert.dom('#query-value').hasText('');
  });
});
