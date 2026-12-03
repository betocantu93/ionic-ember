# Route Manager spike (U5, milestone M14)

Date: 2026-12-03. Read and run against `ember-source@7.5.0-beta.4` (Route Manager, RFC 1169) and `7.4.2`.
`EMBER75/` below is `ember-source@7.5.0-beta.4/dist/dev/packages/`. Line numbers are of that build.

## Verdict

**U5 holds.** A route manager that delegates to the classic manager keeps classic routes working, and it can report,
for each entered level, the invokable route template, the resolved context, the controller and the owner.
Strategy A is implemented as `ionic-ember-router/route-manager` and the tier A scenarios it was asked to cover pass
with it on 7.5.0-beta.4. On 7.4 the entry loads, does nothing, and its tests are skipped.

It is still a second source, not a replacement for B: the hard limits (one bucket per route name, one child per
outlet level, synchronous hooks after data) are the router's, and a manager cannot lift them (section "What A still
cannot do").

## What was built

`packages/ionic-ember-router/src/`:

| File | What |
| --- | --- |
| `route-manager/index.ts` | `IonRoute` (`extends Route`), `installIonRouteManager()`, `isRouteManagerSupported()`, `ManagerRouteSource`. Exported as `ionic-ember-router/route-manager` (`package.json` `exports`); the main entry does not import it. |
| `route-manager/manager.ts` | `IonRouteManager` (the delegating manager) and `reportsFor(owner)` (what it saw, per full route name). |
| `private/route-manager.ts` | The only module that touches 7.5-only modules: `setRouteManager` and the private `getRouteManager`, both behind `macroCondition(dependencySatisfies('ember-source', '>=7.5.0-beta.0'))` + `importSync`, so the 7.4 build never sees them. Also the "does this route have a template" check. |
| `sources/lookup.ts` | `LookupRouteSource` gained a `protected renderedLevel(info)`, which `ManagerRouteSource` overrides. Behavior of B unchanged. |

`@embroider/macros` moved from `devDependencies` to `dependencies` (the published `route-manager` code keeps the
macro calls; the app's build evaluates them).

Usage:

```ts
// app/instance-initializers/ionic.ts
import { setupIonicRouter } from 'ionic-ember-router';
import { installIonRouteManager, ManagerRouteSource } from 'ionic-ember-router/route-manager';

installIonRouteManager(); // before the router creates its first IonRoute
export function initialize(owner) {
  setupIonicRouter(owner, { source: new ManagerRouteSource(owner) });
}

// app/routes/item.ts
export default class ItemRoute extends IonRoute { model({ id }) { ... } }
```

### How the manager works

- `installIonRouteManager()` calls `setRouteManager(owner => new IonRouteManager(owner, classicFactory(owner)),
  IonRoute)`, where `classicFactory = getRouteManager(Route)`: the factory Ember registers at
  `EMBER75/@ember/routing/route.js:1469`. `getRouteManager` lives in
  `EMBER75/@ember/-internals/routing/route-managers/registry.js` and is not re-exported by `@ember/routing`
  (`EMBER75/@ember/routing/index.js` exports only `LinkTo`, `routeCapabilities`, `setRouteManager`). The module is
  importable because ember-source lists it in `ember-addon.renamed-modules`.
- The router instantiates our factory once per owner (`EMBER75/@ember/routing/router.js:340-349`). Our instance
  holds its own `ClassicRouteManager` for that owner, a second one next to the router's. That is harmless: the classic
  manager keeps no state but its owner.
- Every method of the classic manager is forwarded, **bound to the classic instance** (its methods read
  `this.#owner`; an ES `Proxy` with the proxy as receiver throws). `capabilities` is the classic object, so
  `hasClassicInterop(manager)` (`EMBER75/shared-chunks/api-_C4kmlOe.js:154`) is true and the router keeps sending the
  classic-only hooks (query params, substates, `getContext`, `redirect`, `invokeAction`...).
- The bucket is the classic bucket, unwrapped. It has to be: `query-params.js:84` asserts
  `bucket instanceof ClassicRouteBucket`, and `substates.js:26` and `manager.js:225` test it to find the route.
- `createRoute` records the *classic* manager on the route (`associateRouteManagement(route, this, bucket)`,
  `classic/manager.js:42`). `Route#refresh` and the `queryParamsDidChange`/`finalizeQueryParamChange` actions go
  through that record (`route.js:589, 1454, 1463`), so they bypass the decorator. Today that changes nothing (we
  forward them unchanged); a decorator that wanted to intercept them could not.
- Overridden hooks:
  - `willEnter`: forwards (classic calls `_initController`), then starts `getInvokable`. The classic invokable of an
    `.hbs` template closes over the controller (`buildClassicInvokable`, `classic/manager.js:271`), so it must not
    start earlier.
  - `getInvokable`: one promise per bucket, shared with Ember's own outlets (Ember caches per bucket too,
    `invokableFor`, `api-_C4kmlOe.js:64`; the classic manager builds a new `RouteTemplate` on every call).
  - `didEnter`: forwards, then records `{ name, bucket, component, hasTemplate, context, controller, owner, wrapper }`
    under `state.internalRouteInfo.name` (the full route name). `context` is `internalRouteInfo.context`, the value
    classic `setup` receives. Updates (`enter: false`, same route with new params) are recorded too: the router
    sends them to interop managers only (`router_js/index.js` `onTransitionSettled`, the `updatedContext` loop).
    Substates entered by `intermediateTransitionTo` get `didEnter` without `willEnter`
    (`onIntermediateTransition`, `router_js/index.js:877`); the invokable starts there for them.
  - `exit`: forwards and forgets the level.
