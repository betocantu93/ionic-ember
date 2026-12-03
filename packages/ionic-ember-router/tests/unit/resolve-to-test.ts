/** React Router 6's `resolveTo`, as `routerLink` uses it for relative links. */
import { module, test } from 'qunit';
import { isRelativeLink, resolveTo } from '#src/core/resolve-to.ts';

// A link rendered in `/tabs/tab1`'s index route: the URLs of the root, `tabs` and `tab1`.
const ROUTE = ['/', '/tabs', '/tabs/tab1'];
const LOCATION = '/tabs/tab1';

module('resolve-to', function () {
  test('a relative path resolves against the route the link is rendered in', function (assert) {
    assert.strictEqual(
      resolveTo('page-a', ROUTE, LOCATION),
      '/tabs/tab1/page-a',
    );
    assert.strictEqual(resolveTo('a/b', ROUTE, LOCATION), '/tabs/tab1/a/b');
    assert.strictEqual(resolveTo('./a', ROUTE, LOCATION), '/tabs/tab1/a');
  });

  test('a relative path does not depend on the current URL', function (assert) {
    assert.strictEqual(
      resolveTo('page-a', ROUTE, '/tabs/tab1/page-b'),
      '/tabs/tab1/page-a',
    );
  });

  test('leading `..` goes up route levels', function (assert) {
    assert.strictEqual(resolveTo('..', ROUTE, LOCATION), '/tabs');
    assert.strictEqual(resolveTo('../tab2', ROUTE, LOCATION), '/tabs/tab2');
    assert.strictEqual(resolveTo('../../x', ROUTE, LOCATION), '/x');
    assert.strictEqual(resolveTo('../../../../x', ROUTE, LOCATION), '/x');
  });

  test('`..` after a segment goes up a URL segment', function (assert) {
    assert.strictEqual(resolveTo('a/../b', ROUTE, LOCATION), '/tabs/tab1/b');
    // A level of several segments is left as a whole only by a leading `..`.
    assert.strictEqual(resolveTo('..', ['/', '/a/b/c'], '/a/b/c'), '/');
    assert.strictEqual(resolveTo('./..', ['/', '/a/b/c'], '/a/b/c'), '/a/b');
  });

  test('an empty path or `.` is the route itself', function (assert) {
    assert.strictEqual(resolveTo('', ROUTE, LOCATION), '/tabs/tab1');
    assert.strictEqual(resolveTo('.', ROUTE, LOCATION), '/tabs/tab1');
  });

  test('search and hash are kept; alone they apply to the current location', function (assert) {
    assert.strictEqual(
      resolveTo('page-a?x=1#h', ROUTE, LOCATION),
      '/tabs/tab1/page-a?x=1#h',
    );
    assert.strictEqual(
      resolveTo('?x=1', ROUTE, '/tabs/tab1/page-b'),
      '/tabs/tab1/page-b?x=1',
    );
    assert.strictEqual(
      resolveTo('#h', ROUTE, '/tabs/tab1/page-b'),
      '/tabs/tab1/page-b#h',
    );
  });

  test('trailing slashes', function (assert) {
    assert.strictEqual(resolveTo('a/', ROUTE, LOCATION), '/tabs/tab1/a/');
    assert.strictEqual(resolveTo('.', ROUTE, '/tabs/tab1/'), '/tabs/tab1/');
  });

  test('without route URLs, links resolve from the root', function (assert) {
    assert.strictEqual(resolveTo('a', ['/'], '/x'), '/a');
    assert.strictEqual(resolveTo('a', [], '/x'), '/a');
  });

  test('absolute paths are kept', function (assert) {
    assert.strictEqual(resolveTo('/abs/path', ROUTE, LOCATION), '/abs/path');
  });

  test('isRelativeLink', function (assert) {
    for (const to of ['page-a', '../a', './a', '', '?x=1', '#h'])
      assert.true(isRelativeLink(to), to);
    for (const to of ['/a', '//host/a', 'https://example.com', 'mailto:a@b.c'])
      assert.false(isRelativeLink(to), to);
  });
});
