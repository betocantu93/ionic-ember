/**
 * Port of IONIC/packages/react/src/routing/__tests__/LocationHistory.spec.ts (TEST-PLAN rows 1-15), driven through
 * `LocationHistory.add` with `position` supplied (Vue-style API), plus tests of the Vue-only members.
 */
import { module, test } from 'qunit';
import { LocationHistory } from '#src/core/location-history.ts';
import type { RouteAction, RouteInfo } from '#src/core/route-info.ts';

let ids = 0;

function createRoute(
  pathname = '',
  prevRoute?: RouteInfo,
  tab?: string,
  routeAction: RouteAction = 'push',
  position?: number,
): RouteInfo {
  return {
    id: `r${++ids}`,
    lastPathname: prevRoute?.pathname,
    prevRouteLastPathname: prevRoute?.lastPathname,
    routeAction,
    routeDirection: 'forward',
    pushedByRoute: prevRoute?.pathname,
    pathname,
    tab,
    search: '',
    position:
      position ??
      (prevRoute?.position !== undefined ? prevRoute.position + 1 : 0),
  };
}

function setup(hooks: NestedHooks, arrange: (h: LocationHistory) => void) {
  const ctx = { locationHistory: new LocationHistory() };
  hooks.beforeEach(function () {
    ctx.locationHistory = new LocationHistory();
    arrange(ctx.locationHistory);
  });
  return ctx;
}

function currentRoute(h: LocationHistory): RouteInfo {
  return h.current()!;
}

/** Vue-style: whether the current position can go back, with positions. */
function canGoBack(h: LocationHistory): boolean {
  return h.canGoBack(1, 0, currentRoute(h).position);
}

function popRoute(h: LocationHistory) {
  const previous = { ...h.previous()! };
  previous.routeDirection = 'back';
  previous.routeAction = 'pop';
  h.add(previous);
}

module('location-history | Popping history', function () {
  module('page1 > page2', function (hooks) {
    const ctx = setup(hooks, (h) => {
      const firstRoute = createRoute('/page1');
      const secondRoute = createRoute('/page2', firstRoute);
      h.add(firstRoute);
      h.add(secondRoute);
    });

    test('then should be at /page2 canGoBack should be true', function (assert) {
      assert.strictEqual(currentRoute(ctx.locationHistory).pathname, '/page2');
      assert.true(canGoBack(ctx.locationHistory));
    });

    test('when going back, should be on /page1 and canGoBack should be false', function (assert) {
      popRoute(ctx.locationHistory);
      assert.strictEqual(currentRoute(ctx.locationHistory).pathname, '/page1');
      assert.false(canGoBack(ctx.locationHistory));
    });
  });

  module('tab1 > tab2 > Back', function (hooks) {
    const ctx = setup(hooks, (h) => {
      const tab1Route = createRoute('/tab1', undefined, 'tab1');
      const tab2Route = createRoute('/tab2', tab1Route, 'tab2');
      h.add(tab1Route);
      h.add(tab2Route);
      popRoute(h);
    });

    test('then should be on tab1 and should not be able to go back', function (assert) {
      assert.strictEqual(currentRoute(ctx.locationHistory).pathname, '/tab1');
      assert.false(canGoBack(ctx.locationHistory));
    });
  });

  module('tab1 > tab2 > tab3', function (hooks) {
    const ctx = setup(hooks, (h) => {
      const tab1Route = createRoute('/tab1', undefined, 'tab1');
      const tab2Route = createRoute('/tab2', tab1Route, 'tab2');
      const tab3Route = createRoute('/tab3', tab2Route, 'tab3');
      h.add(tab1Route);
      h.add(tab2Route);
      h.add(tab3Route);
    });

    test('when back once, then should be on tab2 and should be able to go back', function (assert) {
      popRoute(ctx.locationHistory);
      assert.strictEqual(currentRoute(ctx.locationHistory).pathname, '/tab2');
      // React's spec asserts `canGoBack` (the function) is truthy; this calls it.
      assert.true(canGoBack(ctx.locationHistory));
    });

    test('when going back twice, should be on tab1 and not be able to go back', function (assert) {
      popRoute(ctx.locationHistory);
      popRoute(ctx.locationHistory);
      assert.strictEqual(currentRoute(ctx.locationHistory).pathname, '/tab1');
      assert.false(canGoBack(ctx.locationHistory));
    });
  });

  module('tab1 > tab1/details/1, then tab1/details/2', function (hooks) {
    const ctx = setup(hooks, (h) => {
      const homeRoute = createRoute('/tab1', undefined, 'tab1', 'push', 0);
      const details1Route = createRoute(
        '/tab1/details/1',
        undefined,
        'tab1',
        'push',
        1,
      );
      const details2Route = createRoute(
        '/tab1/details/2',
        undefined,
        'tab1',
        'push',
        2,
      );
      h.add(homeRoute);
      h.add(details1Route);
      h.add(details2Route);
    });

    test('then should be at details2 and able to go back', function (assert) {
      assert.strictEqual(
        currentRoute(ctx.locationHistory).pathname,
        '/tab1/details/2',
      );
      assert.true(canGoBack(ctx.locationHistory));
    });

    test('when going back, should be at details1 and able to go back', function (assert) {
      popRoute(ctx.locationHistory);
      assert.strictEqual(
        currentRoute(ctx.locationHistory).pathname,
        '/tab1/details/1',
      );
      assert.true(canGoBack(ctx.locationHistory));
    });

    test('when going back twice, should be at home and not able to go back', function (assert) {
      popRoute(ctx.locationHistory);
      popRoute(ctx.locationHistory);
      assert.strictEqual(currentRoute(ctx.locationHistory).pathname, '/tab1');
      assert.false(canGoBack(ctx.locationHistory));
    });
  });
});

