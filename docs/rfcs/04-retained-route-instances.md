# RFC draft (exploratory): retained route instances

Requirements R1, R2 and R7 of [ROUTER-REQUIREMENTS.md](../ROUTER-REQUIREMENTS.md). Builds on the Route Manager
(RFC 1169) and on [02](02-history-aware-navigation.md) and [03](03-route-manager-feedback.md). Claims about Ember are
read from ember-source 7.4.2 and 7.5.0-beta.4. This is a design discussion opener, not a ready RFC: it states the
problem and one shape for a solution, and lists what is unresolved.

## Prior art (searched 2026-12-04)

Nothing in emberjs/rfcs or emberjs/ember.js asks for keyed or retained route instances, keep-alive outlets or
suspend/resume. Closest: the old [Substate routing RFC](https://github.com/emberjs/rfcs/pull/40) and
[Routable Components](https://github.com/emberjs/rfcs/pull/38) (both closed, 2015), and the open question, noted in
[RFC 1267](https://github.com/emberjs/rfcs/pull/1267), of whether a *router* manager should exist next to route
managers. Retention is a router-level decision, so this draft fits that discussion better than a route-manager hook.

## Summary

Let a route manager keep a route level alive and rendered after the router has left it, and let it keep more than
one instance of the same route at once. Three additions: an instance key, a retention decision with suspend/resume
hooks, and an outlet that can render every retained child of its level.

## Motivation

Ember tears down a level as soon as it leaves the active hierarchy, and it has one instance of each route:

- 7.4: one `Route` per name, one render state per route, one controller per name; when a level's child changes,
  the outlet swaps components and the old DOM is destroyed.
- 7.5: `EmberRouter#getRoute` caches one `{ manager, bucket }` per owner and route name; `createRoute` receives only
  the name; the outlet state has one `main` per level. A second navigation to `item` with another id updates
  `@context` on the one rendered instance.

Patterns that need more, none specific to one UI kit:

- **Stack navigation (mobile).** `/items/1` → `/items/2`: both pages exist, the first one hidden under the second,
  with its scroll position, form state and component tree intact, revealed by back.
- **Tabs that keep state.** Each tab's page stays mounted while another tab is active (Ionic, but also any app
  with a persistent tab bar, or an email client's folders).
- **Master–detail and list → detail → list** without re-rendering and re-fetching the list.
- **Keep-alive** as Vue's `<KeepAlive>` does: an app opts in for a few expensive routes.

Today each of these is built outside the router: the integration renders route templates itself in its own outlet
and keeps its own instances, and the router's notion of "active route", controllers and query params describe only
the newest instance.

## Shape of a solution

### 1. Instance key

```ts
interface RouteManager<Bucket> {
  /** Optional. Called per navigation before the bucket lookup. undefined = one instance per name (today). */
  getInstanceKey?(args: { name: string; params: Record<string, unknown>; routeInfo: RouteInfo }): string | undefined;
}
interface CreateRouteArgs { name: string; key?: string }
```

The router caches management by `(owner, name, key)`.

### 2. Retention, suspend and resume

```ts
interface RouteManager<Bucket> {
  /** Optional. Asked when an instance leaves the active hierarchy. true = keep it (suspend), false = exit (today). */
  shouldRetain?(bucket: Bucket, navigation: Transition['navigation']): boolean;
  suspend?(bucket: Bucket): void;   // instead of willExit/exit
  resume?(bucket: Bucket): void;    // instead of willEnter/enter, when it becomes active again; may refresh context
  release?(bucket: Bucket): void;   // the manager drops it; the router then runs exit and destroys it
}
```

`navigation` (from 02) is what makes the decision possible: a push retains the page underneath, a back releases the
page on top.

### 3. Outlets that render retained children

The route wrapper gets the list of live child instances of its level, current last:

```ts
interface RouteWrapperArgs {
  outlets: ReadonlyArray<{ key: string; routeInfo: RouteInfo; isCurrent: boolean; Component: object }>;
}
```

```gts
{{#each @outlets key="key" as |child|}}
  <div hidden={{not child.isCurrent}}><child.Component /></div>
{{/each}}
```

Each retained child keeps its own frozen child-outlet state, so a suspended parent keeps showing its own children,
not the current ones.

## What this does not settle

- **Controllers and query params.** Classic controllers are singletons per name and query params live on them. Under
  this design they would describe the current instance only, as today; per-instance query params (R8) need the
  non-classic manager's own query param story.
- **`modelFor` and `currentRouteName`** answer for the current instance. Probably right, but needs saying.
- **Memory.** Retention is opt-in per manager, and `release` exists so integrations can cap stacks.
- **Engines.** Each retained level keeps its owner; nothing new, but untested.
- **Debug render tree and instrumentation** should see suspended levels as such.

## Alternatives

- **Keep it outside the router** (what Ionic React/Vue and ionic-ember do). Works, at the cost of a parallel
  renderer that the router, dev tools and instrumentation do not see.
- **Only a keep-alive component** (like Vue's). Solves tab state, not multiple instances of one route.

## Unresolved questions

- Is the instance key the manager's decision, or the route map's (`this.route('item', { key: ':id' })`)?
- Should `suspend`/`resume` exist for classic routes (`Route#suspend()`), or only for managers?
- How do substates (loading/error) interact with a retained level that resumes?
