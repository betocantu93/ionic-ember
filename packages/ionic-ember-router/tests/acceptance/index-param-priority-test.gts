/** Port of `react-router/test/base/tests/e2e/specs/index-param-priority.cy.js`. */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { assertIonPageVisible, browserBack } from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { indexParamPriority } from '../helpers/react-app/cy.gts';
import { assertSomeContains } from '../helpers/contains.ts';

const wait = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

/*
  Tests route specificity and priority in an outlet with an index route, a `:slug` route and a `*path` catch-all:
  index routes win over the param route, and multi-segment paths match the catch-all, not `:slug`.
*/
module('index-param-priority | Index Param Priority', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, indexParamPriority);
  });

  test('should show the index page on initial visit', async function (assert) {
    await visit('/index-param-priority');
    assertIonPageVisible('index-param-priority-index');
    assertSomeContains(
      assert,
      '[data-testid="index-page-label"]',
      'This is the index page',
    );
  });

  test('should navigate to slug and back to index via routerLink', async function (assert) {
    await visit('/index-param-priority');
    assertIonPageVisible('index-param-priority-index');

    await click('#go-to-slug');
    assertSomeContains(
      assert,
      '[data-testid="slug-page-label"]',
      'Slug page: hello',
    );

    await click('#back-to-index');
    assertIonPageVisible('index-param-priority-index');
    assertSomeContains(
      assert,
      '[data-testid="index-page-label"]',
      'This is the index page',
    );
  });

  test('should navigate to slug and back to index via browser back', async function (assert) {
    await visit('/index-param-priority');
    assertIonPageVisible('index-param-priority-index');

    await click('#go-to-slug');
    assertSomeContains(
      assert,
      '[data-testid="slug-page-label"]',
      'Slug page: hello',
    );

    await browserBack();
    assertIonPageVisible('index-param-priority-index');
    assertSomeContains(
      assert,
      '[data-testid="index-page-label"]',
      'This is the index page',
    );
  });

  test('should handle round-trip: index -> slug -> index -> slug -> index', async function (assert) {
    await visit('/index-param-priority');
    assertIonPageVisible('index-param-priority-index');

    await click('#go-to-slug');
    assertSomeContains(
      assert,
      '[data-testid="slug-page-label"]',
      'Slug page: hello',
    );

    await browserBack();
    assertIonPageVisible('index-param-priority-index');

    await click('#go-to-slug-world');
    assertSomeContains(
      assert,
      '[data-testid="slug-page-label"]',
      'Slug page: world',
    );

    await browserBack();
    assertIonPageVisible('index-param-priority-index');
    assertSomeContains(
      assert,
      '[data-testid="index-page-label"]',
      'This is the index page',
    );
  });

  test('should handle browser back through multiple navigations', async function (assert) {
    await visit('/index-param-priority');
    assertIonPageVisible('index-param-priority-index');

    await click('#go-to-slug');
    assertSomeContains(
      assert,
      '[data-testid="slug-page-label"]',
      'Slug page: hello',
    );

    await click('#back-to-index');
    assertIonPageVisible('index-param-priority-index');

    await click('#go-to-slug-world');
    assertSomeContains(
      assert,
      '[data-testid="slug-page-label"]',
      'Slug page: world',
    );

    await browserBack();
    assertIonPageVisible('index-param-priority-index');
    assertSomeContains(
      assert,
      '[data-testid="index-page-label"]',
      'This is the index page',
    );
  });

  test('should handle direct deep link to slug then navigate to index', async function (assert) {
    await visit('/index-param-priority/hello');
    assertSomeContains(
      assert,
      '[data-testid="slug-page-label"]',
      'Slug page: hello',
    );

    await click('#back-to-index');
    assertIonPageVisible('index-param-priority-index');
    assertSomeContains(
      assert,
      '[data-testid="index-page-label"]',
      'This is the index page',
    );
  });

  // Wildcard matching tests - multi-segment paths should match * not :slug
  test('should navigate to wildcard page for multi-segment path and back to index', async function (assert) {
    await visit('/index-param-priority');
    assertIonPageVisible('index-param-priority-index');

    await click('#go-to-wildcard');
    assertSomeContains(
      assert,
      '[data-testid="notfound-page-label"]',
      'Page not found',
    );

    await click('#back-to-index-from-notfound');
    assertIonPageVisible('index-param-priority-index');
    assertSomeContains(
      assert,
      '[data-testid="index-page-label"]',
      'This is the index page',
    );
  });

  test('should navigate slug -> index -> wildcard -> index round-trip', async function (assert) {
    await visit('/index-param-priority');
    assertIonPageVisible('index-param-priority-index');

    // Go to slug
    await click('#go-to-slug');
    assertSomeContains(
      assert,
      '[data-testid="slug-page-label"]',
      'Slug page: hello',
    );

    // Back to index
    await browserBack();
    assertIonPageVisible('index-param-priority-index');

    // Go to wildcard path
    await click('#go-to-wildcard');
    assertSomeContains(
      assert,
      '[data-testid="notfound-page-label"]',
      'Page not found',
    );

    // Back to index
    await click('#back-to-index-from-notfound');
    assertIonPageVisible('index-param-priority-index');
    assertSomeContains(
      assert,
      '[data-testid="index-page-label"]',
      'This is the index page',
    );
  });

  test('should handle browser back from wildcard to index', async function (assert) {
    await visit('/index-param-priority');
    assertIonPageVisible('index-param-priority-index');

    await click('#go-to-wildcard');
    assertSomeContains(
      assert,
      '[data-testid="notfound-page-label"]',
      'Page not found',
    );

    await browserBack();
    assertIonPageVisible('index-param-priority-index');
    assertSomeContains(
      assert,
      '[data-testid="index-page-label"]',
      'This is the index page',
    );
  });

  test('should show wildcard page on direct deep-link to multi-segment path', async function (assert) {
    await visit('/index-param-priority/deep/nested/path');
    assertSomeContains(
      assert,
      '[data-testid="notfound-page-label"]',
      'Page not found',
    );

    await click('#back-to-index-from-notfound');
    assert.true(currentURL().includes('/index-param-priority'));
    await wait(300);
    assertIonPageVisible('index-param-priority-index');
    assertSomeContains(
      assert,
      '[data-testid="index-page-label"]',
      'This is the index page',
    );
  });
});
