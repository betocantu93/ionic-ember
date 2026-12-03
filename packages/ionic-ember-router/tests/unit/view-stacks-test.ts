import { module, test } from 'qunit';
import { createCache, getValue } from '@glimmer/tracking/primitives/cache';
import { ViewStacks } from '#src/core/view-stacks.ts';
import {
  stableStringify,
  viewKey,
  type ViewItem,
} from '#src/core/view-item.ts';
import type { ResolvedLevel } from '#src/core/route-info.ts';

const component = {};
const owner = {};

function level(
  name: string,
  paramValues: Record<string, unknown> = {},
  pathname = '/',
): ResolvedLevel {
  return {
    name,
    paramValues,
    pathname,
    component,
    model: { name, paramValues },
    controller: {},
    owner,
  };
}

/** Adds a mounted view for `name` + params at `pathname`. */
function addView(
  stacks: ViewStacks,
  outletId: string,
  name: string,
  pathname: string,
  params = {},
): ViewItem {
  const item = stacks.createViewItem(outletId, level(name, params, pathname), {
    pathname,
  });
  item.mount = true;
  stacks.add(item);
  return item;
}

module('view-stacks | keys', function () {
  test('stableStringify sorts keys at every depth and drops undefined members', function (assert) {
    assert.strictEqual(
      stableStringify({ b: 1, a: '2' }),
      stableStringify({ a: '2', b: 1 }),
    );
    assert.strictEqual(
      stableStringify({ a: { d: 1, c: 2 } }),
      '{"a":{"c":2,"d":1}}',
    );
    assert.strictEqual(stableStringify({ a: undefined }), '{}');
    assert.strictEqual(stableStringify([1, 'x']), '[1,"x"]');
    assert.notStrictEqual(
      stableStringify({ id: 1 }),
      stableStringify({ id: '1' }),
      'types are kept',
    );
  });

  test('key is the route name plus its own params', function (assert) {
    assert.strictEqual(viewKey('item', { id: '1' }), 'item|{"id":"1"}');
    assert.strictEqual(viewKey('home', {}), 'home|{}');
    assert.strictEqual(viewKey('home', undefined), 'home|{}');
    assert.notStrictEqual(
      viewKey('item', { id: '1' }),
      viewKey('item', { id: '2' }),
    );
  });

  test('same route twice with different params gives two view items, both mounted', function (assert) {
    const stacks = new ViewStacks();
    const one = addView(stacks, 'o1', 'item', '/item/1', { id: '1' });
    const two = addView(stacks, 'o1', 'item', '/item/2', { id: '2' });
    assert.notStrictEqual(one.key, two.key);
    assert.notStrictEqual(one.id, two.id);
    assert.deepEqual(
      stacks.getChildrenToRender('o1').map((v) => v.pathname),
      ['/item/1', '/item/2'],
    );
    assert.deepEqual(
      one.model,
      { name: 'item', paramValues: { id: '1' } },
      'each keeps the model it was created with',
    );
    assert.strictEqual(stacks.findViewItemByKey('item|{"id":"2"}', 'o1'), two);
  });
});

module('view-stacks | stacks', function () {
  test('add, remove, clear and size', function (assert) {
    const stacks = new ViewStacks();
    assert.strictEqual(stacks.size(), 0);
    const a = addView(stacks, 'o1', 'a', '/a');
    addView(stacks, 'o2', 'b', '/b');
    assert.strictEqual(stacks.size(), 2);
    assert.strictEqual(stacks.getViewStack('o1')!.length, 1);
    stacks.remove(a, 'o1');
    assert.strictEqual(stacks.getViewStack('o1')!.length, 0);
    assert.throws(() => stacks.remove(a), /outletId required/);
    stacks.clear('o2');
    assert.strictEqual(stacks.getViewStack('o2'), undefined);
    assert.strictEqual(stacks.size(), 1);
  });

  test('getChildrenToRender returns mounted views only, in stack order', function (assert) {
    const stacks = new ViewStacks();
    const a = addView(stacks, 'o1', 'a', '/a');
    addView(stacks, 'o1', 'b', '/b');
    a.mount = false;
    assert.deepEqual(
      stacks.getChildrenToRender('o1').map((v) => v.pathname),
      ['/b'],
    );
    assert.deepEqual(stacks.getChildrenToRender('nope'), []);
  });

  test('getChildrenToRender is tracked: add, mount and clear invalidate it', function (assert) {
    const stacks = new ViewStacks();
    let runs = 0;
    const cache = createCache(() => {
      runs++;
      return stacks.getChildrenToRender('o1').map((v) => v.pathname);
    });
    assert.deepEqual(getValue(cache), []);
    const a = addView(stacks, 'o1', 'a', '/a');
    assert.deepEqual(
      getValue(cache),
      ['/a'],
      'stack created after the first read',
    );
    assert.deepEqual(getValue(cache), ['/a']);
    assert.strictEqual(runs, 2, 'no recompute without a change');
    addView(stacks, 'o1', 'b', '/b');
    assert.deepEqual(getValue(cache), ['/a', '/b']);
    a.mount = false;
    assert.deepEqual(getValue(cache), ['/b']);
    a.model = 'new model';
    getValue(cache);
    assert.strictEqual(runs, 4, 'a model change does not re-render the list');
    stacks.clear('o1');
    assert.deepEqual(getValue(cache), []);
  });

  test('registerIonPage binds the element; reset forgets it', function (assert) {
    const stacks = new ViewStacks();
    const a = addView(stacks, 'o1', 'a', '/a');
    const el = document.createElement('div');
    stacks.registerIonPage(a, el);
    assert.strictEqual(a.ionPageElement, el);
    assert.true(a.ionRoute);
    a.reset();
    assert.false(a.mount);
    assert.strictEqual(a.ionPageElement, undefined);
    assert.false(a.ionRoute);
  });
});

