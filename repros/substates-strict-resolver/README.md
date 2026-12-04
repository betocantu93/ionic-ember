# Repro: no loading/error substates with `ember-strict-application-resolver`

Reported upstream as [ember-strict-application-resolver#18](https://github.com/ember-cli/ember-strict-application-resolver/issues/18),
fix open in [#19](https://github.com/ember-cli/ember-strict-application-resolver/pull/19). ember-source's own
`StrictResolver` (the default since 7.2, [emberjs/ember.js#21322](https://github.com/emberjs/ember.js/pull/21322))
already sets the flag: the `builtin` variant below.

An app with `ember-strict-application-resolver` (RFC 1132's `modules = { ... }` style) never shows a
`<route>-loading` or `<route>-error` template. The templates are found fine; the substate routes they belong to are
never created. With `ember-resolver` and the same modules, they render.

Ember 7.4.2 and 7.5.0-beta.4 (`dist/dev/packages/@ember/routing/`):

```js
// router.js, _buildDSL
let enableLoadingSubstates = this._hasModuleBasedResolver();

// router.js
_hasModuleBasedResolver() {
  let owner = getOwner(this);
  let resolver = get(owner, 'application.__registry__.resolver.moduleBasedResolver');
  return Boolean(resolver);
}

// lib/dsl.js, route()
if (this.enableLoadingSubstates) {
  createRoute(this, `${name}_loading`, { resetNamespace: options.resetNamespace });
  createRoute(this, `${name}_error`, { resetNamespace: options.resetNamespace, path: dummyErrorRoute });
}
```

`ember-resolver` and ember-source's built-in `StrictResolver` set `moduleBasedResolver = true`;
`ember-strict-application-resolver` 0.1.1 does not, so
`_buildDSL` never creates `slow_loading` or `broken_error` (nor `loading`/`error` at the top, nor the ones `mount`
adds for engines).

## Run

```bash
pnpm install
```

```bash
pnpm test
```

Or `pnpm start` and open `/?resolver=strict`, `/?resolver=classic`, `/?resolver=strict-flagged`, `/?resolver=builtin`.

## What the test shows

One app, one set of route files (`app/routes`, `app/templates`), four resolvers picked with `?resolver=`:

| Variant | Resolver | `slow-loading` while the model is pending | `broken-error` after the model rejects |
| --- | --- | --- | --- |
| `strict` | `ember-strict-application-resolver` | not shown; the index stays | not shown; the rejection is an uncaught page error |
| `classic` | `ember-resolver`, `withModules` | shown | shown |
| `strict-flagged` | strict resolver plus `moduleBasedResolver = true` | shown | shown |
| `builtin` | none: `@ember/application` with `modules` (ember-source's `StrictResolver`) | shown | shown |

`strict-flagged` changes nothing but that flag, so the flag is the whole cause.

## What an app can see (all variants, recorded by the test)

The application route records the router service's events. With substates enabled:

- Entering `slow_loading` fires `routeWillChange` with `transition.isIntermediate === true` and
  `to.name === 'slow_loading'`. In router_js it fires after `setupContexts`, so the substate is already entered when
  the "will change" arrives. No `routeDidChange` follows for the substate; the next one is for `slow`.
- `router.currentRouteName` is `slow_loading` while the model is pending.
- When `broken`'s model rejects and `broken_error` renders, `routeDidChange` fires with `to.name === 'broken'` (the
  route that failed), while `currentRouteName` is `broken_error` (`transitionDidError` rolls the transition back and
  sends it, router.js).

## Fixes

1. Use ember-source's built-in resolver (7.2+): `class App extends Application { modules = { ... } }`, no resolver
   package.
2. Or, with the addon, set the flag until its PR #19 lands (the `strict-flagged` variant does this).

The events in the previous section match a stated design: `routeDidChange` is only for final destinations
([emberjs/ember.js#19449](https://github.com/emberjs/ember.js/issues/19449)).

## Also: `transition.promise` and the DOM

`tests/transition-promise.spec.js` is not about substates. It backs a comment on
[emberjs/rfcs#1183](https://github.com/emberjs/rfcs/pull/1183) (`Transition.waitFor`), whose example ends a view
transition's update callback on `await transition.promise`, as "the new page is in place". It is not: when the
promise settles, and at `routeDidChange`, the destination's element is not in the DOM yet, with an async model or
none. It is there by the next animation frame.

Through a real view transition (each page with its own `view-transition-name`), that means:

| Destination | Callback ends on | New page captured (10 runs each) |
| --- | --- | --- |
| route with an async model | `await transition.promise` | 0/10 |
| route without a model | `await transition.promise` | 10/10 |
| either | `transition.promise`, then the destination's element is in the DOM | 10/10 |

Same with and without a loading substate (`builtin` and `strict` variants). `waitFor` is not in Ember, so the test
starts the transition inside the callback; where the callback ends, which decides the captured state, is the same.

## Versions


Same result, all 8 substates tests passing (2026-12-04), on the versions below. The 5 `transition.promise` tests
pass on 7.4.2 and 7.5.0-beta.4 (3 repeats each); they were not run on canary.

| ember-source | From |
| --- | --- |
| 7.4.2 | npm `latest` |
| 7.5.0-beta.4 | npm `beta` |
| 7.6.0-alpha.1.canary+34efea21 | canary build of 2026-12-03, `https://s3.amazonaws.com/builds.emberjs.com/canary/shas/34efea2167aaf9d1bdfa12fbe4e1f98b7c8234c6.tgz` |

With ember-resolver 13.2.0, ember-strict-application-resolver 0.1.1, @embroider/vite 1.8, Vite 8, Chromium
(Playwright 1.63). To try another version, set `devDependencies["ember-source"]` to it (a version, or the tarball
in `https://s3.amazonaws.com/builds.emberjs.com/canary.json` → `assetPath`), then `pnpm install` and `pnpm test`.
