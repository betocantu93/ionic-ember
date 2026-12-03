import { module, test } from 'qunit';
import {
  commitOptions,
  hidePage,
  isViewVisible,
  showPage,
  transitionPages,
  type OutletCommitOptions,
  type RouterOutletLike,
} from '#src/core/transition.ts';

interface Commit {
  entering: HTMLElement;
  leaving: HTMLElement | undefined;
  opts: OutletCommitOptions | undefined;
  enteringInvisible: boolean;
}

/** A stand-in for `<ion-router-outlet>` whose `commit` fires the lifecycle events like core. */
function fakeOutlet(behavior: 'resolve' | 'hang' = 'resolve') {
  const commits: Commit[] = [];
  const el = document.createElement('div') as unknown as RouterOutletLike;
  el.commit = (entering, leaving, opts) => {
    commits.push({
      entering,
      leaving,
      opts,
      enteringInvisible: entering.classList.contains('ion-page-invisible'),
    });
    if (behavior === 'hang') return new Promise<boolean>(() => {});
    for (const [target, name] of [
      [leaving, 'ionViewWillLeave'],
      [entering, 'ionViewWillEnter'],
      [entering, 'ionViewDidEnter'],
      [leaving, 'ionViewDidLeave'],
    ] as const) {
      target?.dispatchEvent(new CustomEvent(name));
    }
    entering.classList.remove('ion-page-invisible');
    return Promise.resolve(true);
  };
  return { el, commits };
}

function page(id: string, log?: string[]): HTMLElement {
  const el = document.createElement('div');
  el.className = 'ion-page';
  el.id = id;
  for (const name of [
    'ionViewWillEnter',
    'ionViewDidEnter',
    'ionViewWillLeave',
    'ionViewDidLeave',
  ]) {
    el.addEventListener(name, () => log?.push(`${id}:${name}`));
  }
  return el;
}

const nextFrame = () =>
  new Promise((resolve) => requestAnimationFrame(resolve));

module('transition | commitOptions', function () {
  test('root, none and no direction do not animate unless an animation is given', function (assert) {
    for (const direction of [undefined, 'root', 'none'] as const) {
      assert.strictEqual(
        commitOptions({ direction, showGoBack: false }).duration,
        0,
        String(direction),
      );
    }
    const animationBuilder = () => ({}) as never;
    assert.strictEqual(
      commitOptions({ direction: 'none', showGoBack: false, animationBuilder })
        .duration,
      undefined,
    );
    assert.strictEqual(
      commitOptions({ direction: 'forward', showGoBack: false }).duration,
      undefined,
    );
    assert.strictEqual(
      commitOptions({ direction: 'back', showGoBack: false }).duration,
      undefined,
    );
  });

  test('passes direction, showGoBack, progressAnimation and the animation through', function (assert) {
    const animationBuilder = () => ({}) as never;
    assert.deepEqual(
      commitOptions({
        direction: 'back',
        showGoBack: true,
        progressAnimation: true,
        animationBuilder,
      }),
      {
        duration: undefined,
        direction: 'back',
        showGoBack: true,
        progressAnimation: true,
        animationBuilder,
      },
    );
    assert.false(
      commitOptions({ direction: 'forward', showGoBack: false })
        .progressAnimation,
    );
  });
});

module('transition | transitionPages', function () {
  test('same element: nothing happens', async function (assert) {
    const { el, commits } = fakeOutlet();
    const a = page('a');
    assert.strictEqual(
      await transitionPages(el, a, a, { showGoBack: false }),
      'same',
    );
    assert.strictEqual(commits.length, 0);
  });

  test('no leaving page: enter events are dispatched here and the page shows on the next frame', async function (assert) {
    const log: string[] = [];
    const { el, commits } = fakeOutlet();
    const a = page('a', log);
    a.classList.add('ion-page-invisible');
    assert.strictEqual(
      await transitionPages(el, a, undefined, { showGoBack: false }),
      'entered',
    );
    assert.strictEqual(commits.length, 0, 'no commit');
    assert.deepEqual(log, ['a:ionViewWillEnter', 'a:ionViewDidEnter']);
    assert.true(
      a.classList.contains('ion-page-invisible'),
      'still invisible in this frame',
    );
    await nextFrame();
    assert.false(a.classList.contains('ion-page-invisible'));
  });

  test('commit with the entering page invisible, then the leaving page is hidden', async function (assert) {
    const log: string[] = [];
    const { el, commits } = fakeOutlet();
    const a = page('a', log);
    const b = page('b', log);
    const outcome = await transitionPages(el, b, a, {
      direction: 'forward',
      showGoBack: true,
    });
    assert.strictEqual(outcome, 'committed');
    assert.strictEqual(commits.length, 1);
    assert.true(
      commits[0]!.enteringInvisible,
      'ion-page-invisible before commit',
    );
    assert.deepEqual(commits[0]!.opts, {
      duration: undefined,
      direction: 'forward',
      showGoBack: true,
      progressAnimation: false,
      animationBuilder: undefined,
    });
    assert.deepEqual(log, [
      'a:ionViewWillLeave',
      'b:ionViewWillEnter',
      'b:ionViewDidEnter',
      'a:ionViewDidLeave',
    ]);
    assert.true(a.classList.contains('ion-page-hidden'));
    assert.strictEqual(a.getAttribute('aria-hidden'), 'true');
    assert.true(isViewVisible(b));
    assert.false(isViewVisible(a));
  });

  test('a progress (swipe) animation does not hide the leaving page', async function (assert) {
    const { el } = fakeOutlet();
    const a = page('a');
    const b = page('b');
    await transitionPages(el, a, b, {
      direction: 'back',
      showGoBack: false,
      progressAnimation: true,
    });
    assert.false(b.classList.contains('ion-page-hidden'));
  });

  test('skipCommit (completed swipe) does not commit but still hides the leaving page', async function (assert) {
    const { el, commits } = fakeOutlet();
    const a = page('a');
    const b = page('b');
    assert.strictEqual(
      await transitionPages(el, a, b, {
        direction: 'back',
        showGoBack: false,
        skipCommit: true,
      }),
      'skipped',
    );
    assert.strictEqual(commits.length, 0);
    assert.false(a.classList.contains('ion-page-invisible'));
    assert.true(b.classList.contains('ion-page-hidden'));
  });

  test('a commit that never settles times out and the classes are forced', async function (assert) {
    const { el } = fakeOutlet('hang');
    const a = page('a');
    const b = page('b');
    const outcome = await transitionPages(el, b, a, {
      direction: 'forward',
      showGoBack: false,
      timeoutMs: 20,
    });
    assert.strictEqual(outcome, 'timeout');
    assert.false(
      b.classList.contains('ion-page-invisible'),
      'entering forced visible',
    );
    assert.true(a.classList.contains('ion-page-hidden'), 'leaving hidden');
  });

  test('hidePage / showPage toggle ion-page-hidden and aria-hidden', function (assert) {
    const a = page('a');
    hidePage(a);
    assert.true(a.classList.contains('ion-page-hidden'));
    assert.strictEqual(a.getAttribute('aria-hidden'), 'true');
    showPage(a);
    assert.false(a.classList.contains('ion-page-hidden'));
    assert.false(a.hasAttribute('aria-hidden'));
  });
});
