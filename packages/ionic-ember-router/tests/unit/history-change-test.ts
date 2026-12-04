/**
 * `handleHistoryChange` and the navigation plans, driven like the service will drive them: a
 * `MemoryHistoryAdapter` plays the browser, every navigation ends with `adapter.read()` + `handleHistoryChange`,
 * and plans are carried out the way the service carries them out.
 */
import { module, test } from 'qunit';
import {
  canGoBack,
  createHistoryState,
  handleHistoryChange,
  planChangeTab,
  planNavigateBack,
  planResetTab,
  setCurrentTab,
  type HistoryChangeResult,
  type HistoryState,
  type NavigationPlan,
} from '#src/core/history-change.ts';
import { LocationHistory } from '#src/core/location-history.ts';
import {
  splitUrl,
  type RouteInfo,
  type RouteParams,
} from '#src/core/route-info.ts';
import { MemoryHistoryAdapter } from '../helpers/memory-history.ts';

class Driver {
  state: HistoryState = createHistoryState();
  results: HistoryChangeResult[] = [];
  redirects: string[] = [];
  #traversalUrl: string | undefined;
  adapter = new MemoryHistoryAdapter((url) => {
    this.#traversalUrl = url;
  });

  get current(): RouteInfo {
    return this.state.currentRouteInfo!;
  }

  get pathnames(): string[] {
    return this.state.locationHistory.getPathnames();
  }

  #settle(
    url: string,
    replace: boolean,
    staged?: RouteParams,
  ): HistoryChangeResult {
    const nav = this.adapter.read({ url, replace });
    const { pathname, search } = splitUrl(url);
    const result = handleHistoryChange(this.state, {
      location: { pathname, search },
      staged,
      ...nav,
    });
    this.results.push(result);
    if (result.type === 'redirect') {
      this.redirects.push(result.url);
      return this.#settle(result.url, true, result.params);
    }
    return result;
  }

  /** `router.transitionTo(url)` (LinkTo, app code) or `ionRouter.push` with staged params. */
  push(url: string, staged?: RouteParams): HistoryChangeResult {
    return this.#settle(url, false, staged);
  }

  /** `router.replaceWith(url)`. */
  replace(url: string, staged?: RouteParams): HistoryChangeResult {
    return this.#settle(url, true, staged);
  }

  /** Browser back/forward (`staged` when our API started it). */
  go(delta: number, staged?: RouteParams): HistoryChangeResult | undefined {
    this.adapter.go(delta);
    const url = this.#traversalUrl;
    this.#traversalUrl = undefined;
    return url === undefined ? undefined : this.#settle(url, false, staged);
  }

  run(plan: NavigationPlan): HistoryChangeResult | undefined {
    switch (plan.type) {
      case 'back':
        return this.go(-1, plan.params);
      case 'go':
        return this.go(plan.delta, plan.params);
      case 'replace':
        return this.replace(plan.url, plan.params);
      case 'push':
        return this.push(plan.url, plan.params);
      case 'none':
        return undefined;
    }
  }

  back(defaultHref?: string) {
    return this.run(planNavigateBack(this.state, defaultHref));
  }
}

function changed(result: HistoryChangeResult | undefined): RouteInfo {
  if (result?.type !== 'changed')
    throw new Error(`expected a change, got ${result?.type}`);
  return result.routeInfo;
}

