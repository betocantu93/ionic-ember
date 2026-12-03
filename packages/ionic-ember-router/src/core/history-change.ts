/**
 * The navigation bookkeeping of `IONIC/packages/vue-router/src/router.ts`, without the router.
 *
 * Vue keeps `locationHistory`, `initialHistoryPosition`, `currentHistoryPosition` and `currentRouteInfo` in a
 * closure and calls `router.push/replace/go` itself. Here that state is a plain `HistoryState` object owned by the
 * caller (the `IonRouterService`), the functions only touch the state they are given, and every place where Vue
 * navigates returns a plan instead (`{ type: 'go' | 'back' | 'replace' | 'push', ... }`) for the caller to carry
 * out with Ember's router and the history adapter. Staging params, claiming them for a transition and discarding
 * them on abort (Vue's `stageRouteParams` / `beforeEach` / `discardStagedStateFor`) stay in the service.
 *
 * Conventions that differ from Vue: field names are React's (`routeAction`, `routeDirection`, `routeAnimation`),
 * and `search` is `''` or starts with `?` (Vue stores it without the `?`).
 */
import { LocationHistory } from './location-history.ts';
import {
  generateId,
  splitUrl,
  type LocationLike,
  type RouteAction,
  type RouteDirection,
  type RouteInfo,
  type RouteParams,
} from './route-info.ts';
import type { AnimationBuilder } from 'ionic-ember';

export interface HistoryState {
  readonly locationHistory: LocationHistory;
  /**
   * Position of the first entry of `locationHistory` in the browser history. Not always 0: the app may have been
   * entered from another site, or the history was reset.
   */
  initialHistoryPosition: number;
  /** Position of the current browser history entry (from the history adapter). */
  currentHistoryPosition: number;
  currentRouteInfo: RouteInfo | undefined;
}

export function createHistoryState(position = 0): HistoryState {
  return {
    locationHistory: new LocationHistory(),
    initialHistoryPosition: position,
    currentHistoryPosition: position,
    currentRouteInfo: undefined,
  };
}

export interface HistoryChangeInput {
  /** Where the navigation ended. */
  location: LocationLike;
  /** Params staged by the Ionic API and claimed by this navigation, if any. */
  staged?: RouteParams;
  /**
   * The history adapter's report: position of the entry we are on now, the browser action (`'replace'` for a
   * replaced or initial entry, `'pop'` for a traversal back, `'push'` for a new entry or a traversal forward),
   * and, only for traversals, the delta and direction.
   */
  position: number;
  action?: RouteAction;
  direction?: RouteDirection;
  delta?: number;
}

export type HistoryChangeResult =
  /** A new current route. `state.currentRouteInfo` is it. */
  | { type: 'changed'; routeInfo: RouteInfo }
  /** Same URL as the current route: nothing to do. */
  | { type: 'unchanged'; routeInfo: RouteInfo | undefined }
  /**
   * A browser back landed on a page other than the within-tab back target. Stage `params` and replace the URL
   * with `url` (Vue calls `handleNavigate(..., 'pop', 'back', undefined, tab)` here). Nothing was recorded.
   */
  | { type: 'redirect'; url: string; params: RouteParams };

/**
 * Port of Vue's `handleHistoryChange`. Records the navigation in `state.locationHistory` and works out the new
 * `RouteInfo`: action and direction defaults, `lastPathname`, `prevRouteLastPathname`, `pushedByRoute`,
 * `position` and `delta`. The caller clears its staged params afterwards, whatever the result (Vue's
 * `clearStagedParams()` at the end), and stages `params` for a `redirect`.
 */
