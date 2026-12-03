import { module, test } from 'qunit';
import { BrowserHistoryAdapter, POSITION_KEY } from '#src/history/browser.ts';

/** Synchronous stand-in for `window.history` (the real `go` is async and would leave the test page). */
class FakeHistory {
  entries: unknown[] = [{ path: '/', uuid: 1 }];
  index = 0;
  gone: number[] = [];

  get state(): unknown {
    return this.entries[this.index];
  }
  get length(): number {
    return this.entries.length;
  }
  /** What Ember's HistoryLocation does on transitionTo. */
  pushState(state: unknown) {
    this.entries.splice(this.index + 1, Infinity, state);
    this.index++;
  }
  replaceState(state: unknown) {
    this.entries[this.index] = state;
  }
  go(delta: number) {
    this.gone.push(delta);
  }
  /** What the browser does on back/forward. */
  traverse(delta: number) {
    this.index += delta;
  }
}

module('browser-history', function () {
  test('the first read is a replace at history.length - 1, stamped into the state', function (assert) {
    const history = new FakeHistory();
    history.entries.unshift({ other: 'site' });
    history.index = 1;
    const adapter = new BrowserHistoryAdapter(history);
    assert.deepEqual(adapter.read({ url: '/', replace: false }), {
      position: 1,
      action: 'replace',
    });
    assert.deepEqual(
      history.state,
      { path: '/', uuid: 1, [POSITION_KEY]: 1 },
      "Ember's path and uuid are kept",
    );
    assert.true(adapter.canUseBrowserHistory);
  });

  test('new entries are pushes or replaces; positions follow', function (assert) {
    const history = new FakeHistory();
    const adapter = new BrowserHistoryAdapter(history);
    adapter.read({ url: '/', replace: false });
    history.pushState({ path: '/a', uuid: 2 });
    assert.deepEqual(adapter.read({ url: '/a', replace: false }), {
      position: 1,
      action: 'push',
    });
    history.replaceState({ path: '/b', uuid: 3 });
    assert.deepEqual(adapter.read({ url: '/b', replace: true }), {
      position: 1,
      action: 'replace',
    });
    assert.deepEqual(history.state, { path: '/b', uuid: 3, [POSITION_KEY]: 1 });
    assert.strictEqual(adapter.position, 1);
  });

  test('back and forward are traversals with a delta', function (assert) {
    const history = new FakeHistory();
    const adapter = new BrowserHistoryAdapter(history);
    adapter.read({ url: '/', replace: false });
    for (const path of ['/a', '/b', '/c']) {
      history.pushState({ path });
      adapter.read({ url: path, replace: false });
    }
    history.traverse(-3);
    assert.deepEqual(adapter.read({ url: '/', replace: false }), {
      position: 0,
      action: 'pop',
      delta: -3,
      direction: 'back',
    });
    history.traverse(1);
    assert.deepEqual(adapter.read({ url: '/a', replace: false }), {
      position: 1,
      action: 'push',
      delta: 1,
      direction: 'forward',
    });
  });

  test('a push after going back continues from the current position', function (assert) {
    const history = new FakeHistory();
    const adapter = new BrowserHistoryAdapter(history);
    adapter.read({ url: '/', replace: false });
    history.pushState({ path: '/a' });
    adapter.read({ url: '/a', replace: false });
    history.traverse(-1);
    adapter.read({ url: '/', replace: false });
    history.pushState({ path: '/x' });
    assert.deepEqual(adapter.read({ url: '/x', replace: false }), {
      position: 1,
      action: 'push',
    });
  });

  test('a reload keeps positions: the first read uses the stamped one', function (assert) {
    const history = new FakeHistory();
    history.entries = [
      { [POSITION_KEY]: 0 },
      { [POSITION_KEY]: 1 },
      { path: '/c', [POSITION_KEY]: 2 },
    ];
    history.index = 2;
    const adapter = new BrowserHistoryAdapter(history);
    assert.deepEqual(adapter.read({ url: '/c', replace: false }), {
      position: 2,
      action: 'replace',
    });
    history.traverse(-1);
    assert.deepEqual(adapter.read({ url: '/b', replace: false }), {
      position: 1,
      action: 'pop',
      delta: -1,
      direction: 'back',
    });
  });

  test('the same stamped entry again is a replace without a delta', function (assert) {
    const history = new FakeHistory();
    const adapter = new BrowserHistoryAdapter(history);
    adapter.read({ url: '/', replace: false });
    assert.deepEqual(adapter.read({ url: '/', replace: false }), {
      position: 0,
      action: 'replace',
    });
  });

  test('a null state (hash location) is stamped too', function (assert) {
    const history = new FakeHistory();
    history.entries = [null];
    const adapter = new BrowserHistoryAdapter(history);
    adapter.read({ url: '/', replace: false });
    history.pushState(null);
    assert.deepEqual(adapter.read({ url: '/a', replace: false }), {
      position: 1,
      action: 'push',
    });
    assert.deepEqual(history.state, { [POSITION_KEY]: 1 });
  });

  test('go delegates to history.go', function (assert) {
    const history = new FakeHistory();
    new BrowserHistoryAdapter(history).go(-2);
    assert.deepEqual(history.gone, [-2]);
  });

  test('against window.history: stamps the real state and keeps its members', function (assert) {
    const original: unknown = window.history.state;
    try {
      window.history.replaceState({ path: '/tests', uuid: 42 }, '');
      const adapter = new BrowserHistoryAdapter();
      const nav = adapter.read({ url: '/tests', replace: false });
      assert.strictEqual(nav.action, 'replace');
      assert.strictEqual(nav.position, window.history.length - 1);
      assert.deepEqual(window.history.state, {
        path: '/tests',
        uuid: 42,
        [POSITION_KEY]: window.history.length - 1,
      });
      assert.strictEqual(
        adapter.read({ url: '/tests', replace: false }).action,
        'replace',
        'read back from the stamp',
      );
    } finally {
      window.history.replaceState(original, '');
    }
  });
});