module('history-change | push, replace, root', function () {
  test('initial load is a replace with no direction and nothing to go back to', function (assert) {
    const d = new Driver();
    const ri = changed(d.push('/home'));
    assert.strictEqual(ri.pathname, '/home');
    assert.strictEqual(ri.routeAction, 'replace');
    assert.strictEqual(ri.routeDirection, 'none');
    assert.strictEqual(ri.pushedByRoute, undefined);
    assert.strictEqual(ri.position, 0);
    assert.strictEqual(ri.delta, undefined);
    assert.false(canGoBack(d.state));
  });

  test('push defaults to forward and records who pushed', function (assert) {
    const d = new Driver();
    d.push('/home');
    const ri = changed(d.push('/details/1'));
    assert.strictEqual(ri.routeAction, 'push');
    assert.strictEqual(ri.routeDirection, 'forward');
    assert.strictEqual(ri.lastPathname, '/home');
    assert.strictEqual(ri.pushedByRoute, '/home');
    assert.strictEqual(ri.position, 1);
    assert.deepEqual(d.pathnames, ['/home', '/details/1']);
    assert.true(canGoBack(d.state));
    assert.false(canGoBack(d.state, 2));
    assert.strictEqual(d.state.currentRouteInfo, ri);
  });

  test('staged params win over the defaults and are carried on the route info', function (assert) {
    const d = new Driver();
    d.push('/home');
    const animation = () => ({}) as never;
    const ri = changed(
      d.push('/details', {
        routeAction: 'push',
        routeDirection: 'back',
        routeAnimation: animation,
      }),
    );
    assert.strictEqual(ri.routeDirection, 'back');
    assert.strictEqual(ri.routeAnimation, animation);
    assert.strictEqual(
      ri.pushedByRoute,
      undefined,
      'only push + forward records the pusher',
    );
  });

  test('prevRouteLastPathname is the lastPathname of the page we left', function (assert) {
    const d = new Driver();
    d.push('/a');
    d.push('/b');
    const ri = changed(d.push('/c'));
    assert.strictEqual(ri.lastPathname, '/b');
    assert.strictEqual(ri.prevRouteLastPathname, '/a');
  });

  test('a replace from app code (replaceWith) keeps the position and the pusher of the replaced page', function (assert) {
    const d = new Driver();
    d.push('/a');
    d.push('/b');
    const ri = changed(d.replace('/c'));
    assert.strictEqual(ri.routeAction, 'replace');
    assert.strictEqual(ri.routeDirection, 'none');
    assert.strictEqual(ri.position, 1);
    assert.strictEqual(ri.lastPathname, '/b');
    assert.strictEqual(ri.pushedByRoute, '/a');
    assert.deepEqual(d.pathnames, ['/a', '/c']);
  });

  test('replacing /child with the page that pushed it does not make it its own pusher', function (assert) {
    const d = new Driver();
    d.push('/home');
    d.push('/child');
    const ri = changed(
      d.replace('/home', { routeAction: 'replace', routeDirection: 'none' }),
    );
    assert.strictEqual(ri.pushedByRoute, undefined);
    assert.deepEqual(d.pathnames, ['/home', '/home']);
  });

  test('navigateRoot: replace + root clears the history', function (assert) {
    const d = new Driver();
    d.push('/a');
    d.push('/b');
    const ri = changed(
      d.replace('/c', { routeAction: 'replace', routeDirection: 'root' }),
    );
    assert.strictEqual(ri.routeDirection, 'root');
    assert.strictEqual(
      ri.pushedByRoute,
      undefined,
      'a root replace has no back target',
    );
    assert.strictEqual(ri.lastPathname, '/b');
    assert.deepEqual(d.pathnames, ['/c']);
    assert.strictEqual(
      d.state.initialHistoryPosition,
      1,
      'the reset history starts at this position',
    );
    assert.false(canGoBack(d.state));
    d.push('/d');
    assert.true(canGoBack(d.state));
  });

  test('push + root (navigateRoot with a push) also clears the history', function (assert) {
    const d = new Driver();
    d.push('/a');
    d.push('/b');
    changed(d.push('/c', { routeAction: 'push', routeDirection: 'root' }));
    assert.deepEqual(d.pathnames, ['/c']);
    assert.strictEqual(d.state.initialHistoryPosition, 2);
    assert.false(canGoBack(d.state));
  });

  test('the same URL again changes nothing', function (assert) {
    const d = new Driver();
    d.push('/a');
    const before = d.current;
    const result = d.replace('/a');
    assert.strictEqual(result.type, 'unchanged');
    assert.strictEqual(d.current, before);
    assert.deepEqual(d.pathnames, ['/a']);
  });

  test('a query-only change is a new entry for the same pathname', function (assert) {
    const d = new Driver();
    d.push('/search');
    const ri = changed(d.push('/search?q=1'));
    assert.strictEqual(ri.pathname, '/search');
    assert.strictEqual(ri.search, '?q=1');
    assert.strictEqual(ri.pushedByRoute, '/search');
    assert.deepEqual(d.pathnames, ['/search', '/search']);
  });

  test('a same-tab push with direction none still records the pusher, except for itself', function (assert) {
    const d = new Driver();
    d.push('/a?x=1');
    const self = changed(
      d.push('/a?x=2', { routeAction: 'push', routeDirection: 'none' }),
    );
    assert.strictEqual(self.pushedByRoute, undefined, 'no self-loop on back');
    const other = changed(
      d.push('/b', { routeAction: 'push', routeDirection: 'none' }),
    );
    assert.strictEqual(other.pushedByRoute, '/a');
  });

  test('redirect with staged params: the params apply to where the redirect landed', function (assert) {
    const d = new Driver();
    d.push('/home');
    // ionRouter.push('/old', 'forward') staged params; a beforeModel redirect replaced /old with /new.
    const ri = changed(
      d.push('/new', { routeAction: 'push', routeDirection: 'forward' }),
    );
    assert.strictEqual(ri.pathname, '/new');
    assert.strictEqual(ri.routeDirection, 'forward');
    assert.strictEqual(ri.pushedByRoute, '/home');
  });
});