module('view-stacks | lookup', function () {
  test('without a resolver, views match on the pathname they were created for', function (assert) {
    const stacks = new ViewStacks();
    const one = addView(stacks, 'o1', 'item', '/item/1', { id: '1' });
    const two = addView(stacks, 'o1', 'item', '/item/2', { id: '2' });
    assert.strictEqual(
      stacks.findViewItemByRouteInfo({ pathname: '/item/2' }, 'o1'),
      two,
    );
    assert.strictEqual(stacks.findViewItemByPathname('/item/1', 'o1'), one);
    assert.strictEqual(
      stacks.findViewItemByPathname('/item/3', 'o1'),
      undefined,
    );
    assert.strictEqual(
      stacks.findViewItemByPathname('', 'o1'),
      undefined,
      'empty path matches nothing',
    );
    assert.strictEqual(
      stacks.findViewItemByPathname('/item/1', 'o2'),
      undefined,
      'unknown outlet',
    );
    assert.strictEqual(
      stacks.findViewItemByPathname('/item/1'),
      one,
      'no outlet: search every stack',
    );
  });

  test('with a resolver, a pathname matches the view of the level it renders in each outlet', function (assert) {
    // /tabs/tab1/child renders tabs > tabs.tab1 > tabs.tab1.child; '/item/:id' renders item.
    const resolve = (pathname: string) => {
      if (pathname.startsWith('/tabs/tab1')) {
        const keys = [viewKey('tabs', {}), viewKey('tabs.tab1', {})];
        if (pathname === '/tabs/tab1/child')
          keys.push(viewKey('tabs.tab1.child', {}));
        else keys.push(viewKey('tabs.tab1.index', {}));
        return keys;
      }
      const m = /^\/item\/(\w+)$/.exec(pathname);
      return m ? [viewKey('item', { id: m[1] })] : undefined;
    };
    const stacks = new ViewStacks(resolve);
    const tabs = addView(stacks, 'root', 'tabs', '/tabs/tab1');
    const item1 = addView(stacks, 'root', 'item', '/item/1', { id: '1' });
    const item2 = addView(stacks, 'root', 'item', '/item/2', { id: '2' });
    const index = addView(stacks, 'tab1', 'tabs.tab1.index', '/tabs/tab1');
    const child = addView(
      stacks,
      'tab1',
      'tabs.tab1.child',
      '/tabs/tab1/child',
    );

    assert.strictEqual(
      stacks.findViewItemByPathname('/tabs/tab1/child', 'root'),
      tabs,
      'parent level reused',
    );
    assert.strictEqual(
      stacks.findViewItemByPathname('/tabs/tab1/child', 'tab1'),
      child,
    );
    assert.strictEqual(
      stacks.findViewItemByPathname('/tabs/tab1', 'tab1'),
      index,
    );
    assert.strictEqual(stacks.findViewItemByPathname('/item/2', 'root'), item2);
    assert.strictEqual(
      stacks.findViewItemByPathname('/item/1', 'root'),
      item1,
      '/item/1 and /item/2 do not share a view',
    );
    assert.strictEqual(
      stacks.findViewItemByPathname('/nowhere', 'root'),
      undefined,
    );
  });

  test('findLeavingViewItemByRouteInfo uses lastPathname and requires a registered page by default', function (assert) {
    const stacks = new ViewStacks();
    const a = addView(stacks, 'o1', 'a', '/a');
    assert.strictEqual(
      stacks.findLeavingViewItemByRouteInfo({ lastPathname: '/a' }, 'o1'),
      undefined,
    );
    assert.strictEqual(
      stacks.findLeavingViewItemByRouteInfo(
        { lastPathname: '/a' },
        'o1',
        false,
      ),
      a,
    );
    stacks.registerIonPage(a, document.createElement('div'));
    assert.strictEqual(
      stacks.findLeavingViewItemByRouteInfo({ lastPathname: '/a' }, 'o1'),
      a,
    );
    assert.strictEqual(
      stacks.findLeavingViewItemByRouteInfo({ lastPathname: undefined }, 'o1'),
      undefined,
    );
  });
});