module('location-history | Switching tabs', function () {
  module('tab1 > tab2 > tab1', function (hooks) {
    const ctx = setup(hooks, (h) => {
      const tab1Route = createRoute('/tab1', undefined, 'tab1');
      const tab2Route = createRoute('/tab2', tab1Route, 'tab2');
      const tab1_2Route = createRoute('/tab1', tab2Route, 'tab1');
      h.add(tab1Route);
      h.add(tab2Route);
      h.add(tab1_2Route);
    });

    test('then locationHistory should have 3 entries', function (assert) {
      assert.strictEqual(ctx.locationHistory.entries.length, 3);
    });

    test('then tab1 and tab2 should have one entry', function (assert) {
      assert.strictEqual(ctx.locationHistory.tabEntries('tab1')!.length, 1);
      assert.strictEqual(ctx.locationHistory.tabEntries('tab2')!.length, 1);
    });
  });

  module('tab1 > tab2 > tab3 > Back', function (hooks) {
    const ctx = setup(hooks, (h) => {
      const tab1Route = createRoute('/tab1', undefined, 'tab1');
      const tab2Route = createRoute('/tab2', tab1Route, 'tab2');
      const tab3Route = createRoute('/tab3', tab2Route, 'tab3');
      h.add(tab1Route);
      h.add(tab2Route);
      h.add(tab3Route);
      popRoute(h);
    });

    test('when going back, then locationHistory should have 2 entries', function (assert) {
      assert.strictEqual(ctx.locationHistory.entries.length, 2);
    });

    test('when going back, then tab1, tab2, and tab3 should have one entry', function (assert) {
      assert.strictEqual(ctx.locationHistory.tabEntries('tab1')!.length, 1);
      assert.strictEqual(ctx.locationHistory.tabEntries('tab2')!.length, 1);
      assert.strictEqual(ctx.locationHistory.tabEntries('tab3')!.length, 1);
    });
  });
});

