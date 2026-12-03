/**
 * Port of `react-router/test/base/tests/e2e/playwright/index-sibling.spec.ts` (issue 31477): an index route and an
 * empty-path route (`path: ''`) as the home page of an outlet, with a more specific sibling pushed over them.
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageHidden,
  assertIonPageVisible,
  ionBackClick,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import {
  emptyPathSibling,
  indexSibling,
} from '../helpers/react-app/playwright.gts';

const shapes = [
  {
    name: 'index route',
    base: '/index-sibling',
    home: 'index-sibling-home',
    detail: 'index-sibling-detail',
  },
  {
    name: 'empty path route',
    base: '/empty-path-sibling',
    home: 'empty-path-sibling-home',
    detail: 'empty-path-sibling-detail',
  },
];

for (const { name, base, home, detail } of shapes) {
  module(
    `index-sibling | ${name} with a more specific sibling`,
    function (hooks) {
      setupApplicationTest(hooks);
      hooks.beforeEach(function (this: TestContext) {
        setupApp(this, indexSibling, emptyPathSibling);
      });

      test('keeps the home page mounted behind a pushed sibling', async function (assert) {
        await visit(base);
        assertIonPageVisible(home);

        await click('[data-testid="open-detail"]');

        assertIonPageVisible(detail);
        assert.dom('[data-testid="detail-id"]').hasText('12');
        assertIonPageHidden(home);
      });

      test('restores the same home page with its state on back', async function (assert) {
        await visit(base);
        assertIonPageVisible(home);

        await click('[data-testid="increment"]');
        await click('[data-testid="increment"]');
        await click('[data-testid="increment"]');
        assert.dom('[data-testid="count"]').hasText('3');

        await click('[data-testid="open-detail"]');
        assertIonPageVisible(detail);

        await ionBackClick(detail);

        assertIonPageVisible(home);
        assert.dom('[data-testid="count"]').hasText('3');
      });
    },
  );
}
