# Parity: `@ionic/react`, `@ionic/react-router`, `@ionic/vue`, `@ionic/vue-router` → `ionic-ember`

Reference: Ionic 9.0.15. Export lists were read from `packages/react/src/index.ts` (and the modules it re-exports),
`packages/react-router/src/index.ts`, `packages/vue/src/index.ts`, `packages/vue-router/src/index.ts`.

Status values:

- **1:1** — same name, same behavior, same arguments (as `@args`).
- **adapted** — same capability, different shape because Ember differs. The reason is given.
- **not possible** — cannot be done on Ember today. The reason is given; see ROUTER-REQUIREMENTS.md where cited.
- **not planned** — possible, but left out of v1.

Package column: `ie` = `ionic-ember`, `ier` = `ionic-ember-router`.

## 1. `@ionic/react` — setup and utilities

| React export | Ember equivalent | Pkg | Status | Notes |
| --- | --- | --- | --- | --- |
| `setupIonicReact(config)` | `setupIonicEmber(config)` | ie | 1:1 | Adds `html.ion-ce`, calls `initialize(config)`. |
| `getConfig()` | `getConfig()` | ie | 1:1 | |
| `isPlatform(platform)`, `getPlatforms()` | same | ie | 1:1 | Bound to `window`. |
| `createAnimation`, `createGesture`, `iosTransitionAnimation`, `mdTransitionAnimation`, `IonicSlides`, `getTimeGivenProgression`, `getIonPageElement`, `openURL`, `LogLevel`, `IonicSafeString` | re-exported | ie | 1:1 | From `@ionic/core/components`. |
| All re-exported types (`AnimationBuilder`, `ModalOptions`, `*CustomEvent`, `*EventDetail`, ...) | re-exported | ie | 1:1 | `src/core-reexports.ts` copies React's list. |
| `generateId(type)` | `generateId(type)` | ie | 1:1 | |
| `createDebugLogger(namespace)`, `DebugLogger` | same | ie | 1:1 | Gated on `LogLevel.DEBUG`, like `utils/debug.ts`. |
| `IonicReactProps` (`className`, `style`) | none | — | adapted | `...attributes` carries `class`/`style`. |
| `ReactComponentOrElement` | `ComponentLike<S>` | ie | adapted | Glimmer has no element values; a component plus args. |

## 2. `@ionic/react` — components