module('location-history | Replacing history', function () {
  module(
    'tab1 > tab1/details/1, tab1/details/2, Replace to tab1/details/3',
    function (hooks) {
      const ctx = setup(hooks, (h) => {
        const homeRoute = createRoute('/tab1', undefined, 'tab1');
        const details1Route = createRoute('/tab1/details/1', homeRoute, 'tab1');
        const details2Route = createRoute(
          '/tab1/details/2',
          details1Route,
          'tab1',
        );
        // A replace keeps the position of the entry it replaces.
        const details3Route = createRoute(
          '/tab1/details/3',
          details2Route,
          'tab1',
          'replace',
          details2Route.position,
        );
        h.add(homeRoute);
        h.add(details1Route);
        h.add(details2Route);
        h.add(details3Route);
      });

      test('then should be at details3', function (assert) {
        assert.strictEqual(
          currentRoute(ctx.locationHistory).pathname,
          '/tab1/details/3',
        );
      });

      test('tab1 history should have 3 entries and they should have correct paths', function (assert) {
        const tab1 = ctx.locationHistory.tabEntries('tab1')!;
        assert.strictEqual(tab1.length, 3);
        assert.strictEqual(tab1[0]!.pathname, '/tab1');
        assert.strictEqual(tab1[1]!.pathname, '/tab1/details/1');
        assert.strictEqual(tab1[2]!.pathname, '/tab1/details/3');
      });

      test('locationHistory should have 3 entries and they should have correct paths', function (assert) {
        const entries = ctx.locationHistory.entries;
        assert.strictEqual(entries.length, 3);
        assert.strictEqual(entries[0]!.pathname, '/tab1');
        assert.strictEqual(entries[1]!.pathname, '/tab1/details/1');
        assert.strictEqual(entries[2]!.pathname, '/tab1/details/3');
      });
    },
  );
});

