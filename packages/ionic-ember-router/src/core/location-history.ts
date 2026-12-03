/**
 * Port of `IONIC/packages/vue-router/src/locationHistory.ts`, with two additions from
 * `IONIC/packages/react/src/routing/LocationHistory.ts` so React's spec runs unchanged:
 *
 * - `add()` with `routeAction: 'replace'` drops the replaced entry itself (by `position` when it has one, else
 *   the last entry). Vue leaves that to `clearHistory(routeInfo)` in `handleHistoryChange`, which runs first, so
 *   for that caller this is a no-op.
 * - A tab stack treats a new entry equal to its last one by pathname + search (React) as well as by id (Vue) as
 *   the same entry, so `tab1 > tab2 > tab1` keeps one entry per tab.
 *
 * `previous()` is React's. `current()` without positions is React's `current()` (the last entry).
 */
import type { RouteInfo } from './route-info.ts';

export class LocationHistory {
  #locationHistory: RouteInfo[] = [];
  #tabsHistory: Record<string, RouteInfo[]> = {};

  /** Global entries, oldest first. Read-only view for tests and debugging. */
  get entries(): readonly RouteInfo[] {
    return this.#locationHistory;
  }

  /** A tab's entries, oldest first, or `undefined` when the tab has no stack yet. */
  tabEntries(tab: string): readonly RouteInfo[] | undefined {
    return this.#tabsHistory[tab];
  }

  add(routeInfo: RouteInfo): void {
    switch (routeInfo.routeAction) {
      case 'pop':
        this.#pop(routeInfo);
        break;
      case 'replace':
        this.#replace(routeInfo);
        break;
      default:
        this.#addRoute(routeInfo);
        break;
    }

    if (routeInfo.routeDirection === 'root') {
      this.clearHistory();
      this.#addRoute(routeInfo);
    }
  }

