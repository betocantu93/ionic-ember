# What Ember's router would need for a 1:1 Ionic stack router

Audience: Ember framework and router maintainers; implementers of `ionic-ember-router`.
Date: 2026-12-03. Read against `ember-source@7.4.2` (stable) and `ember-source@7.5.0-beta.4` (Route Manager,
RFC 1169). File references: `EMBER74/` and `EMBER75/` are `dist/dev/packages/` of those packages; `IONIC/` is
`ionic-framework` at 9.0.15. Except R9 and R15, which the Route Manager spike ran (ROUTE-MANAGER-SPIKE.md), and R13,
which a repro ran, nothing here was run; every other claim about Ember comes from reading the shipped source, and the places where that reading
is uncertain are marked.

## Summary

Mobile stack navigation needs four things from a router that Ember does not provide, in 7.4 or in the 7.5 Route
Manager:

1. several live instances of one route (and of one outlet level) at once;
2. knowledge of where a navigation sits in history (push, replace, back by N, forward by N);
3. a way for the view layer to take part in a transition: hold the old view, animate, and settle or cancel;
4. per-view state that follows the view, not the route name (controller, query params, model).

`@ionic/react-router` and `@ionic/vue-router` get these by owning the view stack and using their routers only as
URL matchers. `ionic-ember-router` does the same (DESIGN.md section 9, strategy B). That works, with the costs listed
under each requirement. The API sketches below are what would let an integration stop working around the router.

| # | Requirement | Ember 7.4 | Ember 7.5 beta Route Manager | ionic-ember today |
| --- | --- | --- | --- | --- |
| R1 | Keyed route instances | no | no | own `ViewItem`s; shared route/controller |
| R2 | Multi-child, keep-alive outlets | no | no | outlet renders route templates itself |
| R3 | History position and navigation type | no | no | position written into `history.state` |
| R4 | Per-navigation metadata that survives redirects | partial (`transition.data`, kept by `retry()` only) | same | staged params + claim logic |
| R5 | Preview and cancellable transitions (swipe back) | no | no | animate first, navigate after; reverse on abort |
| R6 | Transition phases that can await the view | no | no (`didEnter`/`exit` are sync) | independent of Ember's phases |
| R7 | Suspend/resume distinct from enter/exit | no | no | DOM lifecycle events only; Ember still deactivates |
| R8 | Per-instance controller and query params | no | no | documented limitation |
| R9 | Public access to a level's invokable, context, controller | no | yes, inside a manager | container lookups (B) / manager (A) |
| R10 | Outlet context for components | dynamic scope (private) | `@outlet` arg only | DOM lookup |
| R11 | Parallel history stacks (tabs) | no | no | `LocationHistory.tabHistory` |
| R12 | Runtime route definitions | no | no | not supported |
| R13 | Substates enabled for every resolver, and observable | `routeWillChange` only; off with the strict resolver addon | same | watches `currentRouteName` |
| R14 | Location API: `go(delta)`, state | no | no | uses `window.history` directly |
| R15 | Decorating the classic manager (bucket, association, template presence) | n/a | no | delegate bound to a private classic instance (A) |

## R1. Keyed route instances

**Need.** `/item/1` pushes `/item/2`. Both pages must exist: `/item/1` under `/item/2`, with its own state, revealed
by swipe or back.

**Ember today.**

- 7.4: one `Route` instance per name (`owner.lookup('route:item')`), one render state per route
  (`route[RENDER_STATE]`, `EMBER74/@ember/routing/route.js`), one controller per name.
- 7.5: `EmberRouter.getRoute(name)` creates the bucket once and caches it per owner and route name:
  `ownerRouteManagement.get(routeName)` → `{ manager, bucket }` (`EMBER75/@ember/routing/router.js`, `getRoute`).
  `createRoute(factory, { name })` receives only the name. The type comment says the bucket "carries stable
  identity for a route definition" and that per-navigation state lives on `RouteInfo`
  (`types/stable/router_js/lib/route-manager.d.ts`), but rendering is keyed by bucket: `managerOutlets` is a
  `WeakMap<bucket, OutletArgProvider>` (`.../route-managers/root-outlet.js`), so a second navigation to the same
  route updates `@context` on the one rendered instance.