- Timing: `didEnter` and `routeDidChange` run in the same callback, `didEnter` first
  (`router_js/index.js:920-1087`). `getInvokable` returns an RSVP promise; RSVP callbacks run in the run loop's
  `actions` queue (`@ember/-internals/runtime/lib/ext/rsvp.js:7`), and the model hooks in between take several
  flushes, so the invokable has settled before `routeDidChange`. If it had not, `ManagerRouteSource` falls back to
  the lookup for that level.
- Reports are kept per *root* owner (engines walk up with `getEngineParent`), keyed by full route name, so the
  application's `ManagerRouteSource` sees engine levels too.

`ManagerRouteSource` uses the report for levels whose route extends `IonRoute` and `LookupRouteSource` for every
other level, so an app can move route by route. Routes without a class (generated `route:basic`) are classic and
fall back.

## What was tested

`packages/ionic-ember-router/tests/acceptance/route-manager-test.gts`, on 7.5.0-beta.4 (all pass) and 7.4.2
(skipped, except the availability check and the control variant below):

1. **Classic routes behind the proxy, rendered by Ember's `{{outlet}}`** (no Ionic outlet). The same scenarios run
   twice, with the routes extending `IonRoute` and, as a control, plain `Route`:
   `beforeModel`/`model`/`afterModel`/`activate`/`setupController` order; `@model` and `@controller`; nested
   `{{outlet}}`; query param with `refreshModel` and `route.refresh()`; `redirect()`; loading substate
   (`slow_loading`); error substate (`broken_error`); a loose `.hbs` route template with the controller as `this`.
   For `IonRoute`, the report's invokable is the registered `.gts` template, its context is `route.currentModel`,
   its controller is `route.controller`, its owner the app; an updated context and an exited level are reflected.
   The classic wrapper from the report can be invoked outside `{{outlet}}` (through `renderComponent`) and renders
   the level with `@model`/`@controller`.
2. **`IonRouterOutlet` stack** (subset of `router-outlet-test.gts`), every route an `IonRoute`, `ManagerRouteSource`:
   levels come from the reports; a generated (non-`IonRoute`) level falls back to lookups; first page reveal and
   lifecycle; push keeps the previous page hidden; back button pops and unmounts; same route twice is two views with
   their own `@model`; memory-history back; `push`/`replace`/`goBack`; **a loose `.hbs` route template renders in an
   `IonRouterOutlet`** (B rejects it with an assertion).
3. **Routed tabs** (subset of `tabs-test.gts`): nested outlet in the tabs page, tab switch keeps the other tab
   mounted, a tab restores its last page, back within a tab, leaving the tabs keeps them alive and back re-enters.