export function handleHistoryChange(
  state: HistoryState,
  input: HistoryChangeInput,
): HistoryChangeResult {
  const { location, action, direction, delta } = input;
  const { locationHistory } = state;
  let incomingRouteParams: RouteParams | undefined = input.staged;

  state.currentHistoryPosition = input.position;
  const { initialHistoryPosition, currentHistoryPosition } = state;

  let leavingLocationInfo: Partial<RouteInfo> | undefined;
  if (incomingRouteParams) {
    if (incomingRouteParams.routeAction === 'replace') {
      /**
       * If we are replacing the state of a route with another route, the "leaving" route is at the same position
       * in location history as where the replaced route will exist. A replace carried out by going back
       * (`planReplace`) left the entry the traversal started from.
       */
      leavingLocationInfo = locationHistory.current(
        initialHistoryPosition,
        currentHistoryPosition - (delta ?? 0),
      );
    } else if (incomingRouteParams.routeAction === 'pop') {
      /**
       * Back can skip several entries, e.g. go(-3) after a tab switch, so use the delta to find the page we left.
       * A back done with a replace has no delta and keeps the one-step lookup.
       */
      leavingLocationInfo = locationHistory.current(
        initialHistoryPosition,
        currentHistoryPosition - (delta ?? -1),
      );

      /**
       * Ionic action "pop" with browser action "replace": an IonBackButton going to its defaultHref, a route that
       * is not in the browser history (we cannot prepend to it), so the current entry was replaced instead. That
       * rewrites past history, which makes the future history irrelevant: start over, like pushing after going
       * back in a browser, or undo/redo.
       */
      if (action === 'replace') {
        locationHistory.clearHistory();
      }
    } else {
      /**
       * Direction "root" replaces the initial state of location history with the incoming route, so the leaving
       * info is where the incoming one will be stored. Otherwise this is another route pushed onto the end, and
       * the leaving one is the previous item relative to the current history position.
       */
      const position =
        incomingRouteParams.routeDirection === 'root'
          ? currentHistoryPosition
          : currentHistoryPosition - 1;
      leavingLocationInfo = locationHistory.current(
        initialHistoryPosition,
        position,
      );
    }
  } else {
    leavingLocationInfo = state.currentRouteInfo;
  }

  if (!leavingLocationInfo) {
    leavingLocationInfo = { pathname: '', search: '' };
  }

  const leavingUrl =
    (leavingLocationInfo.pathname ?? '') + (leavingLocationInfo.search ?? '');
  const url = location.pathname + location.search;
  if (leavingUrl === url) {
    return { type: 'unchanged', routeInfo: state.currentRouteInfo };
  }

  if (!incomingRouteParams) {
    if (action === 'replace') {
      incomingRouteParams = { routeAction: 'replace', routeDirection: 'none' };
    } else if (action === 'pop') {
      // Without a delta there is no target position to compute, so fall back to the latest entry.
      const routeInfo =
        delta === undefined
          ? locationHistory.last()
          : locationHistory.current(
              initialHistoryPosition,
              currentHistoryPosition - delta,
            );

      if (routeInfo && routeInfo.pushedByRoute) {
        const prevRouteInfo = locationHistory.findLastLocation(
          routeInfo,
          delta,
        );
        if (
          prevRouteInfo &&
          prevRouteInfo.pathname &&
          prevRouteInfo.pathname !== location.pathname &&
          (routeInfo.tab || prevRouteInfo.tab)
        ) {
          /**
           * Browser back landed somewhere other than the within-tab back target (the user is on a re-activated
           * tab child and the browser's linear predecessor is in another tab). Replace the URL with the page
           * that is shown so the back stack stays consistent with what the user sees, like goBack's non-linear
           * path.
           */
          return {
            type: 'redirect',
            url: prevRouteInfo.pathname + (prevRouteInfo.search ?? ''),
            params: {
              routeAction: 'pop',
              routeDirection: 'back',
              tab: prevRouteInfo.tab,
            },
          };
        }
        incomingRouteParams = {
          ...prevRouteInfo,
          routeAction: 'pop',
          routeDirection: 'back',
        };
      } else {
        incomingRouteParams = { routeAction: 'pop', routeDirection: 'none' };
      }
    }

    if (!incomingRouteParams) {
      incomingRouteParams = {
        routeAction: 'push',
        routeDirection: direction || 'forward',
      };
    }
  }

  let routeInfo: RouteInfo;
  if (incomingRouteParams.id) {
    routeInfo = {
      ...(incomingRouteParams as RouteInfo),
      lastPathname: leavingLocationInfo.pathname,
    };
  } else {
    const isPushed =
      incomingRouteParams.routeAction === 'push' &&
      incomingRouteParams.routeDirection === 'forward';
    routeInfo = {
      ...incomingRouteParams,
      id: generateId('routeInfo'),
      lastPathname: leavingLocationInfo.pathname,
      pathname: location.pathname,
      search: location.search,
      params: location.params,
      routeName: location.routeName,
      prevRouteLastPathname: leavingLocationInfo.lastPathname,
    };

    if (isPushed) {
      routeInfo.pushedByRoute =
        leavingLocationInfo.pathname !== ''
          ? leavingLocationInfo.pathname
          : undefined;
    } else if (routeInfo.routeAction === 'pop') {
      const route = locationHistory.findLastLocation(routeInfo);
      routeInfo.pushedByRoute = route?.pushedByRoute;
    } else if (
      routeInfo.routeAction === 'push' &&
      routeInfo.tab !== leavingLocationInfo.tab
    ) {
      const lastRoute = locationHistory.getCurrentRouteInfoForTab(
        routeInfo.tab,
      );
      routeInfo.pushedByRoute = lastRoute?.pushedByRoute;
    } else if (
      routeInfo.routeAction === 'push' &&
      routeInfo.routeDirection === 'none' &&
      routeInfo.tab === leavingLocationInfo.tab
    ) {
      /**
       * A same-tab push with direction "none" still needs pushedByRoute so ion-back-button uses history instead
       * of defaultHref. Skip when the candidate is the current pathname (/a?x=1 -> /a?x=2) to avoid a self-loop.
       */
      const candidate = leavingLocationInfo.pathname;
      routeInfo.pushedByRoute =
        candidate !== '' && candidate !== routeInfo.pathname
          ? candidate
          : undefined;
    } else if (routeInfo.routeAction === 'replace') {
      /**
       * Replace the route we are on, not the last one in the stack: /page1 --> /page2, go(-1), replace('/page3')
       * replaces /page1 even though /page2 is the last item.
       */
      const currentRouteInfo = locationHistory.current(
        initialHistoryPosition,
        currentHistoryPosition,
      );

      // /home --> /child, then replace /child with /home: /home was not pushed by /home.
      const currentPushedBy = currentRouteInfo?.pushedByRoute;
      const pushedByRoute =
        currentPushedBy !== undefined && currentPushedBy !== routeInfo.pathname
          ? currentPushedBy
          : routeInfo.pushedByRoute;

      routeInfo.lastPathname =
        currentRouteInfo?.pathname || routeInfo.lastPathname;
      // A root replace resets the stack, so keeping pushedByRoute would show a back button with nowhere to go.
      routeInfo.pushedByRoute =
        routeInfo.routeDirection === 'root' ? undefined : pushedByRoute;
      // Prefer what the caller specified; fall back to the leaving route's values.
      routeInfo.routeDirection =
        routeInfo.routeDirection || currentRouteInfo?.routeDirection;
      routeInfo.routeAnimation =
        routeInfo.routeAnimation || currentRouteInfo?.routeAnimation;
      routeInfo.prevRouteLastPathname = currentRouteInfo?.lastPathname;
    }
  }

  routeInfo.position = currentHistoryPosition;
  routeInfo.delta = delta;
  const historySize = locationHistory.size();
  const historyDiff = currentHistoryPosition - initialHistoryPosition;

  /**
   * More entries than the distance from the initial position: we already have an entry for this position, the
   * user is moving within the history. Equal and a replace: re-writing the current entry (the initial load is a
   * replace too, hence `historySize > 0`).
   */
  const isReplacing =
    historySize === historyDiff && historySize > 0 && action === 'replace';
  if (historySize > historyDiff || isReplacing) {
    /**
     * Pushing after going back makes the forward history irrelevant: drop every entry from this position on, then
     * append. Traversals (a delta) move through the history without altering it.
     */
    if (
      (routeInfo.routeAction === 'push' ||
        routeInfo.routeAction === 'replace') &&
      delta === undefined
    ) {
      locationHistory.clearHistory(routeInfo);
      locationHistory.add(routeInfo);
    }
  } else {
    locationHistory.add(routeInfo);
  }

  // A history that was just reset starts at this position.
  if (locationHistory.size() === 1) {
    state.initialHistoryPosition = currentHistoryPosition;
  }

  state.currentRouteInfo = routeInfo;
  return { type: 'changed', routeInfo };
}