**React / Vue.** A view item per matched route *and pathname*. Vue: `findViewItemByPath` refuses to reuse an item
when the matched record has a parameter and the path differs (`IONIC/packages/vue-router/src/viewStacks.ts`).
React: `ReactRouterViewStack` creates a new `ViewItem` per param set
(test "should mount new view item instances of parameterized routes"). Each item renders its own component instance.

**Workaround in ionic-ember.** `ViewItem.key = routeName + own param values`; the outlet renders the route's template
component once per item with a frozen `@model`. The `Route` object, its `controller`, `modelFor(name)` and
`currentModel` belong to the newest instance only.

**Sketch.**

```ts
interface CreateRouteArgs {
  name: string;
  /** New: lets a manager return a distinct bucket per instance. Default: undefined = one per name (today). */
  key?: string;
}
interface RouteManager<Bucket> {
  /** New, optional. Called per navigation, before lookup of the cached bucket. */
  getInstanceKey?(factory: object, args: { name: string; params: Record<string, unknown>; routeInfo: RouteInfo }): string | undefined;
  /** New, optional. The router asks before dropping an instance it no longer has in the active hierarchy. */
  shouldRetain?(bucket: Bucket): boolean;
}
```

The router would cache management by `(owner, name, key)` and call `getDestroyable`/destroy when the manager
releases an instance.

## R2. Multi-child, keep-alive outlets

**Need.** An outlet level shows one child but keeps earlier children rendered and hidden, and during a transition
shows two.

**Ember today.**

- 7.4: `_setOutlets` rebuilds `{ render, outlets: { main } }` from `currentRouteInfos`; one `main` per level
  (`EMBER74/@ember/routing/router.js:472`). When the child changes, the outlet component swaps and the old DOM is
  destroyed.
- 7.5: `OutletState.outlets = { main: undefined }` (`.../route-managers/outlet-state.js`). The route wrapper gets
  `@outlet`, one invokable for the current child. `OutletArgProvider` keeps `lastState` so "an exiting level" does
  not render its replacement, but nothing keeps the exiting level in the tree: when the parent's `@outlet` value
  changes to the next child's provider, Glimmer replaces the component.
- The private dynamic variable (`{{-get-dynamic-var "outletState"}}` + `{{#-with-dynamic-vars}}`), which liquid-fire
  used to hold old outlet states, still compiles in both versions, but in 7.5 its value is a provider per bucket
  with a live context, so it cannot hold two versions of one route, and a kept provider's child outlet reads the
  *current* state of its level (`childOutletRefFor(outletRef)` in `root-outlet.js`), so a retained parent would
  show another route's children.

**React / Vue.** The outlet component renders a list: `components.map(c => h(c.vueComponent, { key: c.pathname }))`
(`IONIC/packages/vue/src/components/IonRouterOutlet.ts`, `render`); React's `StackManager.render` does the same
with `ViewLifeCycleManager`. The router's own `<RouterView>` / `<Outlet>` is not used.

**Workaround.** Same: `IonRouterOutlet` renders `{{#each views}}` and invokes route templates directly. Ember's
`{{outlet}}` is never invoked below the application template. Cost: the debug render tree and
`render.outlet` instrumentation do not see these levels; engines' owner switch does not happen (strategy B).

**Sketch.** Give the wrapper the instances instead of one invokable:

```ts
// args curried onto getRouteWrapper()'s component, in addition to today's @Component/@context/@bucket/@outlet
interface RouteWrapperArgs {
  /** New: every retained child instance of this level, current last. Each is invokable like @outlet. */
  outlets: ReadonlyArray<{ key: string; routeInfo: RouteInfo; isCurrent: boolean; Component: object }>;
}
```

```gts
{{#each @outlets key="key" as |child|}}<child.Component />{{/each}}
```

with retention decided by `shouldRetain` (R1). Each retained instance needs its own frozen child-outlet state.

## R3. History position and navigation type

**Need.** For every completed navigation: was it a push, a replace, or a traversal, and by how many entries
(`delta`). Direction of the animation, which views to unmount, and `canGoBack` depend on it.

**Ember today.** `HistoryLocation` pushes `{ path, uuid }` (`EMBER74/@ember/routing/history-location.js`,
`pushState`/`replaceState`). On `popstate` it calls the router's URL handler; neither the location nor the
`Transition` says that this was a traversal, or how far. `Transition` has `urlMethod` (`'update'` / `'replace'`),
which is not documented as public; a `popstate`-driven transition is indistinguishable from `transitionTo` by
public API. `RouterService` has no `back()`, `forward()` or `go()`.

