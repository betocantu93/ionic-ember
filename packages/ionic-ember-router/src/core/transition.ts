/**
 * Element-level part of a page transition (DESIGN 9.6 step 4), on plain elements: the `commit` call on
 * `ion-router-outlet` with Vue's options, the lifecycle fallback when there is no leaving page, React's 5 s commit
 * timeout, and the `ion-page-invisible` / `ion-page-hidden` / `aria-hidden` bookkeeping. Which views enter and
 * leave, and what is unmounted afterwards (`ViewStacks.cleanupAfterTransition`), is decided by the caller.
 *
 * Sources: `transition` and `handlePageTransition` in `IONIC/packages/vue/src/components/IonRouterOutlet.ts`,
 * `transitionPage` in `IONIC/packages/react-router/src/ReactRouter/StackManager.tsx`.
 */
import type { AnimationBuilder } from 'ionic-ember';
import type { RouteDirection } from './route-info.ts';

export const LIFECYCLE_WILL_ENTER = 'ionViewWillEnter';
export const LIFECYCLE_DID_ENTER = 'ionViewDidEnter';
export const LIFECYCLE_WILL_LEAVE = 'ionViewWillLeave';
export const LIFECYCLE_DID_LEAVE = 'ionViewDidLeave';

/** React: `StackManager` races `commit` against this. */
export const COMMIT_TIMEOUT_MS = 5000;

/** What `<ion-router-outlet>` offers (its `commit` is `@internal` in core, but it is what React and Vue call). */
export interface RouterOutletLike extends HTMLElement {
  commit(
    enteringEl: HTMLElement,
    leavingEl: HTMLElement | undefined,
    opts?: OutletCommitOptions,
  ): Promise<boolean>;
}

/** Core's `RouterOutletOptions`, with the directions the framework layers pass. */
export interface OutletCommitOptions {
  duration?: number;
  direction?: RouteDirection;
  showGoBack?: boolean;
  progressAnimation?: boolean;
  animationBuilder?: AnimationBuilder;
}

export interface TransitionPagesOptions {
  direction?: RouteDirection;
  /** Vue: `!!routeInfo.pushedByRoute`; swipe: `canGoBack(2)`. */
  showGoBack: boolean;
  /** Swipe back: core drives the animation with the finger; the leaving page is not hidden afterwards. */
  progressAnimation?: boolean;
  animationBuilder?: AnimationBuilder;
  /**
   * The pages already swapped (a completed swipe back): no commit, only the after-commit bookkeeping. Vue's
   * `skipTransition`.
   */
  skipCommit?: boolean;
  /** Commit with `duration: 0` whatever the direction (React's `skipAnimation`). */
  instant?: boolean;
  timeoutMs?: number;
}

export type TransitionOutcome =
  /** Entering and leaving are the same element. */
  | 'same'
  /** No leaving page: lifecycle events dispatched here, no commit. */
  | 'entered'
  | 'committed'
  /** `commit` did not settle in time; classes were forced as if it had. */
  | 'timeout'
  | 'skipped';

/** A page that is neither hidden nor waiting to enter. */
export function isViewVisible(el: HTMLElement): boolean {
  return (
    !el.classList.contains('ion-page-hidden') &&
    !el.classList.contains('ion-page-invisible')
  );
}

export function hidePage(el: HTMLElement): void {
  el.classList.add('ion-page-hidden');
  el.setAttribute('aria-hidden', 'true');
}

export function showPage(el: HTMLElement): void {
  el.classList.remove('ion-page-hidden');
  el.removeAttribute('aria-hidden');
}

/** Same event core dispatches (`IONIC/core/src/utils/transition/index.ts` `lifecycle`). */
export function lifecycle(
  el: HTMLElement | undefined,
  eventName: string,
): void {
  el?.dispatchEvent(
    new CustomEvent(eventName, { bubbles: false, cancelable: false }),
  );
}