/** Vue's `getLeavingRouteInfo`: the entry for the current browser position. */
export function getLeavingRouteInfo(
  state: HistoryState,
): RouteInfo | undefined {
  return state.locationHistory.current(
    state.initialHistoryPosition,
    state.currentHistoryPosition,
  );
}

/** Vue's `canGoBack(deep)`. */
export function canGoBack(state: HistoryState, deep = 1): boolean {
  return state.locationHistory.canGoBack(
    deep,
    state.initialHistoryPosition,
    state.currentHistoryPosition,
  );
}

/** How to carry out a navigation decided here. Stage `params` (when given) before navigating. */
export type NavigationPlan =
  /** `history.back()` (adapter `go(-1)`). */
  | { type: 'back'; params: RouteParams }
  /** `history.go(delta)`. */
  | { type: 'go'; delta: number; params?: RouteParams }
  /** `router.replaceWith(url)`. */
  | { type: 'replace'; url: string; params: RouteParams }
  /** `router.transitionTo(url)`. */
  | { type: 'push'; url: string; params: RouteParams }
  /** Nowhere to go. */
  | { type: 'none' };

/**
 * @ionic/react-router's `handleNavigate` for a replace (issue 30086): a replace to the URL of the entry just before
 * the current one goes back to that entry instead, since replacing the current entry would leave the URL twice in
 * a row in the browser history. The action stays `replace`, so the leaving view is unmounted rather than kept as
 * on a browser back. `undefined` for an ordinary replace.
 */
