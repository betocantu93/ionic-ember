import { module, test } from 'qunit';
import { MemoryHistoryAdapter } from '#src/history/memory.ts';

function setup() {
  const calls: string[] = [];
  const adapter = new MemoryHistoryAdapter((url, options) => {
    calls.push(`${url}${options.traversal ? ' (traversal)' : ''}`);
  });
  return { adapter, calls };
}

module('memory-history', function () {
  test('the first navigation is a replace at position 0', function (assert) {
    const { adapter } = setup();
    assert.strictEqual(adapter.index, -1);
    assert.deepEqual(adapter.read({ url: '/', replace: false }), {
      position: 0,
      action: 'replace',
    });
    assert.deepEqual(adapter.entries, ['/']);
    assert.false(adapter.canUseBrowserHistory);
  });

  test('pushes get increasing positions', function (assert) {
    const { adapter } = setup();
    adapter.read({ url: '/', replace: false });
    assert.deepEqual(adapter.read({ url: '/a', replace: false }), {
      position: 1,
      action: 'push',
    });
    assert.deepEqual(adapter.read({ url: '/b', replace: false }), {
      position: 2,
      action: 'push',
    });
    assert.deepEqual(adapter.entries, ['/', '/a', '/b']);
    assert.true(adapter.canGoBack);
    assert.false(adapter.canGoForward);
  });

  test('replace does not grow', function (assert) {
    const { adapter } = setup();
    adapter.read({ url: '/', replace: false });
    adapter.read({ url: '/a', replace: false });
    assert.deepEqual(adapter.read({ url: '/b', replace: true }), {
      position: 1,
      action: 'replace',
    });
    assert.deepEqual(adapter.entries, ['/', '/b']);
  });

  test('the same URL again records nothing', function (assert) {
    const { adapter } = setup();
    adapter.read({ url: '/', replace: false });
    adapter.read({ url: '/a', replace: false });
    assert.deepEqual(adapter.read({ url: '/a', replace: false }), {
      position: 1,
      action: 'replace',
    });
    assert.strictEqual(adapter.entries.length, 2);
  });

  test('go(delta) navigates as a traversal and the next read reports it', function (assert) {
    const { adapter, calls } = setup();
    ['/', '/a', '/b', '/c'].forEach((url) =>
      adapter.read({ url, replace: false }),
    );
    adapter.go(-3);
    assert.deepEqual(calls, ['/ (traversal)']);
    assert.deepEqual(adapter.read({ url: '/', replace: false }), {
      position: 0,
      action: 'pop',
      delta: -3,
      direction: 'back',
    });
    assert.strictEqual(adapter.index, 0);
    assert.true(adapter.canGoForward);

    adapter.go(2);
    assert.deepEqual(adapter.read({ url: '/b', replace: false }), {
      position: 2,
      action: 'push',
      delta: 2,
      direction: 'forward',
    });
    assert.deepEqual(
      adapter.entries,
      ['/', '/a', '/b', '/c'],
      'traversals keep every entry',
    );
  });

  test('go(delta) out of range or 0 does nothing', function (assert) {
    const { adapter, calls } = setup();
    adapter.read({ url: '/', replace: false });
    adapter.read({ url: '/a', replace: false });
    adapter.go(-2);
    adapter.go(1);
    adapter.go(0);
    assert.deepEqual(calls, []);
  });

  test('a push after going back drops the forward entries', function (assert) {
    const { adapter } = setup();
    ['/', '/a', '/b'].forEach((url) => adapter.read({ url, replace: false }));
    adapter.go(-2);
    adapter.read({ url: '/', replace: false });
    assert.deepEqual(adapter.read({ url: '/x', replace: false }), {
      position: 1,
      action: 'push',
    });
    assert.deepEqual(adapter.entries, ['/', '/x']);
  });

  test('a traversal that was redirected with a replace updates the target entry', function (assert) {
    const { adapter } = setup();
    ['/', '/old'].forEach((url) => adapter.read({ url, replace: false }));
    adapter.read({ url: '/c', replace: false });
    adapter.go(-1);
    assert.deepEqual(adapter.read({ url: '/new', replace: true }), {
      position: 1,
      action: 'pop',
      delta: -1,
      direction: 'back',
    });
    assert.deepEqual(adapter.entries, ['/', '/new', '/c']);
  });

  test('a traversal that ended somewhere else is not reported as one', function (assert) {
    const { adapter } = setup();
    ['/', '/a', '/b'].forEach((url) => adapter.read({ url, replace: false }));
    adapter.go(-1);
    // Aborted, then the app navigated elsewhere.
    assert.deepEqual(adapter.read({ url: '/z', replace: false }), {
      position: 3,
      action: 'push',
    });
  });

  test('discardPending forgets an aborted traversal', function (assert) {
    const { adapter } = setup();
    ['/', '/a'].forEach((url) => adapter.read({ url, replace: false }));
    adapter.go(-1);
    adapter.discardPending();
    assert.deepEqual(adapter.read({ url: '/', replace: false }), {
      position: 2,
      action: 'push',
    });
  });
});
