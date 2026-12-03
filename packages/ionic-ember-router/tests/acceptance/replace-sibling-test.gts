/**
 * Port of `react-router/test/base/tests/e2e/playwright/replace-sibling.spec.ts` (issue 31815): a replace only
 * unmounts the page it replaces. The swipe case runs in Playwright (`e2e/specs/replace-sibling.spec.ts`).
 */
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { visit, click, currentURL } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import {
  assertIonPageDoesNotExist,
  assertIonPageHidden,
  assertIonPageVisible,
  ionBackClick,
} from '#src/test-support.ts';
import { setupApp } from '../helpers/react-app/index.gts';
import { replaceSibling } from '../helpers/react-app/replace.gts';

const wait = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));
const text = (selector: string) =>
  document.querySelector(selector)?.textContent?.trim();

const HOME = '[data-pageid="replace-sibling-home"]';
const DETAIL = '[data-pageid="replace-sibling-detail"]';
const LESSON = '[data-pageid="replace-sibling-lesson-content"]';
const QUIZ = '[data-pageid="replace-sibling-lesson-quiz"]';

module('replace-sibling | replace to a sibling route', function (hooks) {
  setupApplicationTest(hooks);
  hooks.beforeEach(function (this: TestContext) {
    setupApp(this, replaceSibling);
  });

  test('should keep the page that pushed the replaced page mounted', async function (assert) {
    await visit('/replace-sibling/home');
    assertIonPageVisible('replace-sibling-home');

    await click(`${HOME} [data-testid="increment"]`);
    await click(`${HOME} [data-testid="increment"]`);
    assert.dom(`${HOME} [data-testid="home-count"]`).hasText('2');
    const mountBefore = text(`${HOME} [data-testid="home-mount"]`);

    await click(`${HOME} [data-testid="open-new"]`);
    assertIonPageVisible('replace-sibling-new');

    await click('[data-testid="save"]');
    assertIonPageVisible('replace-sibling-list');
    assert.true(/\/replace-sibling\/list(\?|$)/.test(currentURL()));

    // Wait past the deferred unmount so a pending cleanup has run.
    await wait(500);
    assertIonPageDoesNotExist('replace-sibling-new');
    assertIonPageHidden('replace-sibling-home');

    await ionBackClick('replace-sibling-list');
    assertIonPageVisible('replace-sibling-home');
    assert.true(/\/replace-sibling\/home(\?|$)/.test(currentURL()));

    // Home is still in the back history, so back must show the same instance: the mount id and the counter
    // state both survive.
    assert.dom(`${HOME} [data-testid="home-mount"]`).hasText(mountBefore!);
    assert.dom(`${HOME} [data-testid="home-count"]`).hasText('2');
  });

  test('should keep every sibling in the back history mounted, not just the previous page', async function (assert) {
    await visit('/replace-sibling/home');
    assertIonPageVisible('replace-sibling-home');

    await click(`${HOME} [data-testid="increment"]`);
    assert.dom(`${HOME} [data-testid="home-count"]`).hasText('1');
    const mountBefore = text(`${HOME} [data-testid="home-mount"]`);

    await click(`${HOME} [data-testid="open-detail"]`);
    assertIonPageVisible('replace-sibling-detail');

    await click(`${DETAIL} [data-testid="open-new"]`);
    assertIonPageVisible('replace-sibling-new');

    await click('[data-testid="save"]');
    assertIonPageVisible('replace-sibling-list');

    await wait(500);
    assertIonPageDoesNotExist('replace-sibling-new');
    assertIonPageHidden('replace-sibling-detail');
    assertIonPageHidden('replace-sibling-home');

    await ionBackClick('replace-sibling-list');
    assertIonPageVisible('replace-sibling-detail');

    await ionBackClick('replace-sibling-detail');
    assertIonPageVisible('replace-sibling-home');
    assert.dom(`${HOME} [data-testid="home-mount"]`).hasText(mountBefore!);
    assert.dom(`${HOME} [data-testid="home-count"]`).hasText('1');
  });

  test('should keep a parameterized sibling mounted while later params replace each other', async function (assert) {
    await visit('/replace-sibling/lesson/7/content');
    assertIonPageVisible('replace-sibling-lesson-content');

    await click(`${LESSON} [data-testid="lesson-increment"]`);
    assert.dom(`${LESSON} [data-testid="lesson-count"]`).hasText('1');
    const mountBefore = text(`${LESSON} [data-testid="lesson-mount"]`);

    await click(`${LESSON} [data-testid="start-quiz"]`);
    assertIonPageVisible('replace-sibling-lesson-quiz');

    // Each replaced question unmounts, so exactly one question is left after each step.
    const questionIds = () =>
      Array.from(
        document.querySelectorAll(`${QUIZ} [data-testid="question-id"]`),
      ).map((el) => el.textContent?.trim());
    await click(`${QUIZ}:not(.ion-page-hidden) [data-testid="next-question"]`);
    assert.deepEqual(questionIds(), ['2']);
    await click(`${QUIZ}:not(.ion-page-hidden) [data-testid="next-question"]`);
    assert.deepEqual(questionIds(), ['3']);
    assert.true(
      /\/replace-sibling\/lesson\/7\/quiz\/3(\?|$)/.test(currentURL()),
    );

    await wait(500);
    assertIonPageHidden('replace-sibling-lesson-content');

    await ionBackClick('replace-sibling-lesson-quiz');
    assertIonPageVisible('replace-sibling-lesson-content');
    assert.true(
      /\/replace-sibling\/lesson\/7\/content(\?|$)/.test(currentURL()),
    );
    assert.dom(`${LESSON} [data-testid="lesson-mount"]`).hasText(mountBefore!);
    assert.dom(`${LESSON} [data-testid="lesson-count"]`).hasText('1');
  });

  test('should keep the page behind a redirect mounted while it is in the back history', async function (assert) {
    await visit('/replace-sibling/home');
    assertIonPageVisible('replace-sibling-home');

    await click(`${HOME} [data-testid="increment"]`);
    assert.dom(`${HOME} [data-testid="home-count"]`).hasText('1');
    const mountBefore = text(`${HOME} [data-testid="home-mount"]`);

    // The redirect route replaces itself with the list. Home is still the back target.
    await click(`${HOME} [data-testid="open-redirect"]`);
    assertIonPageVisible('replace-sibling-list');
    assert.true(/\/replace-sibling\/list(\?|$)/.test(currentURL()));

    await wait(500);
    assertIonPageHidden('replace-sibling-home');

    await ionBackClick('replace-sibling-list');
    assertIonPageVisible('replace-sibling-home');
    assert.dom(`${HOME} [data-testid="home-mount"]`).hasText(mountBefore!);
    assert.dom(`${HOME} [data-testid="home-count"]`).hasText('1');
  });

  test('should hide the page behind a two-hop redirect and keep it mounted', async function (assert) {
    await visit('/replace-sibling/home');
    assertIonPageVisible('replace-sibling-home');

    await click(`${HOME} [data-testid="increment"]`);
    assert.dom(`${HOME} [data-testid="home-count"]`).hasText('1');
    const mountBefore = text(`${HOME} [data-testid="home-mount"]`);

    // Two page-less routes in a row, each replacing itself on mount.
    await click(`${HOME} [data-testid="open-two-hop"]`);
    assertIonPageVisible('replace-sibling-list');
    assert.true(/\/replace-sibling\/list(\?|$)/.test(currentURL()));

    await wait(500);
    assertIonPageHidden('replace-sibling-home');

    await ionBackClick('replace-sibling-list');
    assertIonPageVisible('replace-sibling-home');
    assert.dom(`${HOME} [data-testid="home-mount"]`).hasText(mountBefore!);
    assert.dom(`${HOME} [data-testid="home-count"]`).hasText('1');
  });

  test('should unmount the page behind a redirect once it is out of the back history', async function (assert) {
    await visit('/replace-sibling/home');
    assertIonPageVisible('replace-sibling-home');

    // Home replaces into a page-less gate, which replaces itself with the target. Neither Home nor the gate is
    // left in history.
    await click(`${HOME} [data-testid="replace-through-gate"]`);
    assertIonPageVisible('replace-sibling-gate-target');
    assert.true(/\/replace-sibling-gate\/target(\?|$)/.test(currentURL()));

    await wait(500);
    assertIonPageDoesNotExist('replace-sibling-home');
  });
});