export function planReplace(
  state: HistoryState,
  url: string,
  routeAnimation?: AnimationBuilder,
): NavigationPlan | undefined {
  const current = getLeavingRouteInfo(state);
  const previous = state.locationHistory.current(
    state.initialHistoryPosition,
    state.currentHistoryPosition - 1,
  );
  if (
    !current ||
    !previous ||
    previous === current ||
    previous.position !== state.currentHistoryPosition - 1 ||
    previous.pathname + (previous.search ?? '') !== url
  )
    return undefined;
  return {
    type: 'back',
    params: {
      ...previous,
      routeAction: 'replace',
      routeDirection: 'back',
      routeAnimation,
    },
  };
}

/**
 * Port of Vue's `handleNavigateBack` (IonBackButton, `goBack()`, swipe back). Without a `defaultHref`, the
 * fallback branches do nothing, matching @ionic/react-router.
 */
export function planNavigateBack(
  state: HistoryState,
  defaultHref?: string,
  routeAnimation?: AnimationBuilder,
): NavigationPlan {
  const { locationHistory } = state;
  const toDefaultHref = (): NavigationPlan =>
    defaultHref
      ? {
          type: 'replace',
          url: defaultHref,
          params: {
            routeAction: 'pop',
            routeDirection: 'back',
            routeAnimation,
          },
        }
      : { type: 'none' };

  const routeInfo = getLeavingRouteInfo(state);
  if (!routeInfo || !routeInfo.pushedByRoute) return toDefaultHref();

  const prevInfo = locationHistory.findLastLocation(routeInfo);
  if (!prevInfo) return toDefaultHref();

  const params: RouteParams = {
    ...prevInfo,
    routeAction: 'pop',
    routeDirection: 'back',
    routeAnimation: routeAnimation || routeInfo.routeAnimation,
  };

  if (
    routeInfo.lastPathname === routeInfo.pushedByRoute ||
    /**
     * Tab switches are excluded: tabbed navigation is not linear, but history.back() is. Tab info can be
     * undefined or '', both falsy.
     */
    (prevInfo.pathname === routeInfo.pushedByRoute &&
      !routeInfo.tab &&
      !prevInfo.tab)
  ) {
    return { type: 'back', params };
  }

  /**
   * Going back to a child page of a tab after being on another tab uses go(), not push or replace:
   * /tabs/tab1 --> /tabs/tab1/child1 --> /tabs/tab1/child2 --> /tabs/tab2 --> /tabs/tab1/child2 (Tab 1 button).
   * Back on child2 must land on child1, not tab2, because each tab is its own stack. A replace would leave two
   * child1 entries; a push would separate two child1 entries by a child2 entry.
   */
  const positionDelta =
    (prevInfo.position ?? NaN) - (routeInfo.position ?? NaN);
  if (positionDelta < 0) {
    return { type: 'go', delta: positionDelta, params };
  }
  if (prevInfo.pathname) {
    /**
     * prevInfo's history position was wiped when the user went back then pushed a new route, so go() can't reach
     * it. A replace keeps the back animation and consumes the staged params; also when the delta is 0.
     */
    return {
      type: 'replace',
      url: prevInfo.pathname + (prevInfo.search ?? ''),
      params,
    };
  }
  // prevInfo has no pathname (synthesized root entry).
  return toDefaultHref();
}