module('history-change | browser back and forward', function () {
  test('browser back goes to the entry that pushed the current page, with direction back', function (assert) {
    const d = new Driver();
    d.push('/a');
    const a = d.current;
    d.push('/b');
    const ri = changed(d.go(-1));
    assert.strictEqual(ri.pathname, '/a');
    assert.strictEqual(ri.id, a.id, 'the existing entry is reused');
    assert.strictEqual(ri.routeAction, 'pop');
    assert.strictEqual(ri.routeDirection, 'back');
    assert.strictEqual(ri.lastPathname, '/b');
    assert.strictEqual(ri.position, 0);
    assert.strictEqual(ri.delta, -1);
    assert.deepEqual(
      d.pathnames,
      ['/a', '/b'],
      'traversals keep the forward entries',
    );
    assert.false(canGoBack(d.state));
  });

  test('browser back to a page nobody pushed has direction none', function (assert) {
    const d = new Driver();
    d.push('/a');
    d.push('/b', { routeAction: 'push', routeDirection: 'none' });
    d.push('/c', { routeAction: 'push', routeDirection: 'back' });
    const ri = changed(d.go(-1));
    assert.strictEqual(ri.pathname, '/b');
    assert.strictEqual(ri.routeAction, 'pop');
    assert.strictEqual(ri.routeDirection, 'none');
  });

  test('browser forward is a push with direction forward and does not grow the history', function (assert) {
    const d = new Driver();
    d.push('/a');
    d.push('/b');
    d.go(-1);
    const ri = changed(d.go(1));
    assert.strictEqual(ri.pathname, '/b');
    assert.strictEqual(ri.routeAction, 'push');
    assert.strictEqual(ri.routeDirection, 'forward');
    assert.strictEqual(ri.pushedByRoute, '/a');
    assert.strictEqual(ri.delta, 1);
    assert.strictEqual(ri.position, 1);
    assert.deepEqual(d.pathnames, ['/a', '/b']);
    assert.true(canGoBack(d.state));
  });

  test('multi-step back: go(-3) lands on the right page and remembers the delta', function (assert) {
    const d = new Driver();
    ['/a', '/b', '/c', '/d'].forEach((u) => d.push(u));
    const ri = changed(d.go(-3));
    assert.strictEqual(ri.pathname, '/a');
    assert.strictEqual(ri.routeDirection, 'back');
    assert.strictEqual(ri.lastPathname, '/d');
    assert.strictEqual(ri.delta, -3);
    assert.strictEqual(ri.position, 0);
  });

  test('pushing after going back drops the forward history', function (assert) {
    const d = new Driver();
    ['/a', '/b', '/c'].forEach((u) => d.push(u));
    d.go(-2);
    const ri = changed(d.push('/x'));
    assert.strictEqual(ri.pushedByRoute, '/a');
    assert.strictEqual(ri.position, 1);
    assert.deepEqual(d.pathnames, ['/a', '/x']);
    assert.strictEqual(d.go(1), undefined, 'nothing to go forward to');
  });

  test('replacing after going back replaces the page we are on, not the last one', function (assert) {
    const d = new Driver();
    d.push('/page1');
    d.push('/page2');
    d.go(-1);
    const ri = changed(
      d.replace('/page3', { routeAction: 'replace', routeDirection: 'none' }),
    );
    assert.strictEqual(ri.lastPathname, '/page1');
    assert.deepEqual(d.pathnames, ['/page3']);
  });

  test('positions survive a reload: a history starting at position 5', function (assert) {
    const d = new Driver();
    d.state = createHistoryState(5);
    // A reloaded app whose first entry is at position 5 (the memory adapter is replaced by hand here).
    const r1 = handleHistoryChange(d.state, {
      location: { pathname: '/b', search: '' },
      position: 5,
      action: 'replace',
    });
    assert.strictEqual(changed(r1).position, 5);
    assert.strictEqual(d.state.initialHistoryPosition, 5);
    assert.false(canGoBack(d.state));
    handleHistoryChange(d.state, {
      location: { pathname: '/c', search: '' },
      position: 6,
      action: 'push',
    });
    assert.true(canGoBack(d.state));
  });
});

