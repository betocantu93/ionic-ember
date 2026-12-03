/**
 * Port of `react-router/test/base/tests/e2e/specs/relative-paths.cy.js`. React's relative route paths (`page-b`,
 * `*`, `""`) are nested routes of `relative-paths` in `Router.map`.
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageHidden,
  assertIonPageVisible,
  ionBackClick,
  ionNav,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { relativePaths } from '../helpers/react-app/cy.gts';
import { assertSomeContains } from '../helpers/contains.ts';

module('relative-paths | Relative Paths Tests', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, relativePaths);
  });

  test('should navigate to the relative paths home page', async function () {
    await visit('/relative-paths');
    assertIonPageVisible('relative-paths-home');
  });

  test('should navigate to Page A (defined with absolute path)', async function (assert) {
    await visit('/relative-paths');
    assertIonPageVisible('relative-paths-home');
    await ionNav('ion-item', 'Go to Page A');
    assertIonPageVisible('relative-paths-page-a');
    assertSomeContains(assert, '[data-testid="page-a-content"]', 'Page A');
  });

  test('should navigate to Page B (defined with relative path - no leading slash)', async function (assert) {
    await visit('/relative-paths');
    assertIonPageVisible('relative-paths-home');
    await ionNav('ion-item', 'Go to Page B');
    assertIonPageVisible('relative-paths-page-b');
    assertSomeContains(assert, '[data-testid="page-b-content"]', 'Page B');
  });

  test('should navigate directly to Page B via URL', async function (assert) {
    await visit('/relative-paths/page-b');
    assertIonPageVisible('relative-paths-page-b');
    assertSomeContains(assert, '[data-testid="page-b-content"]', 'Page B');
  });

  test('should navigate to Page B and back', async function () {
    await visit('/relative-paths');
    assertIonPageVisible('relative-paths-home');
    await ionNav('ion-item', 'Go to Page B');
    assertIonPageVisible('relative-paths-page-b');
    await ionBackClick('relative-paths-page-b');
    assertIonPageVisible('relative-paths-home');
  });

  test('should render catch-all * route for unknown paths via navigation', async function (assert) {
    await visit('/relative-paths');
    assertIonPageVisible('relative-paths-home');
    await ionNav('ion-item', 'Go to Unknown Page');
    assertIonPageVisible('relative-paths-catch-all');
    assertIonPageHidden('relative-paths-home');
    assertSomeContains(
      assert,
      '[data-testid="catch-all-content"]',
      'not found',
    );
  });

  test('should render catch-all * route for unknown paths via direct URL', async function (assert) {
    await visit('/relative-paths/some-nonexistent-page');
    assertIonPageVisible('relative-paths-catch-all');
    assertSomeContains(
      assert,
      '[data-testid="catch-all-content"]',
      'not found',
    );
  });

  test('should navigate to catch-all and back to home', async function () {
    await visit('/relative-paths');
    assertIonPageVisible('relative-paths-home');
    await ionNav('ion-item', 'Go to Unknown Page');
    assertIonPageVisible('relative-paths-catch-all');
    await ionBackClick('relative-paths-catch-all');
    assertIonPageVisible('relative-paths-home');
  });
});