/**
 * Port of Vue's `resetTab`: go back to the first view of the tab's stack rather than pushing a new instance of
 * the tab's root page.
 */
export function planResetTab(
  state: HistoryState,
  tab: string,
  originalHref?: string,
): NavigationPlan {
  const replaceWithOriginal = (): NavigationPlan =>
    originalHref
      ? {
          type: 'replace',
          url: originalHref,
          params: { routeAction: 'pop', routeDirection: 'back', tab },
        }
      : { type: 'none' };

  const routeInfo = state.locationHistory.getFirstRouteInfoForTab(tab);
  if (!routeInfo) {
    // No entry for this tab yet: replace the current entry so the tab has a root to reset to.
    return replaceWithOriginal();
  }
  const delta = (routeInfo.position ?? NaN) - state.currentHistoryPosition;
  // No position (nothing to traverse): replace instead.
  if (Number.isNaN(delta)) return replaceWithOriginal();
  if (delta !== 0) return { type: 'go', delta };
  /**
   * The first entry for this tab is the current entry (deep load onto a tab child, or an external navigation
   * that reset the SPA history): replace with originalHref so no stale child entry stays.
   */
  if (originalHref && routeInfo.pathname !== originalHref)
    return replaceWithOriginal();
  return { type: 'none' };
}

/**
 * Port of Vue's `changeTab` (tab button): push the tab's last page, keeping its query string unless the href
 * brings its own. `staged` is whatever params are staged now (Vue spreads them in).
 */
export function planChangeTab(
  state: HistoryState,
  tab: string,
  path: string | undefined,
  staged?: RouteParams,
): NavigationPlan {
  if (!path) return { type: 'none' };

  const routeInfo = state.locationHistory.getCurrentRouteInfoForTab(tab);
  // Strip the fragment before reading the query, so `#frag` cannot leak into the query or the pathname.
  const { pathname, search: hrefSearch, hash: hrefHash } = splitUrl(path);

  if (routeInfo) {
    // Re-selecting a tab: the href's own query string wins over the saved one.
    const effectiveSearch = hrefSearch || routeInfo.search || '';
    return {
      type: 'push',
      url: pathname + effectiveSearch + hrefHash,
      params: { ...staged, routeAction: 'push', routeDirection: 'none', tab },
    };
  }
  return {
    type: 'push',
    url: pathname + hrefSearch + hrefHash,
    params: { routeAction: 'push', routeDirection: 'none', tab },
  };
}

/**
 * Port of Vue's `handleSetCurrentTab`, called by routed `IonTabs` after a history change: gives the current entry
 * its tab and drops a `pushedByRoute` that points into another tab (a tab cannot push another tab, so no swipe
 * back from Tab 1 to Tab 2). Kept when the pusher is in the same tab:
 * /tabs/tab1 --> /tabs/tab1/child --> /tabs/tab2 --> /tabs/tab1/child can still swipe back to /tabs/tab1.
 *
 * `isSiblingTab` narrows "another tab" to a tab of the same tab bar. @ionic/react-router never drops the pusher,
 * so a tabs page pushed by a page outside its tab bar (another tab group, a plain page) keeps its way back after
 * tab switches (issue 23101, `tabs.cy.js`). Without it, any other tab or no tab counts (Vue).
 *
 * Also updates `state.currentRouteInfo` when it is the same entry (Vue leaves its copy stale).
 */
export function setCurrentTab(
  state: HistoryState,
  tab: string,
  isSiblingTab?: (other: string | undefined) => boolean,
): RouteInfo | undefined {
  const { locationHistory } = state;
  const current = getLeavingRouteInfo(state);
  if (!current) return undefined;
  // The current page is not necessarily the last item in the stack, hence the position lookup.
  const ri: RouteInfo = { ...current };

  if (ri.tab !== tab) {
    ri.tab = tab;
    locationHistory.update(ri);
  }

  const pushedByRoute = locationHistory.findLastLocation(ri);
  if (
    ri.pushedByRoute !== ri.lastPathname &&
    pushedByRoute?.tab !== tab &&
    (!isSiblingTab || isSiblingTab(pushedByRoute?.tab))
  ) {
    ri.pushedByRoute = undefined;
    locationHistory.update(ri);
  }

  if (state.currentRouteInfo?.id === ri.id) {
    state.currentRouteInfo = ri;
  }
  return ri;
}
