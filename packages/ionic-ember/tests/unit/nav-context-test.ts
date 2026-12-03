import { module, test } from 'qunit';
import { defaultNavContext, getNavContext, setNavContext, useIonRouter } from '#src/nav/nav-context.ts';
import { setOwner } from '@ember/owner';

module('Unit | nav context', function () {
  test('default context has no router', function (assert) {
    const ctx = getNavContext({});
    assert.strictEqual(ctx, defaultNavContext);
    assert.false(ctx.hasIonicRouter());
    assert.strictEqual(ctx.registerIonPage(document.createElement('div')), null);
    assert.throws(() => ctx.resolveHref({ route: 'x' }), /ionic-ember-router/);
  });

  test('lookup is keyed by owner, with a page-level fallback', function (assert) {
    const owner = {};
    const thing = {};
    setOwner(thing, owner as never);
    const ctx = { ...defaultNavContext, hasIonicRouter: () => true };
    setNavContext(owner, ctx);
    assert.strictEqual(getNavContext(thing), ctx);
    setNavContext(owner, undefined);
    const page = { ...defaultNavContext };
    setNavContext(null, page);
    assert.strictEqual(getNavContext(thing), page, 'page-level fallback');
    setNavContext(null, undefined);
    assert.strictEqual(getNavContext(thing), defaultNavContext);
  });

  test('useIonRouter throws without a router, like React outside IonReactRouter', function (assert) {
    assert.throws(() => useIonRouter({}), /no Ionic router/);
  });
});
