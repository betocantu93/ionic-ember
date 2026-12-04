# Feedback on RFC 1169 (Route Manager)

Requirements R9, R15, R6 and R10 of [ROUTER-REQUIREMENTS.md](../ROUTER-REQUIREMENTS.md). Read and run against
ember-source 7.5.0-beta.4; the composition findings come from a working decorator
([ROUTE-MANAGER-SPIKE.md](../ROUTE-MANAGER-SPIKE.md)). Line references are to that build's `dist/dev/packages/`.
Check them against the RFC's current text before posting.

## Prior art and where each part goes (searched 2026-12-04)

- **RFC 1169 is merged** ([emberjs/rfcs#1169](https://github.com/emberjs/rfcs/pull/1169), 2026-05-19). Still open:
  [#1192](https://github.com/emberjs/rfcs/pull/1192) (advance to Ready for Release) and
  [#1230](https://github.com/emberjs/rfcs/pull/1230) (amendment "to better reflect contracts based on the
  implementation", 2026-09-01), which spells out the classic interop surface. **Part 1 goes on #1230.** No issue or PR
  mentions exporting `getRouteManager` or decorating the classic manager.
- **Awaitable transitions: [RFC 1183, `Transition.waitFor`](https://github.com/emberjs/rfcs/pull/1183)** (open,
  2026-05-11; implementation [ember.js#21401](https://github.com/emberjs/ember.js/pull/21401), open). It pauses a
  transition after `routeWillChange` and before `beforeModel`, for `document.startViewTransition`. That is the
  *before* half of part 2. **Part 2 becomes a comment on #1183**: support it, and ask for the *after* half
  (`transition.rendered`), since its example ends the view transition's update callback on `transition.promise`,
  which settles before the new DOM is in place; with an async model the view transition never captures the new
  page. Measured on 7.4.2 and 7.5.0-beta.4 by the substates repro's `tests/transition-promise.spec.js`.
- **Context: [RFC 1200, `createContext`](https://github.com/emberjs/rfcs/pull/1200)** (open, 2026-06-10;
  implementation [ember.js#21450](https://github.com/emberjs/ember.js/pull/21450)), superseding RFC 975 and 1154. It
  does not mention routes or outlets. **Part 3 becomes a comment on #1200**: the router as a first provider (route
  info per outlet level), as a use case, not a requirement of that RFC.
- [RFC 1267, Lazy Route Definitions](https://github.com/emberjs/rfcs/pull/1267) (open, 2026-12-02) notes that the
  1169 discussion asked whether a *router* manager should exist. Relevant background for [04](04-retained-route-instances.md).

Each part is framed as "use cases the design should allow", not as a request for Ionic.

## Opening

> We built a route manager that wraps the classic one to learn, per level, what it renders (invokable, context,
> controller, owner) without changing classic behavior: the "decorate, don't replace" case, which we expect to be
> the common one for addons (instrumentation, transitions, dev tools, auth wrappers). It works on 7.5.0-beta.4,
> through private imports. Three things would make that case supported, plus two for view-aware transitions.

## 1. Composition: let a manager wrap the classic manager (R9, R15): comment on #1230

**What happens today.**

- `getRouteManager` is not exported from `@ember/routing` (which exports `LinkTo`, `routeCapabilities`,
  `setRouteManager`). A decorator has to import it from `@ember/-internals/routing/route-managers/registry`.
- The decorator must hand the router the classic bucket unwrapped: `query-params.js` asserts
  `bucket instanceof ClassicRouteBucket`, and `substates.js` and `classic/manager.js` (`triggerErrorEvent`) test it.
  So a decorator cannot keep its own per-route state on the bucket.
- `ClassicRouteManager#createRoute` records *itself* on the route (`associateRouteManagement(route, this, bucket)`);
  `Route#refresh` and the query-param actions dispatch through that record, bypassing the decorator.
- The classic methods read private fields, so they must be called with the classic instance as receiver; an ES
  `Proxy` does not work.
- A route with no template gets an implicit `<@outlet />` invokable from `getInvokable`; telling it apart from a real
  template needs a `template:` lookup.

**Ask.**

```ts
import { getRouteManager } from '@ember/routing';           // 1. export it

interface CreateRouteArgs {
  name: string;
  manager?: RouteManager;                                   // 2. the outer manager, recorded on the route
}

// 3. classic code finds the route via getRouteManagement(route) / the manager, not `instanceof ClassicRouteBucket`,
//    so a decorator may wrap the bucket.

interface RouteManagerWithClassicInterop<Bucket> {
  hasTemplate?(bucket: Bucket): boolean;                           // 4. optional, for the implicit-outlet case
}
```

Use cases beyond us: performance marks per route, a dev-tools panel listing what each level renders, an auth
wrapper that swaps the invokable, an analytics layer.

## 2. View-aware transitions (R6): comment on RFC 1183

**What happens today.** Only `enter` is async, and that is for data. `didEnter`, `exit` and `didExit` are
synchronous; nothing in the router waits for the new level to render or for an animation to finish. A second
navigation during an animation starts tearing down while the view is still moving.

**Why it matters generally.** `document.startViewTransition(update)` wants to call the DOM update itself and await
it. To use it from a router, the integration needs (a) a point before the old level is torn down, (b) a promise for
"the new level is in the DOM", and (c) a way to cancel if another navigation arrives. Same for any FLIP/WAAPI
animation library, and for focus management after render.

**Ask.**

```ts
interface RouteManager<Bucket> {
  /** Optional. Awaited after the new level has rendered and before the old one is released. */
  transition?(state: {
    from?: { bucket: Bucket };
    to: { bucket: Bucket };
    signal: AbortSignal;          // aborted when a newer transition supersedes this one
  }): Promise<void>;
}

interface Transition {
  /** Resolves when the destination's DOM is in place (after the render that follows routeDidChange). */
  readonly rendered: Promise<void>;
}
```

`rendered` alone already solves most app-level needs (focus, scroll, view transitions with a snapshot taken in
`routeWillChange`); the manager hook is for integrations that must hold the old level.

## 3. Route info for components (R10): comment on RFC 1200

**What happens today.** In 7.5, route templates get `@outlet`, and `{{outlet}}` inside a component asserts under a
non-classic level ("works only under a classic route … pass `@outlet={{@outlet}}`"). A component has no public way to
know which route level it is rendered in. In 7.4 only `{{outlet}}` can read the private dynamic scope.

**Why it matters generally.** A back button that needs its level's parent, breadcrumbs, a "you are here" nav, a
component that reads its level's params or model without prop drilling, error boundaries per level.

**Ask.** With RFC 1200, the router provides a context per outlet level and exports it, read-only:

```gts
import { RouteLevel } from '@ember/routing';   // a Context<RouteInfo> the router provides around each level

<template>{{RouteLevel.value.name}} {{RouteLevel.value.params.id}}</template>
```

If RFC 1200 does not land, the same as a helper resolved from the scope `{{outlet}}` uses.

## What we are not asking in this thread

Keyed / retained instances (one bucket per route name, one child per outlet level). That is a larger design and has
its own draft ([04](04-retained-route-instances.md)); mention only that the current shape does not preclude it if the
bucket cache key were extensible.
