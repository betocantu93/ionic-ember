/**
 * Port of `IONIC/packages/vue-router/src/viewStacks.ts`.
 *
 * Differences:
 * - Views are matched by key (DESIGN 9.4.1) instead of by `RouteLocationMatched`. Vue resolves a path with
 *   `router.resolve(path).matched` and compares records; here an injected `resolveKeys(pathname)` returns the keys
 *   of the levels that pathname renders (the service builds it on `RouterService.recognize`). Without a resolver,
 *   views are matched on the pathname they were created for (Vue's router-less `findViewItemInStack`).
 * - Stacks are tracked (`@glimmer/tracking`), so `getChildrenToRender` can back an `{{#each}}`.
 * - `cleanupAfterTransition` is the unmount block at the end of Vue's `handlePageTransition`.
 */
import { tracked } from '@glimmer/tracking';
import type {
  ResolvedLevel,
  RouteAction,
  RouteDirection,
  RouteInfo,
} from './route-info.ts';
import { ViewItem } from './view-item.ts';

export interface CleanupOptions {
  /**
   * @ionic/react-router's `isViewItemPreservableOnPop`: a view that leaves by a back navigation (`pop`) stays
   * mounted, hidden, when this returns true, so a browser forward finds it with its state. Views kept this way are
   * unmounted by the next `push` in the outlet (the forward history they were kept for is gone). Vue unmounts them.
   */
  preserveOnPop?: (view: ViewItem) => boolean;
}

/** Keys (`name|params`) of the levels a pathname renders, root first; `undefined` when nothing matches. */
export type ResolveKeys = (pathname: string) => readonly string[] | undefined;

class Stack {
  @tracked items: ViewItem[] = [];
}

export class ViewStacks {
  readonly #stacks = new Map<string, Stack>();
  readonly #resolveKeys: ResolveKeys | undefined;
  /** Bumped when a stack is created or removed, so readers of a stack that did not exist yet are invalidated. */
  @tracked private stacksVersion = 0;

  constructor(resolveKeys?: ResolveKeys) {
    this.#resolveKeys = resolveKeys;
  }

  /**
   * Number of active stacks. Several stacks mean the app uses non-linear navigation (tabs, nested outlets), where
   * `go(n)` does not map to view positions.
   */
  size(): number {
    return this.#stacks.size;
  }

  clear(outletId: string): void {
    this.#preservedViews.delete(outletId);
    if (this.#stacks.delete(outletId)) this.stacksVersion++;
  }

  getViewStack(outletId: string): readonly ViewItem[] | undefined {
    void this.stacksVersion;
    return this.#stacks.get(outletId)?.items;
  }

  /** Binds the page element of a view (Vue also wires `matchedRoute.instances`; nothing to do for Ember). */
  registerIonPage(viewItem: ViewItem, ionPage: HTMLElement): void {
    viewItem.ionPageElement = ionPage;
    viewItem.ionRoute = true;
  }

  findViewItemByKey(key: string, outletId: string): ViewItem | undefined {
    return this.#stacks.get(outletId)?.items.find((v) => v.key === key);
  }

  findViewItemByRouteInfo(
    routeInfo: Pick<RouteInfo, 'pathname'>,
    outletId?: string,
  ): ViewItem | undefined {
    return this.#findViewItemByPath(routeInfo.pathname, outletId, false);
  }

  findLeavingViewItemByRouteInfo(
    routeInfo: Pick<RouteInfo, 'lastPathname'>,
    outletId?: string,
    mustBeIonRoute = true,
  ): ViewItem | undefined {
    return this.#findViewItemByPath(
      routeInfo.lastPathname,
      outletId,
      mustBeIonRoute,
    );
  }

  findViewItemByPathname(
    pathname: string,
    outletId?: string,
  ): ViewItem | undefined {
    return this.#findViewItemByPath(pathname, outletId, false);
  }