module('view-stacks | unmount and remount', function () {
  function fourPages() {
    const stacks = new ViewStacks();
    const views = ['/home', '/page2', '/page3', '/page4'].map((p) =>
      addView(stacks, 'o1', p.slice(1), p),
    );
    return { stacks, views };
  }
  const mounted = (stacks: ViewStacks) =>
    stacks.getChildrenToRender('o1').map((v) => v.pathname);

  test('unmountLeavingViews unmounts the views between the entering view and delta', function (assert) {
    const { stacks, views } = fourPages();
    // go(-3) from /page4 to /home: /page4 is unmounted by the caller, /page2 and /page3 here.
    stacks.unmountLeavingViews('o1', views[0]!, -3);
    assert.deepEqual(mounted(stacks), ['/home', '/page4']);
  });

  test('unmountLeavingViews clamps delta to the stack, and ignores unknown views', function (assert) {
    const { stacks, views } = fourPages();
    stacks.unmountLeavingViews('o1', views[1]!, -10);
    assert.deepEqual(mounted(stacks), ['/home', '/page2']);
    const other = new ViewStacks().createViewItem('o1', level('x'), {
      pathname: '/x',
    });
    stacks.unmountLeavingViews('o1', other, -2);
    stacks.unmountLeavingViews('nope', views[0]!, -2);
    assert.deepEqual(mounted(stacks), ['/home', '/page2']);
  });

  test('unmountLeavingViews with the default delta unmounts nothing', function (assert) {
    const { stacks, views } = fourPages();
    stacks.unmountLeavingViews('o1', views[0]!);
    assert.strictEqual(mounted(stacks).length, 4);
  });

  test('mountIntermediaryViews remounts the views skipped by go(n), bounded by delta', function (assert) {
    const { stacks, views } = fourPages();
    views.slice(1).forEach((v) => (v.mount = false));
    // go(2) from /home lands on /page3: /page2 is remounted, /page4 is not.
    stacks.mountIntermediaryViews('o1', views[0]!, 2);
    assert.deepEqual(mounted(stacks), ['/home', '/page2']);
    stacks.mountIntermediaryViews('o1', views[0]!, 99);
    assert.deepEqual(mounted(stacks), ['/home', '/page2', '/page3', '/page4']);
  });

  test('cleanupAfterTransition: replace unmounts the leaving view', function (assert) {
    const { stacks, views } = fourPages();
    stacks.cleanupAfterTransition('o1', views[1]!, views[0]!, {
      routeAction: 'replace',
      routeDirection: 'none',
    });
    assert.deepEqual(mounted(stacks), ['/page2', '/page3', '/page4']);
  });

  test('cleanupAfterTransition: push forward keeps the leaving view mounted', function (assert) {
    const { stacks, views } = fourPages();
    stacks.cleanupAfterTransition('o1', views[1]!, views[0]!, {
      routeAction: 'push',
      routeDirection: 'forward',
    });
    assert.strictEqual(mounted(stacks).length, 4);
  });

  test('cleanupAfterTransition: push forward over several entries remounts the skipped views', function (assert) {
    const { stacks, views } = fourPages();
    views.slice(1).forEach((v) => (v.mount = false));
    views[2]!.mount = true;
    stacks.cleanupAfterTransition('o1', views[2]!, views[0]!, {
      routeAction: 'push',
      routeDirection: 'forward',
      delta: 2,
    });
    assert.deepEqual(mounted(stacks), ['/home', '/page2', '/page3']);
  });

  test('cleanupAfterTransition: pop back unmounts the leaving view and those between', function (assert) {
    const { stacks, views } = fourPages();
    stacks.cleanupAfterTransition('o1', views[0]!, views[3]!, {
      routeAction: 'pop',
      routeDirection: 'back',
      delta: -3,
    });
    assert.deepEqual(mounted(stacks), ['/home']);
  });

  test('cleanupAfterTransition: a tab switch (direction none) unmounts nothing', function (assert) {
    const { stacks, views } = fourPages();
    stacks.cleanupAfterTransition('o1', views[0]!, views[3]!, {
      routeAction: 'push',
      routeDirection: 'none',
    });
    stacks.cleanupAfterTransition('o1', views[0]!, views[3]!, {
      routeAction: 'pop',
      routeDirection: 'none',
    });
    assert.strictEqual(mounted(stacks).length, 4);
  });

  test('cleanupAfterTransition: with several stacks (non-linear), back unmounts only the leaving view', function (assert) {
    const { stacks, views } = fourPages();
    addView(stacks, 'o2', 'other', '/other');
    stacks.cleanupAfterTransition('o1', views[0]!, views[3]!, {
      routeAction: 'pop',
      routeDirection: 'back',
      delta: -3,
    });
    assert.deepEqual(mounted(stacks), ['/home', '/page2', '/page3']);
  });
});