  update(routeInfo: RouteInfo): void {
    const locationIndex = this.#locationHistory.findIndex(
      (x) => x.id === routeInfo.id,
    );
    if (locationIndex > -1) {
      this.#locationHistory.splice(locationIndex, 1, routeInfo);
    }
    const tabArray = this.#tabsHistory[routeInfo.tab || ''];
    if (tabArray) {
      const tabIndex = tabArray.findIndex((x) => x.id === routeInfo.id);
      if (tabIndex > -1) {
        tabArray.splice(tabIndex, 1, routeInfo);
      } else {
        tabArray.push(routeInfo);
      }
    } else if (routeInfo.tab) {
      this.#tabsHistory[routeInfo.tab] = [routeInfo];
    }
  }

  #pop(routeInfo: RouteInfo): void {
    const tabHistory = this.#getTabsHistory(routeInfo.tab);
    let ri: RouteInfo | undefined;
    if (tabHistory) {
      // Pop all routes until we are back
      ri = tabHistory[tabHistory.length - 1];
      while (ri && ri.id !== routeInfo.id) {
        tabHistory.pop();
        ri = tabHistory[tabHistory.length - 1];
      }
      // Replace with updated route
      tabHistory.pop();
      tabHistory.push(routeInfo);
    }

    ri = this.#locationHistory[this.#locationHistory.length - 1];
    while (ri && ri.id !== routeInfo.id) {
      this.#locationHistory.pop();
      ri = this.#locationHistory[this.#locationHistory.length - 1];
    }
    // Replace with updated route
    this.#locationHistory.pop();
    this.#locationHistory.push(routeInfo);
  }

  #replace(routeInfo: RouteInfo): void {
    if (routeInfo.position !== undefined) {
      // Removes the entry at this position and everything after it (no-op when handleHistoryChange already did).
      this.clearHistory(routeInfo);
    } else {
      // React's _replace: no positions to go by, so the last entry is the one being replaced.
      this.#getTabsHistory(routeInfo.tab)?.pop();
      const currentRoute =
        this.#locationHistory[this.#locationHistory.length - 1];
      const isEnteringNestedOutlet =
        currentRoute && !currentRoute.tab && !!routeInfo.tab;
      if (!isEnteringNestedOutlet) {
        this.#locationHistory.pop();
      }
    }
    this.#addRoute(routeInfo);
  }

  #addRoute(routeInfo: RouteInfo): void {
    const tabHistory = this.#getTabsHistory(routeInfo.tab);
    if (tabHistory) {
      // If the latest routeInfo is the same (going back and forth between tabs), replace it
      const last = tabHistory[tabHistory.length - 1];
      if (
        last &&
        (last.id === routeInfo.id ||
          (last.pathname === routeInfo.pathname &&
            last.search === routeInfo.search))
      ) {
        tabHistory.pop();
      }
      tabHistory.push(routeInfo);
    }
    this.#locationHistory.push(routeInfo);
  }

  /**
   * Wipes the location history arrays.
   * You can optionally provide a routeInfo
   * object which will wipe that entry
   * and every entry that appears after it.
   */
  clearHistory(routeInfo?: RouteInfo): void {
    if (routeInfo) {
      const { position, tab } = routeInfo;

      /**
       * If there is no route index in locationHistory
       * then there will not be any route index in
       * tabs either.
       */
      const existingRouteIndex = this.#locationHistory.findIndex(
        (r) => r.position === position,
      );
      if (existingRouteIndex === -1) return;

      this.#locationHistory.splice(existingRouteIndex);

      const clearTabHistory = (t: string) => {
        const stack = this.#tabsHistory[t];
        if (!stack) return;
        const existingTabRouteIndex = stack.findIndex(
          (r) => r.position === position,
        );
        if (existingTabRouteIndex === -1) return;
        stack.splice(existingTabRouteIndex);
      };

      /**
       * We also need to search the current tab
       * to correctly reset the individual tab
       * stack. We should not clear the entire
       * tab stack as that means we will lose
       * a reference to the root tab route.
       *
       * If we are not clearing items after a tabs page, it is still possible that there are future tabs pages
       * to clear. Example: /non-tabs-page --> /tabs/tab1 --> /non-tabs-page (via go(-1)) --> /tabs/tab2. The
       * /tabs/tab1 history has been overwritten with /tabs/tab2, so its entry in the Tab 1 stack is removed.
       */
      if (tab && this.#tabsHistory[tab]) {
        clearTabHistory(tab);
      } else {
        for (const t of Object.keys(this.#tabsHistory)) {
          clearTabHistory(t);
        }
      }
    } else {
      for (const t of Object.keys(this.#tabsHistory)) {
        this.#tabsHistory[t] = [];
      }
      this.#locationHistory.length = 0;
    }
  }

  /**
   * Returns the history stack for a tab, creating it if it does not
   * exist yet. Routes outside of a tabs context have no tab, so this
   * returns undefined rather than an empty stack for them.
   */
  #getTabsHistory(tab?: string): RouteInfo[] | undefined {
    if (!tab) return undefined;
    let history = this.#tabsHistory[tab];
    if (!history) {
      history = this.#tabsHistory[tab] = [];
    }
    return history;
  }

  size(): number {
    return this.#locationHistory.length;
  }

  /**
   * Finds the entry for the browser's current history position. `initialHistory` does not always start at 0 (the
   * app may have been entered from another site), so the index is the difference. Without positions (or when
   * the index is out of range), the last entry.
   */
  current(
    initialHistory?: number,
    currentHistory?: number,
  ): RouteInfo | undefined {
    if (initialHistory === undefined || currentHistory === undefined)
      return this.last();
    const index = currentHistory - initialHistory;
    return this.#locationHistory[index] || this.last();
  }

  last(): RouteInfo | undefined {
    return this.#locationHistory[this.#locationHistory.length - 1];
  }

  /** React: the entry before the last one, or the last one when there is only one. */
  previous(): RouteInfo | undefined {
    return (
      this.#locationHistory[this.#locationHistory.length - 2] ||
      this.#locationHistory[this.#locationHistory.length - 1]
    );
  }

  /**
   * Entries are kept when moving around with `go()`, so whether we can go back `deep` pages depends on the current
   * position, not on the length (Vue). Without positions, falls back to the length (React).
   */
  canGoBack(
    deep = 1,
    initialHistory?: number,
    currentHistory?: number,
  ): boolean {
    if (initialHistory === undefined || currentHistory === undefined) {
      return this.#locationHistory.length > deep;
    }
    return currentHistory - deep >= initialHistory;
  }

  getFirstRouteInfoForTab(tab?: string): RouteInfo | undefined {
    return this.#getTabsHistory(tab)?.[0];
  }

  getCurrentRouteInfoForTab(tab?: string): RouteInfo | undefined {
    const tabHistory = this.#getTabsHistory(tab);
    return tabHistory ? tabHistory[tabHistory.length - 1] : undefined;
  }

  /**
   * Finds the previous view based upon what originally pushed it (pushedByRoute). When `delta` < -1 we index into
   * the array, because the view we want is not necessarily the one that pushed the current one; and when jumping
   * around in history we do not modify the stack, so pushedByRoute would not be updated anyway.
   */
  findLastLocation(routeInfo: RouteInfo, delta = -1): RouteInfo | undefined {
    const routeInfos = this.#getTabsHistory(routeInfo.tab);
    if (routeInfos) {
      if (delta < -1) {
        return routeInfos[routeInfos.length - 1 + delta];
      } else {
        for (let i = routeInfos.length - 2; i >= 0; i--) {
          const ri = routeInfos[i];
          if (ri && ri.pathname === routeInfo.pushedByRoute) {
            return ri;
          }
        }
      }
    }
    for (let i = this.#locationHistory.length - 2; i >= 0; i--) {
      const ri = this.#locationHistory[i];
      if (ri && ri.pathname === routeInfo.pushedByRoute) {
        return this.#locationHistory[i + 1 + delta];
      }
    }
    return undefined;
  }

  /** Pathnames of every global entry, oldest first (React). */
  getPathnames(): string[] {
    return this.#locationHistory.map((ri) => ri.pathname);
  }
}