**React / Vue.** Vue Router's history keeps `state.position` and reports `{ delta, type, direction }` to listeners
(`opts.history.listen((_to, _from, info) => ...)` in `IONIC/packages/vue-router/src/router.ts`); the Ionic layer
reads `opts.history.state.position` after each navigation. React Router exposes `navigationType`
(`POP` / `PUSH` / `REPLACE`); `IonRouter.tsx` combines it with its own `LocationHistory`.

**Workaround.** After each `routeDidChange`, read `history.state.ionPosition`; if missing, the entry is new, and
it is stamped with `history.replaceState({ ...history.state, ionPosition }, '')`. Replace vs push comes from our
own API when the navigation started there, else from `transition.urlMethod`.

**Sketch.**

```ts
interface Transition {
  /** New. */
  readonly navigation: {
    type: 'push' | 'replace' | 'traverse' | 'reload' | 'initial';
    /** Entries moved for 'traverse' (negative = back). 0 otherwise. */
    delta: number;
    /** Index of the destination entry in this session's history. */
    index: number;
  };
}
interface RouterService {
  /** New. */ back(): Transition; forward(): Transition; go(delta: number): Transition;
  /** New. */ readonly historyIndex: number; readonly canGoBack: boolean;
}
```

The Navigation API (`navigation.currentEntry.index`, `navigate` event `navigationType`) gives the browser side of
this; Ember's location classes would need to carry it into the transition.

## R4. Per-navigation metadata that survives redirects

**Need.** `routerLink` with `routerDirection="root"` and a custom `routerAnimation` must apply to the navigation
that finally lands, including after `Route#redirect` or an aborted-and-retried transition.

**Ember today.** `transitionTo`/`replaceWith` accept models and `{ queryParams }` only. `Transition#data` is a public
bag, set after the transition object exists; its doc comment says it is copied to transitions created by `retry()`,
and a redirect starts a transition from a new intent with empty `data` (read from source, not run). `<LinkTo>` has no way to pass anything.

**React / Vue.** A staged "incoming route params" object in the Ionic layer, matched to the next location change.
Vue's version has explicit ownership rules for guard redirects and failures (`stageRouteParams`,
`isGuardRedirectOf`, `discardStagedStateFor` in `router.ts`); it is the most intricate part of that file.

**Workaround.** Same staging, claimed in `routeWillChange`, applied in `routeDidChange`, discarded on abort.

**Sketch.**

```ts
router.transitionTo('item', id, { queryParams, meta: { direction: 'forward', animation } });
<LinkTo @route="item" @model={{id}} @meta={{hash direction="root"}} />
interface Transition { readonly meta: Readonly<Record<string, unknown>> }   // inherited by redirects and retries
```

## R5. Preview and cancellable transitions (swipe back)

**Need.** During an iOS edge swipe the previous page is visible and moves with the finger. Releasing either
completes the navigation or cancels it with no side effect.

**Ember today.** A transition is a promise chain: resolve models, then commit URL and route state. There is no
"prepared but not committed" state, no way to render the destination before commit, and no cancel after commit.
The Route Manager's `willEnter`/`willExit` receive `cancel()`, which aborts before work starts; it is not a
two-phase commit.

**React / Vue.** They do not ask the router either. The previous view is already mounted (keep-alive).
`ion-router-outlet` calls `swipeHandler.onStart()`, the integration starts `commit(..., { progressAnimation: true })`,
and on `onEnd(true)` it calls `router.back()` and suppresses the next animated commit (`skipTransition` in
`IonRouterOutlet.ts`). Their routers navigate synchronously enough that the gap is not visible.

**Workaround.** Same sequence. Ember-specific costs: between gesture end and `routeDidChange` the URL and
`currentRoute` still describe the page that already left the screen; `beforeModel`/`model` of the revealed route
run *after* it is visible; if a guard aborts, the integration has to swap the pages back without animation.

**Sketch.**

```ts
interface RouterService {
  /** New. Resolves the destination without committing URL or activating routes. */
  prepare(target: string | { delta: number }): Promise<PreparedTransition>;
}
interface PreparedTransition {
  readonly to: RouteInfoWithAttributes;       // models resolved
  commit(): Transition;                        // no further async work; URL and routes switch now
  discard(): void;
}
```