module('history-change | goBack (IonBackButton)', function () {
  test('linear back is history.back() with the previous entry staged', function (assert) {
    const d = new Driver();
    d.push('/a');
    const a = d.current;
    d.push('/b');
    const plan = planNavigateBack(d.state);
    assert.strictEqual(plan.type, 'back');
    const ri = changed(d.run(plan));
    assert.strictEqual(ri.id, a.id);
    assert.strictEqual(ri.pathname, '/a');
    assert.strictEqual(ri.routeAction, 'pop');
    assert.strictEqual(ri.routeDirection, 'back');
    assert.strictEqual(ri.lastPathname, '/b');
    assert.deepEqual(
      d.pathnames,
      ['/a', '/b'],
      'a traversal keeps the forward entry',
    );
    assert.false(canGoBack(d.state));
  });

  test('back uses the animation of the page being left when none is given', function (assert) {
    const d = new Driver();
    d.push('/a');
    const animation = () => ({}) as never;
    d.push('/b', {
      routeAction: 'push',
      routeDirection: 'forward',
      routeAnimation: animation,
    });
    const plan = planNavigateBack(d.state);
    assert.strictEqual(
      plan.type === 'back' && plan.params.routeAnimation,
      animation,
    );
  });

  test('nothing pushed the page: defaultHref replaces the entry and resets the history', function (assert) {
    const d = new Driver();
    d.push('/details/2');
    const plan = planNavigateBack(d.state, '/home');
    assert.deepEqual(plan, {
      type: 'replace',
      url: '/home',
      params: {
        routeAction: 'pop',
        routeDirection: 'back',
        routeAnimation: undefined,
      },
    });
    const ri = changed(d.run(plan));
    assert.strictEqual(ri.pathname, '/home');
    assert.strictEqual(ri.routeDirection, 'back');
    assert.strictEqual(ri.pushedByRoute, undefined);
    assert.deepEqual(d.pathnames, ['/home']);
  });

  test('nothing pushed the page and no defaultHref: nothing happens', function (assert) {
    const d = new Driver();
    d.push('/details/2');
    assert.deepEqual(planNavigateBack(d.state), { type: 'none' });
  });

  test('back within a tab after visiting another tab goes back with go(delta)', function (assert) {
    // /tabs/tab1 --> child1 --> child2 --> Tab 2 --> Tab 1 (lands on child2) --> back: child1, not tab2.
    const d = new Driver();
    d.push('/tabs/tab1');
    setCurrentTab(d.state, 'tab1');
    d.push('/tabs/tab1/child1');
    setCurrentTab(d.state, 'tab1');
    d.push('/tabs/tab1/child2');
    setCurrentTab(d.state, 'tab1');
    const child1 = d.state.locationHistory.entries[1]!;

    const toTab2 = planChangeTab(d.state, 'tab2', '/tabs/tab2');
    assert.deepEqual(toTab2, {
      type: 'push',
      url: '/tabs/tab2',
      params: { routeAction: 'push', routeDirection: 'none', tab: 'tab2' },
    });
    const tab2 = changed(d.run(toTab2));
    setCurrentTab(d.state, 'tab2');
    assert.strictEqual(tab2.routeDirection, 'none');
    assert.strictEqual(
      tab2.pushedByRoute,
      undefined,
      'a tab is not pushed by another tab',
    );

    const back1 = changed(
      d.run(planChangeTab(d.state, 'tab1', '/tabs/tab1/child2')),
    );
    setCurrentTab(d.state, 'tab1');
    assert.strictEqual(back1.pathname, '/tabs/tab1/child2');
    assert.strictEqual(back1.lastPathname, '/tabs/tab2');
    assert.strictEqual(
      d.current.pushedByRoute,
      '/tabs/tab1/child1',
      'kept: the pusher is in the same tab',
    );
    assert.strictEqual(d.state.locationHistory.tabEntries('tab1')!.length, 3);

    const plan = planNavigateBack(d.state);
    assert.strictEqual(plan.type, 'go');
    assert.strictEqual(plan.type === 'go' && plan.delta, -3);
    const ri = changed(d.run(plan));
    assert.strictEqual(ri.pathname, '/tabs/tab1/child1');
    assert.strictEqual(ri.id, child1.id);
    assert.strictEqual(ri.routeDirection, 'back');
    assert.strictEqual(ri.lastPathname, '/tabs/tab1/child2');
    assert.strictEqual(ri.position, 1);
  });

  test('browser back from a re-activated tab child replaces the URL with the within-tab back target', function (assert) {
    const d = new Driver();
    d.push('/tabs/tab1');
    setCurrentTab(d.state, 'tab1');
    d.push('/tabs/tab1/child');
    setCurrentTab(d.state, 'tab1');
    d.run(planChangeTab(d.state, 'tab2', '/tabs/tab2'));
    setCurrentTab(d.state, 'tab2');
    d.run(planChangeTab(d.state, 'tab1', '/tabs/tab1/child'));
    setCurrentTab(d.state, 'tab1');

    // The browser's linear predecessor is /tabs/tab2, but the page's back target is /tabs/tab1.
    const ri = changed(d.go(-1));
    assert.deepEqual(d.redirects, ['/tabs/tab1']);
    const redirect = d.results[d.results.length - 2]!;
    assert.deepEqual(redirect, {
      type: 'redirect',
      url: '/tabs/tab1',
      params: { routeAction: 'pop', routeDirection: 'back', tab: 'tab1' },
    });
    assert.strictEqual(ri.pathname, '/tabs/tab1');
    assert.strictEqual(ri.routeDirection, 'back');
    assert.strictEqual(ri.tab, 'tab1');
    // Like Vue: pop + browser replace rewrites the past, so the history starts over here.
    assert.deepEqual(d.pathnames, ['/tabs/tab1']);
  });

  test('back to an entry whose position was wiped replaces the URL', function (assert) {
    const h = new LocationHistory();
    const state: HistoryState = {
      locationHistory: h,
      initialHistoryPosition: 0,
      currentHistoryPosition: 1,
      currentRouteInfo: undefined,
    };
    h.add({
      id: 'a',
      pathname: '/t1/a',
      search: '?x=1',
      tab: 't1',
      position: 3,
    });
    h.add({
      id: 'b',
      pathname: '/t1/b',
      search: '',
      tab: 't1',
      position: 1,
      pushedByRoute: '/t1/a',
      lastPathname: '/t2',
    });
    const plan = planNavigateBack(state);
    assert.strictEqual(plan.type, 'replace');
    assert.strictEqual(plan.type === 'replace' && plan.url, '/t1/a?x=1');
    assert.strictEqual(plan.type === 'replace' && plan.params.id, 'a');
  });
});

