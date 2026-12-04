# Differences from React and Vue

ionic-ember follows `@ionic/react` and `@ionic/react-router` as closely as Ember allows: same component names, same
args (as `@args`), same behavior. Of the 533 tests of `@ionic/react` and `@ionic/react-router`, 432 run in ionic-ember
as they are and 72 are adapted (same intent, Ember mechanics). 26 test React-only code. 3 cannot exist on Ember
today (dynamic routes and per-route case sensitivity).

The main differences:

- **Routes are Ember's.** `Router.map`, not components: no `IonRoute`, no `IonReactRouter` wrapper, no dynamic route
  tables. Links take a URL (`@routerLink`) or an Ember route (`@route` + `@model`).
- **One route object and controller per route name.** Two stacked pages of one route share `@controller`; read
  per-page data from `@model`.
- **Model hooks run before a new page renders.** A push shows the route's loading template at once, and back never
  waits ([Navigation](./navigation#slow-model-hooks-loading-templates)).
- **Hooks become functions with a context.** `useIonModal(this, Component, () => args)` returns
  `{ present, dismiss, isOpen }` instead of a tuple; the context (a component or service) gives the owner and cleans
  up when it is destroyed.
- **No `ref`, no HOCs.** Use modifiers for elements and lifecycle; `withIonLifeCycle` has no counterpart.
- **Two-way binding is `@onUpdate`**, Vue's `v-model` list.

Every export of `@ionic/react`, `@ionic/react-router`, `@ionic/vue` and `@ionic/vue-router`, with its Ember
counterpart and status, follows.

<!--@include: ../../docs/PARITY.md{3,}-->