Not tested:

- **Engines.** There is no `ember-engines` in the workspace. From the source: `getRoute` resolves engine routes with
  the engine instance as owner (`router.js:306-311`) and calls our factory with it, so `bucket.owner` is the engine
  instance and the report has the right `owner`. But `IonRouterOutlet` invokes the route template directly, under
  the application's owner, so an engine template that injects services would get the app's. The classic wrapper
  (`report.wrapper`, `classic/outlet-component.js`) switches owner (`hasSubOwner: true`, `getOwner(state)` returns
  `bucket.owner`, lines 39, 72, 97); the spike shows it can be invoked outside `{{outlet}}`, but the outlet does not
  use it yet. That is the next step for engines, and it needs an engine test app.
- `{{outlet}}` *inside* a route template rendered by `IonRouterOutlet` (a non-Ionic child under an Ionic page).
  Neither strategy passes `@outlet`, so the keyword reads the dynamic scope, which at that point holds the
  application level's child (`root-outlet.js`, `childOutletRefFor`), i.e. the wrong route. Use a nested
  `IonRouterOutlet`. Same as B; not run.
- Query params on a level rendered by `IonRouterOutlet` (only under `{{outlet}}`), `afterModel` redirects, aborted
  transitions, swipe back and the e2e suite with A.
- A production build of an app consuming the published `route-manager` entry (the macros are evaluated by the test
  build here; `publint` is clean).

## What strategy A adds over B

- `.hbs` route templates in an `IonRouterOutlet` (the classic `RouteTemplate`, with the controller as `this`).
- The invokable is the one Ember's own outlets render (one per bucket), not a separate `template:` lookup, and it
  needs no component-manager check.
- The context is the value the route's `setup` got, the controller comes from the bucket (also for substates), and
  the owner is the route's owner (engines), all through the manager contract.
- The place to experiment with R7 (deferring `willExit`/`exit` for views that stay in the stack), since every
  lifecycle hook of an `IonRoute` passes through it. Not attempted: skipping `exit` would leave the classic route
  active (`context`, views) while the router considers it exited.

## What A still cannot do

- Everything that needs the router, as before (ROUTER-REQUIREMENTS.md): one bucket per route name per owner (R1;
  reports are per name, so two stacked views of `item` share the route, controller and report; each view keeps its
  own `@model` because `ViewItem` freezes it), one child per outlet level (R2), no history position (R3),
  synchronous `didEnter`/`exit` (R6), no suspend state (R7), shared controller and query params (R8),
  substates without an event (R13).
- Remove every container convention: "does this route have a template?" is still a `template:` lookup
  (`classicRouteHasTemplate`), because a template-less classic route's invokable is an implicit `<@outlet />`
  (`classic/manager.js:256`) that looks like any other `RouteTemplate`.
- Wrap the bucket (it must stay the classic one) or intercept `refresh`/query param actions (they go to the
  classic manager recorded on the route).
- Run on Ember without the private `getRouteManager`. If a later 7.5 moves it, `routeManagerApi()` returns
  `undefined`, `installIonRouteManager()` returns `false`, and the app keeps working on B (the 7.5 CI job fails,
  because it sets `VITE_EXPECT_ROUTE_MANAGER=true`).
- Work for routes that are not `IonRoute`s (generated routes need a class to opt in).

## Running it

- 7.4 (default): `cd packages/ionic-ember-router && CI=true pnpm test`: strategy A tests are skipped.
- 7.5 beta: `scripts/test-ember-source.sh 7.5.0-beta.4` (installs that ember-source in both packages as the CI
  matrix entry does, runs both suites with `VITE_EXPECT_ROUTE_MANAGER=true`, then restores the manifests and the
  lockfile). CI: the `7.5.0-beta.4` entry of the `test` job sets the same variable.

## New requirement

Added to ROUTER-REQUIREMENTS.md as **R15. Decorating the classic manager**: a decorator has to forward to a private
instance, keep the classic bucket because classic code tests `instanceof ClassicRouteBucket`, is bypassed by
`associateRouteManagement`, and cannot tell a template-less route from its invokable. Sketch there.