module('history-change | tabs', function () {
  test('changeTab keeps the saved query unless the href has its own, and strips the fragment', function (assert) {
    const d = new Driver();
    d.push('/tabs/tab1?sort=asc');
    setCurrentTab(d.state, 'tab1');
    d.push('/tabs/tab2');
    setCurrentTab(d.state, 'tab2');
    const keep = planChangeTab(d.state, 'tab1', '/tabs/tab1#top');
    assert.strictEqual(
      keep.type === 'push' && keep.url,
      '/tabs/tab1?sort=asc#top',
    );
    const own = planChangeTab(d.state, 'tab1', '/tabs/tab1?sort=desc');
    assert.strictEqual(own.type === 'push' && own.url, '/tabs/tab1?sort=desc');
    assert.deepEqual(planChangeTab(d.state, 'tab1', undefined), {
      type: 'none',
    });
  });

  test('resetTab goes back to the first entry of the tab', function (assert) {
    const d = new Driver();
    d.push('/tabs/tab1');
    setCurrentTab(d.state, 'tab1');
    d.push('/tabs/tab1/a');
    setCurrentTab(d.state, 'tab1');
    d.push('/tabs/tab1/b');
    setCurrentTab(d.state, 'tab1');
    const plan = planResetTab(d.state, 'tab1', '/tabs/tab1');
    assert.deepEqual(plan, { type: 'go', delta: -2 });
    const ri = changed(d.run(plan));
    assert.strictEqual(ri.pathname, '/tabs/tab1');
  });

  test('resetTab on the first entry of a deep-loaded tab child replaces it with the tab root', function (assert) {
    const d = new Driver();
    d.push('/tabs/tab1/child');
    setCurrentTab(d.state, 'tab1');
    assert.deepEqual(planResetTab(d.state, 'tab1', '/tabs/tab1'), {
      type: 'replace',
      url: '/tabs/tab1',
      params: { routeAction: 'pop', routeDirection: 'back', tab: 'tab1' },
    });
    assert.deepEqual(planResetTab(d.state, 'tab1', '/tabs/tab1/child'), {
      type: 'none',
    });
  });

  test('resetTab for a tab with no history replaces the current entry with the tab root', function (assert) {
    const d = new Driver();
    d.push('/elsewhere');
    assert.strictEqual(
      planResetTab(d.state, 'tab3', '/tabs/tab3').type,
      'replace',
    );
    assert.deepEqual(planResetTab(d.state, 'tab3'), { type: 'none' });
  });

  test('setCurrentTab tags the current entry with its tab', function (assert) {
    const d = new Driver();
    d.push('/tabs/tab1');
    const ri = setCurrentTab(d.state, 'tab1')!;
    assert.strictEqual(ri.tab, 'tab1');
    assert.strictEqual(d.current.tab, 'tab1', 'currentRouteInfo follows');
    assert.strictEqual(
      d.state.locationHistory.getCurrentRouteInfoForTab('tab1')!.id,
      ri.id,
    );
  });

  test('setCurrentTab drops a pusher that lives in another tab', function (assert) {
    const h = new LocationHistory();
    const state: HistoryState = {
      locationHistory: h,
      initialHistoryPosition: 0,
      currentHistoryPosition: 1,
      currentRouteInfo: undefined,
    };
    h.add({
      id: 'a',
      pathname: '/tabs/tab2',
      search: '',
      tab: 'tab2',
      position: 0,
    });
    h.add({
      id: 'b',
      pathname: '/tabs/tab1',
      search: '',
      position: 1,
      pushedByRoute: '/tabs/tab2',
      lastPathname: '/x',
    });
    const ri = setCurrentTab(state, 'tab1')!;
    assert.strictEqual(ri.tab, 'tab1');
    assert.strictEqual(ri.pushedByRoute, undefined);
  });

  test('switching tabs back and forth keeps one entry per tab stack', function (assert) {
    const d = new Driver();
    d.push('/tabs/tab1');
    setCurrentTab(d.state, 'tab1');
    d.run(planChangeTab(d.state, 'tab2', '/tabs/tab2'));
    setCurrentTab(d.state, 'tab2');
    d.run(planChangeTab(d.state, 'tab1', '/tabs/tab1'));
    setCurrentTab(d.state, 'tab1');
    assert.strictEqual(d.state.locationHistory.size(), 3);
    assert.strictEqual(d.state.locationHistory.tabEntries('tab1')!.length, 1);
    assert.strictEqual(d.state.locationHistory.tabEntries('tab2')!.length, 1);
    assert.strictEqual(d.current.routeDirection, 'none');
  });
});