| React export | Ember equivalent | Pkg | Status | Notes |
| --- | --- | --- | --- | --- |
| 72 generated proxies (`IonAccordion` … `IonToolbar`, `components.ts`) | same names | ie | 1:1 | Props → `@args` (set as properties), events → `{{on}}` or `@onIonX`. `ref` → modifier. |
| `IonApp` | `IonApp` | ie | 1:1 | No overlay manager needed. |
| `IonPage` | `IonPage` | ie | 1:1 | Lifecycle args added (`@onIonViewWillEnter`, ...). |
| `IonIcon` | `IonIcon` | ie | 1:1 | Same `ios`/`md` selection and the same `name` warning. |
| `IonButton`, `IonCard`, `IonFabButton`, `IonItem`, `IonItemOption`, `IonRouterLink`, `IonBreadcrumb` | same | ie | 1:1 | `@routerLink`, `@routerDirection`, `@routerOptions`, `@routerAnimation`. Ember addition: `@route`, `@model(s)`, `@query`. A relative `@routerLink` resolves against the route it is rendered in, like React Router's `<Link>` (DESIGN 9.12). A click on the `…` of collapsed breadcrumbs does not follow the hidden breadcrumb's link (React's does; core with `href` does not). The `href` the element shows is the router location's URL for the target (`rootURL`, `#` on the hash location), so a link opened in a new tab works; React shows `routerLink` as given. |
| `HrefProps<T>` | `HrefArgs` | ie | adapted | Type name follows Ember's "args". |
| `IonModal`, `IonPopover`, `IonAlert`, `IonActionSheet`, `IonLoading`, `IonToast` | same | ie | 1:1 | Inline overlays: `@isOpen`, `@trigger`, `@keepContentsMounted`, `@onDidDismiss`, ... Block content for modal/popover. |
| `IonNav` | `IonNav` | ie | 1:1 | `@root` and pushed components may be Glimmer components. |
| `IonNavLink` | `IonNavLink` (generated) | ie | 1:1 | `@component` may be a Glimmer component (the nav's delegate renders it). |
| `IonTabs` | `IonTabs` | ie | adapted | React accepts children or a function child receiving `IonTabsContext`. Ember yields the context: `<IonTabs as |tabs|>`. Outlet-vs-tab detection reads the DOM after render instead of React children. With a router, attributes and modifiers land on both the page `div` and `ion-tabs`, as React spreads the props on both. |
| `IonTabsContext`, `IonTabsContextState` | block param of `IonTabs` | ie | adapted | No context API in Glimmer. `{ activeTab, selectTab, hasRouterOutlet }`. `tabBarProps` is internal and not exposed. |
| `IonTabBar` | `IonTabBar` | ie | 1:1 | Tab buttons are discovered from the DOM instead of React children. Works without `IonTabs`. |
| `IonTabButton` | `IonTabButton` | ie | 1:1 | `@onClick` receives the `ionTabButtonClick` event, as in React. `@tab` is set as a property only: React's wrapper also writes a `tab` attribute, so `ion-tab-button[tab="x"]` selectors (used by some upstream tests) do not match; core's `#tab-button-x` id does. |
| `IonBackButton` | `IonBackButton` | ie | 1:1 | `@defaultHref`, `@routerAnimation`. |
| `IonRouterOutlet` | `IonRouterOutlet` | ie, ier | 1:1 | Like React, `ionic-ember`'s outlet renders the routed one (from `ionic-ember-router`) once the router is set up, through the nav context, and is a plain `<ion-router-outlet>` otherwise. `@ionPage`, `@swipeGesture`, `@animated`, `@animation`, `@mode`, `@id` supported; Ember addition `@parentRoute`. `basePath` has no meaning (route table is central). |
| `IonRoute`, `IonRouteProps` | none | — | not possible | Routes are declared in `Router.map`, not as components. `disableIonPageManagement` has no equivalent: a view without `IonPage` simply is not animated. |
| `CreateAnimation` (component) | `{{ionAnimation ...}}` modifier | ie | adapted | A wrapper component that reaches into its children is not idiomatic; same options as named args. |
| `withIonLifeCycle(Component)` | none | — | not possible | HOC over class components. Use `IonPage` args, `{{on "ionViewWillEnter"}}`, or the modifiers. |

## 3. `@ionic/react` — hooks

| React export | Ember equivalent | Pkg | Status | Notes |
| --- | --- | --- | --- | --- |
| `useIonViewWillEnter(cb, deps)` etc. (4) | `{{on "ionViewWillEnter" cb}}` on `IonPage`; `@onIonViewWillEnter`; modifiers `onIonViewWillEnter` … `onIonViewDidLeave` usable on any element inside a page | ie | adapted | Hooks need React's render context. The events are real DOM events on the page element, so `{{on}}` is enough. The modifier form covers "any component inside the page". A function returned from the callback is run on teardown, like the hook's destructor. `deps` has no equivalent (autotracking). |
| `useIonModal(component, props)` → `[present, dismiss]` | `useIonModal(context, component, argsOrThunk)` → `{ present, dismiss, isOpen }` | ie | adapted | Needs a destroyable context for owner and cleanup. Args typed against the component signature (`NoInfer`, as in React 9). Passing a rendered element (React's second overload) is not possible: Glimmer has no element values; pass component + args. |
| `useIonPopover` | `useIonPopover(context, component, argsOrThunk)` | ie | adapted | Same. |
| `useIonAlert()` | `useIonAlert(context)` → `{ present, dismiss }` | ie | adapted | Same overloads: `(message, buttons?)` or `(options)`. |
| `useIonToast()` | `useIonToast(context)` | ie | adapted | `(message, duration?)` or `(options)`. |
| `useIonActionSheet()` | `useIonActionSheet(context)` | ie | adapted | `(buttons, header?)` or `(options)`. |
| `useIonLoading()` | `useIonLoading(context)` | ie | adapted | `(message?, duration?, spinner?)` or `(options)`. |
| `UseIon*Result` types | same names | ie | adapted | Object types, not tuples. |
| `useIonPicker` | none | — | n/a | Removed in Ionic 9. |
| `useIonRouter()` | `@service ionRouter` or `useIonRouter(context)` | ier / ie | adapted | Same methods: `push`, `goBack`, `back`, `navigateRoot`, `canGoBack`, `routeInfo`; plus Vue's `replace`, `forward`, `navigate`. `push` also accepts `{ route, models, query }`. |
| `UseIonRouterResult` | `IonRouterApi` | ie | adapted | |

## 4. `@ionic/react` — contexts and routing internals (exported for `@ionic/react-router`)

| React export | Ember equivalent | Pkg | Status | Notes |
| --- | --- | --- | --- | --- |
| `NavContext`, `NavContextState` | `getNavContext(context)`, `setNavContext(owner, ctx)`, `NavContextState` | ie | adapted | Registry keyed by owner instead of React context. `getIonRoute`/`getStackManager` dropped (React component plumbing). `resolveHref`, `registerIonPage`, `isInOutlet`, `router` added. |
| `IonRouterContext`, `IonRouterContextState` | `NavContextState.router` | ie | adapted | |
| `IonLifeCycleContext`, `DefaultIonLifeCycleContext`, `IonLifeCycleContextInterface`, `LifeCycleCallback` | none | — | adapted | Not needed: lifecycle is delivered as DOM events on the page element. |
| `StackContext`, `StackContextState` | `NavContextState.registerIonPage` / `isInOutlet` | ie | adapted | |
| `RouteManagerContext`, `RouteManagerContextState` | `ViewStacks` instance on `IonRouterService` | ier | adapted | Internal. |
| `ViewLifeCycleManager` | `{{#each}}` in `IonRouterOutlet` + `ViewItem.mount` | ier | adapted | Internal. |
| `LocationHistory` | `LocationHistory` | ier | 1:1 | Ported from the Vue variant (position-aware); passes React's unit tests where the API matches. Exported from `ionic-ember-router` for custom sources. |
| `NavManager` | `IonRouterService` | ier | adapted | Internal. |
| `ViewItem` | `ViewItem` | ier | adapted | `reactElement` → `level.component` + tracked `model`. |
| `ViewStacks` (abstract) | `ViewStacks` (concrete) | ier | adapted | |
| `RouteInfo`, `RouteAction`, `RouterDirection`, `RouterOptions` | same | ie | 1:1 | `RouteInfo` gains `routeName`, `position`, `delta`. |

## 5. `@ionic/react-router`

| Export | Ember equivalent | Pkg | Status | Notes |
| --- | --- | --- | --- | --- |
| `IonReactRouter` | `setupIonicRouter(owner)` (instance initializer) + Ember's router with `locationType: 'history'` | ier | adapted | Ember's router is application-wide; nothing to wrap. |
| `IonReactHashRouter` | same, with `locationType: 'hash'` | ier | adapted | Position tracking works through `history.state` for hash URLs too. |
| `IonReactMemoryRouter` (`initialEntries`) | same, with `locationType: 'none'` → `MemoryHistoryAdapter` | ier | adapted | `initialEntries` → `visit(url)` in tests. A memory router outside an Ember app is not possible (see below). |
| `<Route>` / `<Routes>` inside `IonRouterOutlet` | `Router.map` | — | not possible | Component-declared, dynamic routes do not exist in Ember (ROUTER-REQUIREMENTS.md R12). |
| `<Navigate>` redirects | `Route#redirect` / `beforeModel` + `router.replaceWith` | — | adapted | Staged direction/animation survive a redirect (DESIGN 9.6). |
| `useParams`, `useLocation` in pages | `@model`, `@controller`, `ionRouter.routeInfo` | ier | adapted | |
| Keep-alive stack, transitions, swipe back, page lifecycle, tabs with per-tab history | same behavior | ier | adapted | Implemented on our own stack (strategy B). Limits: shared controller/route per route name; a new page renders after its model hooks, so a push shows the route's loading template meanwhile (DESIGN 9.7.1, 9.12). |
| `StackManager` view retention | same behavior | ier | adapted | Follows React where it differs from Vue: an out-of-scope outlet unmounts its views 250 ms after its parent leaves; on `pop` a leaf view without params stays mounted (hidden) until the next push; a view with no `IonPage` after 300 ms is treated as page-less; a tab's `pushedByRoute` is cleared only for sibling tabs of the same tab bar (issue 23101). DESIGN 9.6. |
| `react-router/test/base` e2e app | `ionic-ember-router/test-support` + `tests/helpers/react-app` | ier | adapted | Cypress commands → `assertIonPageVisible`/`Hidden`/`DoesNotExist`, `browserBack`/`Forward`, `hardwareBack`, `ionNav`, `ionTabClick`, `ionBackClick`, `lifecycleLog`. Browser history is the memory adapter; `win.history.go(n)` → `ionRouterService().history.go(n)`. |
| Standalone URL router without the host framework's app | none | — | not planned | Use `IonNav` (URL-less). DESIGN 8.5. |

## 6. `@ionic/vue` exports not in React

| Vue export | Ember equivalent | Pkg | Status | Notes |
| --- | --- | --- | --- | --- |
| `IonicVue` plugin | `setupIonicEmber` | ie | adapted | |
| `modalController`, `popoverController`, `alertController`, `actionSheetController`, `loadingController`, `toastController` | same names | ie | 1:1 | Wrapped as in `vue/src/controllers.ts`: define the element on `create`, add `EmberDelegate` for modal and popover. `create({ component })` accepts a Glimmer component; `componentProps` should be a plain object (getters stay reactive). |
| `menuController` | re-exported | ie | 1:1 | |
| `onIonViewWillEnter` … `onIonViewDidLeave` | modifiers of the same names | ie | adapted | Vue's are setup-time hooks. |
| `useBackButton(priority, handler)` | `useBackButton(context, priority, handler)` | ie | adapted | Unregisters on context destroy as well as through `unregister()`. |
| `useKeyboard()` | `useKeyboard(context)` | ie | adapted | `isOpen` and `keyboardHeight` are tracked getters instead of refs. |
| `useIonRouter()` (`push`, `replace`, `back`, `forward`, `navigate`, `canGoBack(deep)`) | on `IonRouterApi` | ier | 1:1 | Merged with React's. |
| `v-model` on inputs | `@value` + `@onUpdate` (or `{{on}}`) | ie | adapted | Same element/prop/event table as Vue's `componentModels`. Ember has no two-way binding syntax. |
| `IonTabs` slots `top` / `bottom` | `slot="top"` on `IonTabBar` | ie | 1:1 | Plain slot attribute. |
| `globalExtensions` (Vue type augmentation) | `template-registry.ts` (Glint) | ie | adapted | |
| `IonRouterOutlet` exposing `registerIonPage` to pages via props | marker + DOM lookup | ier | adapted | DESIGN 9.5. |

## 7. `@ionic/vue-router`

| Export | Ember equivalent | Status | Notes |
| --- | --- | --- | --- |
| `createRouter(opts)` | `setupIonicRouter(owner)` | adapted | Ember creates its router. |
| `createWebHistory`, `createWebHashHistory`, `createMemoryHistory` | Ember `locationType` `history` / `hash` / `none` | adapted | |
| `tabsPrefix` option | none | not planned | Tab membership comes from `IonTabBar` hrefs, as in React. |
| navigation guards interplay (`beforeEach` redirects keep staged direction) | `routeWillChange` claim/discard logic | adapted | DESIGN 9.6 step 1. |

## 8. Capabilities that are not exports

| Capability | Status | Notes |
| --- | --- | --- |
| SSR / hydration (`ionRenderToString`, Next.js `'use client'`) | not planned | FastBoot is out of scope for v1; modifiers do not run on the server, so props would not be set. |
| React StrictMode / Suspense handling in overlays and outlets | n/a | Framework-specific. Ember analogs (destroy while open, async route models) are covered by tests. |
| Engines | not planned (B) / possible (A) | The manager contract carries the route owner. |
| Use without the host framework's application | adapted | `ionic-ember/standalone`: `mountIonic`, `createIonicOwner`. React/Vue need their runtime too, but no app container. |