module('location-history | Vue members', function () {
  test('replace without a position replaces the last entry (React semantics)', function (assert) {
    const h = new LocationHistory();
    const a = { ...createRoute('/a'), position: undefined };
    const b = { ...createRoute('/b', a), position: undefined };
    const c = {
      ...createRoute('/c', b, undefined, 'replace'),
      position: undefined,
    };
    h.add(a);
    h.add(b);
    h.add(c);
    assert.deepEqual(h.getPathnames(), ['/a', '/c']);
  });

  test('replace when nothing sits at its position appends (handleHistoryChange already cleared)', function (assert) {
    const h = new LocationHistory();
    const a = createRoute('/a');
    h.add(a);
    h.add(createRoute('/b', a, undefined, 'replace', 1));
    assert.deepEqual(h.getPathnames(), ['/a', '/b']);
  });

  test('root direction clears everything before adding', function (assert) {
    const h = new LocationHistory();
    const a = createRoute('/a', undefined, 'tab1');
    const b = createRoute('/b', a, 'tab1');
    h.add(a);
    h.add(b);
    h.add({ ...createRoute('/c', b), routeDirection: 'root' });
    assert.deepEqual(h.getPathnames(), ['/c']);
    assert.strictEqual(
      h.tabEntries('tab1')!.length,
      0,
      'tab stacks are emptied, not deleted',
    );
    assert.false(h.canGoBack());
  });

  test('pop unwinds to the matching entry by id', function (assert) {
    const h = new LocationHistory();
    const a = createRoute('/a');
    const b = createRoute('/b', a);
    const c = createRoute('/c', b);
    h.add(a);
    h.add(b);
    h.add(c);
    h.add({ ...a, routeAction: 'pop', routeDirection: 'back' });
    assert.deepEqual(h.getPathnames(), ['/a']);
    assert.strictEqual(
      h.current()!.routeAction,
      'pop',
      'the entry is replaced by the updated one',
    );
  });

  test('clearHistory(routeInfo) drops that position and later, in its tab only', function (assert) {
    const h = new LocationHistory();
    const t1 = createRoute('/tabs/tab1', undefined, 'tab1');
    const t1c = createRoute('/tabs/tab1/child', t1, 'tab1');
    const t2 = createRoute('/tabs/tab2', t1c, 'tab2');
    h.add(t1);
    h.add(t1c);
    h.add(t2);
    h.clearHistory(t1c);
    assert.deepEqual(h.getPathnames(), ['/tabs/tab1']);
    assert.deepEqual(
      h.tabEntries('tab1')!.map((r) => r.pathname),
      ['/tabs/tab1'],
    );
    assert.strictEqual(
      h.tabEntries('tab2')!.length,
      1,
      'other tabs untouched when the entry has a tab',
    );
  });

  test('clearHistory(routeInfo) without a tab searches every tab stack', function (assert) {
    const h = new LocationHistory();
    const page = createRoute('/non-tabs-page');
    const t1 = createRoute('/tabs/tab1', page, 'tab1');
    h.add(page);
    h.add(t1);
    h.clearHistory({ ...createRoute('/non-tabs-page'), position: 1 });
    assert.deepEqual(h.getPathnames(), ['/non-tabs-page']);
    assert.strictEqual(h.tabEntries('tab1')!.length, 0);
  });

  test('clearHistory(routeInfo) for an unknown position does nothing', function (assert) {
    const h = new LocationHistory();
    h.add(createRoute('/a'));
    h.clearHistory({ ...createRoute('/x'), position: 7 });
    assert.strictEqual(h.size(), 1);
  });

  test('current(initial, current) indexes by position, falling back to the last entry', function (assert) {
    const h = new LocationHistory();
    const a = createRoute('/a', undefined, undefined, 'push', 5);
    const b = createRoute('/b', a);
    h.add(a);
    h.add(b);
    assert.strictEqual(h.current(5, 5)!.pathname, '/a');
    assert.strictEqual(h.current(5, 6)!.pathname, '/b');
    assert.strictEqual(h.current(5, 9)!.pathname, '/b');
    assert.strictEqual(h.current()!.pathname, '/b');
    assert.true(h.canGoBack(1, 5, 6));
    assert.false(h.canGoBack(2, 5, 6));
    assert.false(h.canGoBack(1, 5, 5));
  });

  test('findLastLocation follows pushedByRoute, or indexes back by delta', function (assert) {
    const h = new LocationHistory();
    const a = createRoute('/a');
    const b = createRoute('/b', a);
    const c = createRoute('/c', b);
    const d = createRoute('/d', c);
    [a, b, c, d].forEach((r) => h.add(r));
    assert.strictEqual(h.findLastLocation(d)!.pathname, '/c');
    assert.strictEqual(
      h.findLastLocation(d, -3)!.pathname,
      '/a',
      'go(-3) from /d',
    );

    const t = new LocationHistory();
    const t1 = createRoute('/t1', undefined, 'tab1');
    const t1a = createRoute('/t1/a', t1, 'tab1');
    const t1b = createRoute('/t1/b', t1a, 'tab1');
    [t1, t1a, t1b].forEach((r) => t.add(r));
    assert.strictEqual(t.findLastLocation(t1b)!.pathname, '/t1/a');
    assert.strictEqual(
      t.findLastLocation(t1b, -2)!.pathname,
      '/t1',
      'tab stack indexed by delta',
    );
  });

  test('first/current route info for a tab; none for routes without a tab', function (assert) {
    const h = new LocationHistory();
    const t1 = createRoute('/t1', undefined, 'tab1');
    const t1a = createRoute('/t1/a', t1, 'tab1');
    h.add(t1);
    h.add(t1a);
    assert.strictEqual(h.getFirstRouteInfoForTab('tab1'), t1);
    assert.strictEqual(h.getCurrentRouteInfoForTab('tab1'), t1a);
    assert.strictEqual(h.getCurrentRouteInfoForTab('tab2'), undefined);
    assert.strictEqual(h.getCurrentRouteInfoForTab(undefined), undefined);
  });

  test('update replaces the entry by id and moves it into its tab', function (assert) {
    const h = new LocationHistory();
    const a = createRoute('/tabs/tab1');
    h.add(a);
    h.update({ ...a, tab: 'tab1' });
    assert.strictEqual(h.current()!.tab, 'tab1');
    assert.strictEqual(h.tabEntries('tab1')!.length, 1);
    h.update({ ...a, tab: 'tab1', pushedByRoute: '/x' });
    assert.strictEqual(h.tabEntries('tab1')!.length, 1, 'updated in place');
    assert.strictEqual(h.tabEntries('tab1')![0]!.pushedByRoute, '/x');
  });

  test('a tab stack treats an entry with the same pathname and search as the same entry', function (assert) {
    const h = new LocationHistory();
    const t1 = createRoute('/t1', undefined, 'tab1');
    h.add(t1);
    h.add({ ...createRoute('/t1', t1, 'tab1'), search: '?a=1' });
    assert.strictEqual(
      h.tabEntries('tab1')!.length,
      2,
      'different search: two entries',
    );
    h.add({ ...createRoute('/t1', t1, 'tab1'), search: '?a=1' });
    assert.strictEqual(
      h.tabEntries('tab1')!.length,
      2,
      'same pathname + search: replaced',
    );
    assert.strictEqual(h.size(), 3, 'global history keeps every entry');
  });
});