With R1/R2, `prepare({ delta: -1 })` for a retained instance could resolve immediately from the retained context.

## R6. Transition phases that can await the view

**Need.** Order: `ionViewWillLeave`/`WillEnter` → animation → `DidEnter`/`DidLeave` → release the old view. The
router should not consider the navigation settled (and should not start the next one's teardown) until the view
layer says so.

**Ember today.** 7.4: `routeDidChange` fires when routes are set up; rendering happens in a later run-loop queue;
nothing waits for the view. 7.5: `didEnter(bucket, state): void`, `exit(bucket, state): void`,
`didExit(bucket, state): void` are synchronous (`route-manager.d.ts`); only `enter` returns a promise, and that is
for data.

**React / Vue.** `await ionRouterOutlet.commit(...)` inside the integration (`handlePageTransition`), outside the
router's control; a lock in `ion-router-outlet` (`createLockController`) serializes commits; React adds a 5 s
timeout (`StackManager.tsx`).

**Workaround.** Same. A second navigation that arrives mid-animation queues behind the outlet lock while Ember's
state has already moved on.

**Sketch.**

```ts
interface RouteManager<Bucket> {
  /** New, optional. Awaited after the new level has rendered and before the old level is released. */
  transition?(state: { from?: { bucket: Bucket; element?: Element }; to: { bucket: Bucket; element?: Element };
                       navigation: Transition['navigation']; signal: AbortSignal }): Promise<void>;
}
```

plus a `rendered: Promise<void>` on the transition (resolves when the destination's DOM is in place), which would
also remove the need for `registerCallback` handshakes between outlet and page.

## R7. Suspend and resume, distinct from enter and exit

**Need.** Pushing `/b` on top of `/a` leaves `/a` alive. `/a` should get "will leave / did leave" (Ionic's
lifecycle), not teardown.

**Ember today.** Leaving the active hierarchy is exit: `willExit` → `_internalReset` (calls `resetController`),
`exit` → `deactivate`, `teardownViews` (`EMBER75/.../classic/manager.js`). On return, `model()` runs again
and `activate` fires. There is no state between active and exited.

**React / Vue.** Component instances persist; Ionic lifecycle hooks are the suspend/resume signal
(`useIonViewWillLeave`, `onIonViewDidLeave`); nothing is torn down until the view leaves the stack.

**Workaround.** The view (component tree and its state) persists; the route does not. Kept pages keep rendering
with their last `@model`; `resetController` has already run on the shared controller.

**Sketch.** With R1's `shouldRetain`: a retained instance receives `suspend(bucket, state)` instead of
`willExit`/`exit`, and `resume(bucket, state)` instead of `willEnter`/`enter` when it becomes current again;
the manager decides whether `resume` refreshes the context.

## R8. Per-instance controller and query params

**Need.** `/list?filter=a` under `/list?filter=b` (two instances), or tab A's `?q=` kept while tab B is active.

**Ember today.** Query params are properties of the singleton controller for the route; sticky values live in the
app-wide `BucketCache`; classic interop exposes them per bucket = per route name (`qp(bucket)`,
`finalizeQueryParamChange`). The non-classic manager surface has no query param story yet.

**React / Vue.** `useSearchParams` / `route.query` are values of the location captured per view; tab bars remember
each tab's last URL including search (`IonTabBar` `currentHref`).

**Workaround.** `RouteInfo.search` per history entry and per tab href, so URLs restore correctly; hidden views of
the same route see the current controller values.

**Sketch.** Query params delivered as part of the instance's context (`@context.queryParams`, read-only per
instance) under non-classic managers, with updates as navigations (R3 `replace`).

## R9. Public access to what a level renders

**Need.** Given a `RouteInfo`, get the component to invoke, the resolved context and (for classic) the controller.

**Ember today.** 7.4: private (`route[RENDER_STATE]`, or `owner.lookup('template:name')` + `route.controller`).
7.5: available to the route's own manager (`getInvokable(bucket)`, the value resolved by `enter`,
`bucket.controller` for classic) and to the wrapper as `@Component`/`@context`/`@bucket`. Not available to other
code, and the classic manager cannot be obtained or decorated through public API: `getRouteManager` is not
re-exported from `@ember/routing` (`EMBER75/@ember/routing/index.js`).