  #findViewItemByPath(
    path: string | undefined,
    outletId?: string,
    mustBeIonRoute = false,
  ): ViewItem | undefined {
    // An empty or missing pathname cannot identify a view item.
    if (!path) return undefined;

    if (outletId !== undefined) {
      const stack = this.#stacks.get(outletId)?.items;
      if (!stack) return undefined;

      let keys: readonly string[] | undefined;
      const resolver = this.#resolveKeys;
      return stack.find((viewItem) => {
        if (mustBeIonRoute && !viewItem.ionRoute) return false;
        if (resolver) {
          keys ??= resolver(path) ?? [];
          /**
           * The key carries the level's own params, so /page/1 and /page/2 never match the same view item (Vue
           * checks `path !== viewItem.pathname` for routes with a parameter to the same end).
           */
          return keys.includes(viewItem.key);
        }
        return viewItem.pathname === path;
      });
    }

    for (const stack of this.#stacks.values()) {
      const viewItem = stack.items.find((v) => v.pathname === path);
      if (viewItem) return viewItem;
    }
    return undefined;
  }

  createViewItem(
    outletId: string,
    level: ResolvedLevel,
    routeInfo: Pick<RouteInfo, 'pathname' | 'params'>,
    ionPage?: HTMLElement,
  ): ViewItem {
    return new ViewItem({
      outletId,
      level,
      pathname: routeInfo.pathname,
      params: routeInfo.params,
      ionPageElement: ionPage,
    });
  }

  add(viewItem: ViewItem): void {
    const { outletId } = viewItem;
    let stack = this.#stacks.get(outletId);
    if (!stack) {
      stack = new Stack();
      this.#stacks.set(outletId, stack);
      this.stacksVersion++;
    }
    stack.items = [...stack.items, viewItem];
  }

  remove(viewItem: ViewItem, outletId?: string): void {
    if (outletId === undefined) {
      throw new Error('outletId required');
    }
    const stack = this.#stacks.get(outletId);
    if (stack) {
      stack.items = stack.items.filter((item) => item.id !== viewItem.id);
    }
  }

  readonly #preservedViews = new Map<string, Set<ViewItem>>();

  #preserved(outletId: string): Set<ViewItem> {
    let set = this.#preservedViews.get(outletId);
    if (!set) this.#preservedViews.set(outletId, (set = new Set()));
    return set;
  }

  /** React's `cleanupPreservedViewsOnPush`. */
  #unmountPreserved(
    outletId: string,
    entering: ViewItem,
    leaving: ViewItem,
  ): void {
    const set = this.#preservedViews.get(outletId);
    if (!set) return;
    for (const view of [...set]) {
      set.delete(view);
      if (view !== entering && view !== leaving && view.mount) view.reset();
    }
  }

  /** Mounted views of an outlet, in stack order. Tracked. */
  getChildrenToRender(outletId: string): ViewItem[] {
    void this.stacksVersion;
    const stack = this.#stacks.get(outletId);
    return stack ? stack.items.filter((v) => v.mount) : [];
  }

  /**
   * When navigating backwards, we need to clean up leaving pages so that they are re-created if we ever navigate
   * back to them. This is especially important when stepping back multiple pages at a time with go().
   */
  unmountLeavingViews(outletId: string, viewItem: ViewItem, delta = 1): void {
    const viewStack = this.#stacks.get(outletId)?.items;
    if (!viewStack) return;

    const startIndex = viewStack.findIndex((v) => v === viewItem);
    if (startIndex === -1) return;

    // delta reflects browser history depth, which can exceed the outlet's view stack when tab switches build up
    // history without adding view items. Clamp to the stack length.
    const endIndex = Math.min(viewStack.length, startIndex - delta);

    for (let i = startIndex + 1; i < endIndex; i++) {
      viewStack[i]!.reset();
    }
  }

  /**
   * When navigating forward over several views at once (`go(2)`), the intermediary views are remounted so swipe to
   * go back works. Bounded by `delta` so an unrelated view is not remounted:
   * /home --> /page2 --> back() --> /page3 must not remount /page2.
   */
  mountIntermediaryViews(
    outletId: string,
    viewItem: ViewItem,
    delta = 1,
  ): void {
    const viewStack = this.#stacks.get(outletId)?.items;
    if (!viewStack) return;

    const startIndex = viewStack.findIndex((v) => v === viewItem);
    if (startIndex === -1) return;

    const endIndex = Math.min(viewStack.length, startIndex + delta);

    for (let i = startIndex + 1; i < endIndex; i++) {
      viewStack[i]!.mount = true;
    }
  }

  /**
   * Unmount rules once a transition between two views of an outlet finished (end of Vue's `handlePageTransition`):
   * - `replace`: the leaving view is unmounted.
   * - anything but `push` + `forward`, direction not `none`: the leaving view is unmounted, and with linear
   *   navigation (one stack) the views between entering and leaving too.
   * - `push` + `forward` with linear navigation: views skipped over by `go(n)` are remounted.
   * Tab switches (`direction: 'none'` push) unmount nothing.
   */
  cleanupAfterTransition(
    outletId: string,
    enteringViewItem: ViewItem,
    leavingViewItem: ViewItem,
    routeInfo: {
      routeAction?: RouteAction;
      routeDirection?: RouteDirection;
      delta?: number;
    },
    options: CleanupOptions = {},
  ): void {
    const { routeAction, routeDirection, delta } = routeInfo;
    const usingLinearNavigation = this.size() === 1;

    if (routeAction === 'push') {
      this.#unmountPreserved(outletId, enteringViewItem, leavingViewItem);
    }

    if (routeAction === 'replace') {
      leavingViewItem.reset();
    } else if (!(routeAction === 'push' && routeDirection === 'forward')) {
      const shouldLeavingViewBeRemoved =
        routeDirection !== 'none' && enteringViewItem !== leavingViewItem;
      if (shouldLeavingViewBeRemoved) {
        if (
          routeAction === 'pop' &&
          options.preserveOnPop?.(leavingViewItem)
        ) {
          this.#preserved(outletId).add(leavingViewItem);
        } else {
          leavingViewItem.reset();
        }
        /**
         * go() expects navigation to be linear. With several stacks the app is not using linear navigation, and
         * go() will not give the results developers expect.
         */
        if (usingLinearNavigation) {
          this.unmountLeavingViews(outletId, enteringViewItem, delta);
        }
      }
    } else if (usingLinearNavigation) {
      this.mountIntermediaryViews(outletId, leavingViewItem, delta);
    }
  }
}