/**
 * The options Vue passes to `commit`. Replaces and root navigations (direction root / none / undefined) do not
 * animate (`duration: 0`) unless an animation was given explicitly.
 */
export function commitOptions(
  opts: TransitionPagesOptions,
): OutletCommitOptions {
  const { direction, animationBuilder } = opts;
  const hasRootDirection =
    direction === undefined || direction === 'root' || direction === 'none';
  return {
    duration:
      opts.instant || (hasRootDirection && animationBuilder === undefined)
        ? 0
        : undefined,
    direction,
    showGoBack: opts.showGoBack,
    progressAnimation: opts.progressAnimation ?? false,
    animationBuilder,
  };
}

/**
 * Shows `enteringEl` in place of `leavingEl`:
 * - no leaving page: `ionViewWillEnter`, `ion-page-invisible` removed in the next frame (in case
 *   ion-content's fullscreen callback is running; otherwise a flicker), `ionViewDidEnter`. `can-go-back` follows
 *   `showGoBack`, as core's `beforeTransition` does in the commit React makes even without a leaving page: the first
 *   page of a nested outlet entered by a push shows its back button.
 * - otherwise: `ion-page-invisible` on the entering page, `outletEl.commit(...)` (core fires the four lifecycle
 *   events on the two elements), raced against `timeoutMs`. Unless this is a progress (swipe) animation, the leaving
 *   page then gets `ion-page-hidden` + `aria-hidden="true"`. On timeout the entering page is made visible anyway.
 */
export async function transitionPages(
  outletEl: RouterOutletLike,
  enteringEl: HTMLElement,
  leavingEl: HTMLElement | undefined,
  opts: TransitionPagesOptions,
): Promise<TransitionOutcome> {
  if (enteringEl === leavingEl) return 'same';

  if (!leavingEl) {
    enteringEl.classList.toggle('can-go-back', opts.showGoBack);
    lifecycle(enteringEl, LIFECYCLE_WILL_ENTER);
    requestAnimationFrame(() =>
      enteringEl.classList.remove('ion-page-invisible'),
    );
    lifecycle(enteringEl, LIFECYCLE_DID_ENTER);
    return 'entered';
  }

  /**
   * The iOS back animation leaves `display: none` inline on the page it hid. React and Vue never show such a page
   * again (it is unmounted), but a navigation that supersedes the back (browser forward during the animation) can
   * re-enter it here.
   */
  if (enteringEl.style.display === 'none')
    enteringEl.style.removeProperty('display');
  // An instant transition (`instant`) hid it with inline `visibility: hidden` when it left.
  enteringEl.style.removeProperty('visibility');

  let outcome: TransitionOutcome = 'skipped';
  if (!opts.skipCommit) {
    enteringEl.classList.add('ion-page-invisible');
    outcome = await commitWithTimeout(
      outletEl,
      enteringEl,
      leavingEl,
      commitOptions(opts),
      opts.timeoutMs ?? COMMIT_TIMEOUT_MS,
    );
    if (outcome === 'timeout') {
      enteringEl.classList.remove('ion-page-invisible');
    }
  }

  if (!opts.progressAnimation) {
    hidePage(leavingEl);
  }
  return outcome;
}

async function commitWithTimeout(
  outletEl: RouterOutletLike,
  enteringEl: HTMLElement,
  leavingEl: HTMLElement,
  options: OutletCommitOptions,
  timeoutMs: number,
): Promise<'committed' | 'timeout'> {
  let timer: ReturnType<typeof setTimeout> | undefined;
  const timeout = new Promise<'timeout'>((resolve) => {
    timer = setTimeout(() => resolve('timeout'), timeoutMs);
  });
  try {
    return await Promise.race([
      outletEl
        .commit(enteringEl, leavingEl, options)
        .then(() => 'committed' as const),
      timeout,
    ]);
  } finally {
    clearTimeout(timer);
  }
}