**Workaround.** Strategy B: lookups. Strategy A: a manager for `IonRoute extends Route` that forwards to the classic
manager (reached through a private import) and records invokable/context. Run on 7.5.0-beta.4 in M14
(ROUTE-MANAGER-SPIKE.md): it works, with the limits listed under R15.

**Sketch.** Either export a way to compose managers:

```ts
import { getRouteManager } from '@ember/routing';          // new export: the factory registered for a definition
setRouteManager((owner) => decorate(getRouteManager(Route)!(owner)), IonRoute);
```

or expose it on `RouteInfoWithAttributes`: `routeInfo.invokable`, `routeInfo.attributes` (exists),
`routeInfo.bucket`.

## R10. Outlet context for components

**Need.** A component (our outlet, a page, a back button) needs to know which route level it is rendered in, and
the outlet needs the child of *that* level.

**Ember today.** 7.4: `{{outlet}}` reads the `outletState` dynamic scope, so it works at any depth inside a
component, but nothing but `{{outlet}}` can read it publicly. 7.5: route templates get `@outlet`; `{{outlet}}`
inside a component asserts under a non-classic level ("works only under a classic route … pass
`@outlet={{@outlet}}` to the component", `root-outlet.js`). There is no context API for components.

**React / Vue.** Context / provide-inject: `viewDepthKey`, `matchedRouteKey` (Vue outlet), `NavContext`,
`StackContext`, `IonLifeCycleContext` (React).

**Workaround.** DOM: a nested outlet walks up to the first ancestor that sits in an outlet after a view marker
(pages find their view the same way). Content that core moves elsewhere breaks the walk: a presented inline modal
lives under `ion-app`, so `ionic-ember` records each inline overlay's anchor (`overlayAnchor`) for the walk to jump
back. Overlays rendered by `useIonModal` / controllers have no anchor, so a routed outlet inside one renders the
children of `application`.

**Sketch.** A public, read-only "current route level" for components, for example a helper/keyword
`(current-route-info)` resolved from the same scope `{{outlet}}` uses, or a general context API (provide/consume)
that the router populates.

## R11. Parallel history stacks (tabs)

**Need.** Each tab has its own back stack; switching tabs restores the tab's last URL; the browser's single history
still works.

**Ember today.** Nothing. One linear history, one active hierarchy.

**React / Vue.** `LocationHistory.tabHistory[tab]`, `changeTab`/`resetTab`/`setCurrentTab`,
`findLastLocation` with `pushedByRoute` (`IONIC/packages/react/src/routing/LocationHistory.ts`,
`IONIC/packages/vue-router/src/locationHistory.ts`).

**Workaround.** Ported as is. No router change is strictly required once R3 exists; listed because R1/R2 retention
has to allow several retained subtrees (one per tab) under one parent.

## R12. Runtime route definitions

**Need (React only).** Routes rendered conditionally as components (`dynamic-routes` tests).

**Ember today.** `Router.map` is evaluated once. **Not planned**; Vue has `router.addRoute`, and Ionic Vue does not
depend on it. No sketch.

## R13. Substates: enabled for every resolver, and observable

**Need.** Show the loading template as a view, then replace it with the real page without a stack entry.

**Ember today.** Run in [`repros/substates-strict-resolver`](../repros/substates-strict-resolver/) (7.4.2):

- Substate routes exist only when the resolver sets `moduleBasedResolver`: `_buildDSL` passes
  `enableLoadingSubstates: this._hasModuleBasedResolver()`. Ember's built-in `StrictResolver` (default since 7.2) and
  `ember-resolver` set it; the `ember-strict-application-resolver` addon does not (its PR #19 is open), so with the
  addon there are no `foo_loading` / `foo_error` routes and the templates never render. Same result run on 7.5.0-beta.4 and canary
  (2026-12-03 build).
- Entering a substate fires `routeWillChange` with `transition.isIntermediate === true`, after the substate's
  `setupContexts` (router_js `getTransitionByIntent`), and no `routeDidChange`. `currentRouteName` is the substate.
- Landing on an error substate fires `routeDidChange` with `to` = the route that failed, while `currentRouteName`
  is `foo_error` (`transitionDidError`).

**Workaround.** One run loop after `routeWillChange`, read `currentRouteName`; when Ember entered no substate
(strict resolver addon), look the loading template up by Ember's names. The `isIntermediate` `routeWillChange` is
ignored: before the test apps moved to Ember's built-in resolver, nothing exercised it, and it was taken for a new
navigation (back to a mounted page waited for the model; a cancelled push came back). The template is rendered as a provisional view of
the outlet (DESIGN 9.7.1).

**Sketch.** Get the addon fixed (or move apps to the built-in resolver). Document `routeWillChange` +
`isIntermediate` as "substate entered"; `routeDidChange` for substates was declined by design
(emberjs/ember.js#19449). On the error path, say which substate landed. Draft:
[rfcs/01](rfcs/01-substates-resolver-issue.md).

## R14. Location API

**Need.** `go(delta)`, read/write of per-entry state, for all location types, so integrations do not reach for
`window.history` (which is wrong under `none` and in tests).

**Sketch.**

```ts
interface Location {
  go?(delta: number): void;
  getState?(): Record<string, unknown> | null;
  setState?(patch: Record<string, unknown>): void;     // merge into the current entry
}
```

## R15. Decorating the classic manager

**Need.** Strategy A wants the classic behavior unchanged plus a view of what each level renders. The natural shape is
a decorator around the classic manager.

**Ember today (7.5.0-beta.4, run in the M14 spike).**

- The classic manager is reachable only through the private `getRouteManager(Route)` (R9). The decorator calls that
  factory itself, so each owner gets a second `ClassicRouteManager` next to the router's.
- The decorator must hand the router the classic bucket unchanged: classic code tests
  `bucket instanceof ClassicRouteBucket` (`EMBER75/@ember/-internals/routing/route-managers/classic/query-params.js`,
  `substates.js`, `manager.js` `triggerErrorEvent`). It cannot attach its own per-route state to the bucket.
- `ClassicRouteManager.createRoute` records itself, not the decorator, on the route
  (`associateRouteManagement(route, this, bucket)`); `Route#refresh` and the query param actions dispatch through
  that record (`EMBER75/@ember/routing/route.js`), so they bypass the decorator.
- Its methods read private fields, so they must be called with the classic instance as receiver (no ES `Proxy`).
- `getInvokable` only returns a promise, and a route without a template gets an implicit `<@outlet />` invokable
  that cannot be told apart from a real template without a `template:` lookup.

**Workaround.** `IonRouteManager` forwards every method bound to its classic instance, records invokable, context,
controller and owner at `didEnter`, and checks template presence with a lookup (`src/route-manager/`).

**Sketch.**

```ts
import { getRouteManager } from '@ember/routing';                 // R9
interface CreateRouteArgs {
  name: string;
  /** New: the manager the router dispatches to for this route, recorded by associateRouteManagement. */
  manager?: RouteManager;
}
interface RouteManagerWithClassicInterop<Bucket> {
  /** New: true when the route has its own template (the invokable is not the implicit outlet). */
  hasTemplate?(bucket: Bucket): boolean;
}
```

and classic code that finds the route through `getRouteManagement`/the manager instead of `instanceof`, so a
decorator may wrap the bucket.

## What the Route Manager (RFC 1169) already improves

- An official seam per route class (`setRouteManager`), with prototype-chain lookup, so an addon can scope its
  behavior to routes that opt in.
- The invokable, context and bucket are explicit values rather than private render state.
- `enter` gets an `AbortSignal`; `willEnter`/`willExit` can `cancel()`.
- Route templates receive `@outlet`, which is a cleaner hook than dynamic scope for an outlet component.

## What it does not change (as of 7.5.0-beta.4)

- One bucket per route name per owner (R1). One `main` child per level (R2).
- Lifecycle hooks after data are synchronous (R6). No suspend state (R7).
- No history information on the navigation state: `NavigationState` is `{ from?, to }` (R3).
- Query params exist only behind `classicInterop`, which the types say is not for managers outside the
  framework (R8).
- The classic manager cannot be composed from public API (R9), and a private composition has the limits in R15.

## Suggested order for an RFC

R3 (history info) and R4 (meta) are small, additive and useful to every animation library. R9 (composition) is one
export; R15 makes that export usable for decorators. R1 + R2 + R7 are one design problem ("retained route instances") and are the ones that would let a stack
router be a route manager rather than a parallel renderer. R5 and R6 build on them.

Drafts written from this order: [rfcs/README.md](rfcs/README.md).
