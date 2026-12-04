# ionic-ember — Design

Status: design, ready to implement. Date: 2026-12-03.
Targets: `@ionic/core` 9.x (reference source 9.0.15), Ember 7.4 (stable) and 7.5 beta, Node 22, pnpm 10.

`ionic-ember` is a community project. It is not affiliated with Ionic. The goal is the closest practical 1:1 with
`@ionic/react` + `@ionic/react-router` (and `@ionic/vue` + `@ionic/vue-router`), written the way Ember code is written.

Companion documents: [PARITY.md](./PARITY.md), [TEST-PLAN.md](./TEST-PLAN.md),
[ROUTER-REQUIREMENTS.md](./ROUTER-REQUIREMENTS.md).

Source references use these roots:

- `IONIC/` = `/home/user/ionic-team/ionic-framework` (main @ 9.0.15)
- `EMBER74/` = `ember-source@7.4.2` package, `dist/dev/packages/`
- `EMBER75/` = `ember-source@7.5.0-beta.4` package, `dist/dev/packages/`

## 0. What was verified, and what was not

Verified by reading source (paths given where used) or by the coordinator's spike:

- V1. All six overlays in React 9 are *inline* overlays built by one factory
  (`IONIC/packages/react/src/components/createInlineOverlayComponent.tsx`); `useIonPicker` and `pickerController` are
  gone in v9 (`IONIC/BREAKING.md`, "Legacy Picker"). `@ionic/react` exports no controllers, only hooks
  (`IONIC/packages/react/src/components/index.ts`). `@ionic/vue` exports wrapped controllers
  (`IONIC/packages/vue/src/controllers.ts`).
- V2. `ion-router-outlet` contract: `commit(enteringEl, leavingEl, opts)`, `swipeHandler = {canStart, onStart, onEnd}`,
  `swipeGesture` prop, lifecycle events dispatched by core's `transition()`
  (`IONIC/core/src/components/router-outlet/router-outlet.tsx`).
- V3. Framework delegate contract: `attachViewToDom(container, component, props, cssClasses) => Promise<HTMLElement>`,
  `removeViewFromDom(container, element)`; inline overlays without a delegate use `CoreDelegate`, which moves the
  overlay element itself under `ion-app` and wraps loose children in `.ion-delegate-host`
  (`IONIC/core/src/utils/framework-delegate.ts`).
- V4. Ionic 9 removed the `ion-nav` ↔ `ion-router` link; `ion-nav` is a URL-less imperative stack
  (`IONIC/BREAKING.md`, "Nav").
- V5. Ember 7.4: `renderComponent` and `renderSettled` are exported from `@ember/renderer`
  (`EMBER74/@ember/renderer/index.js`). `renderComponent(component, { owner = {}, env, into, args })` builds a
  *strict* renderer cached per owner, clears `into` on first render and destroys a previous render into the same
  element (`EMBER74/shared-chunks/index-CIxO0NXy.js`, `function renderComponent`).
- V6. Spike (coordinator): `renderComponent` `args` must be own enumerable properties or getters on a plain object;
  getter args are reactive; `result.destroy()` clears the host. `initialize()` + `defineCustomElement` from
  `@ionic/core/components/ion-button.js` hydrates in an Ember rendering test.
- V7. Ember 7.4 outlet state is a plain tree rebuilt on every `_setOutlets`:
  `{ render: { owner, name, controller, model, template }, outlets: { main } }`
  (`EMBER74/@ember/routing/router.js` `_setOutlets`, `EMBER74/@ember/routing/route.js` `buildRenderState`).
  One level renders one child.
- V8. Ember 7.5 beta: `setRouteManager` and `routeCapabilities` are exported from `@ember/routing`
  (`EMBER75/@ember/routing/index.js`). `EmberRouter.getRoute(name)` caches one `{manager, bucket}` per route name
  per owner (`EMBER75/@ember/routing/router.js`, `getRoute`, `#routeManagement`). The outlet provider is cached per
  bucket (`managerOutlets` WeakMap in `EMBER75/@ember/-internals/routing/route-managers/root-outlet.js`), and
  `OutletState.outlets` has a single `main`. So one route name is one rendered instance, and one outlet level is one
  child. `{{outlet}}` in a component asserts under a non-classic level (same file, `outletHelper`).
- V9. The classic manager is registered on `Route` with `setRouteManager(owner => new ClassicRouteManager(owner), Route)`
  (`EMBER75/@ember/routing/route.js:1469`) and `getRouteManager` walks the prototype chain
  (`.../route-managers/registry.js`), so a subclass of `Route` can carry a different manager. `getRouteManager` is not
  re-exported from `@ember/routing`.
- V10. `HistoryLocation` writes `history.state = { path, uuid }`; there is no position or delta
  (`EMBER74/@ember/routing/history-location.js`).
- V11. `intermediateTransitionTo` (loading/error substates) calls `updatePaths` but does not trigger
  `routeDidChange` (`EMBER74/@ember/routing/router.js:589`).
- V12. `@ionic/docs@9.0.15` ships `core.json` (Stencil `docs-json`): 94 components with `props[{name, attr, type,
  reflectToAttr, mutable, default}]`, `events[{event, detail, bubbles}]`, `methods`, `slots`.

Not verified (each has a spike step in the plan, section 12):

- U1. That Glimmer sets Stencil props as *properties* when written as `prop={{value}}` on a defined custom element.
  The design does not depend on it: props are set by a modifier.
- U2. That a dynamic `class={{...}}` update on a hydrated Ionic element wipes Stencil's host classes, and that the
  "class guard" in 4.3 fixes it.
- U3. Glimmer modifier install order between a parent element and its descendants (4.6 and 9.5 avoid relying on it).
- U4. That invoking a route template component directly, outside `{{outlet}}`, has no side effect in Ember's router
  (strategy B, 9.3).
- U5. ~~That a proxy around the classic route manager works for strategy A (9.9), in particular with
  `associateRouteManagement`.~~ Resolved in M14: it works on 7.5.0-beta.4, with limits (docs/ROUTE-MANAGER-SPIKE.md).
  `associateRouteManagement` records the classic manager, so `refresh` and query param actions bypass the proxy.
- U6. Whether `transition.data` survives a redirect, and whether reading `transition.urlMethod` is stable.
- U7. Synthetic pointer events driving Ionic's swipe gesture inside QUnit. The plan uses Playwright for swipe.

## 1. Principles

1. Components are Glimmer components named exactly as in React: `<IonButton>`, `<IonModal>`, `<IonRouterOutlet>`.
2. Hooks become plain functions that take a destroyable context (`useIonModal(this, ...)`), or modifiers. No service
   is required by `packages/ionic-ember`, so everything in it works without an Ember application.
3. Data down, events up. Props are `@args`. Events are `{{on "ionChange" fn}}`, with `@onIonChange={{fn}}` accepted
   for parity with React.
4. `packages/ionic-ember-router` is the only package that needs an Ember app and its router.
5. Private Ember API is allowed only in the router package, only where listed in 9.11, each behind one module.
6. Everything is strict-mode `.gts`. `renderComponent` builds a strict renderer (V5), so loose-mode components
   cannot be rendered into overlays or standalone hosts.

## 2. Repository layout

pnpm workspace. Each package is a v2 addon generated with
`npx ember-cli@7.4.0 addon <name> --blueprint @ember/addon-blueprint --typescript --pnpm`. Tests run inside each
addon (`tests/`, Vite dev build, testem, a test app on Ember's built-in strict resolver (`Application` + `modules`), `demo-app/`). There is no
separate `test-app` package: the coordinator's spike showed the in-addon layout works headless, and it keeps each
package's tests next to its code. The two things an in-addon QUnit run cannot cover (real browser history, pointer
gestures, pages without Ember) live in `e2e/` and `standalone-harness/`.

```
/home/user/ionic-ember
├── package.json                    private root; scripts: build, lint, test, test:e2e, generate
├── pnpm-workspace.yaml             packages: packages/*, standalone-harness, e2e
├── .npmrc                          auto-install-peers=false
├── .github/workflows/ci.yml        lint, test (7.4), test (7.5 beta, router A allowed to fail), e2e
├── docs/                           these documents
├── scripts/
│   ├── generate-proxies.mjs        component generator (section 7)
│   └── generator/
│       ├── config.mjs              excluded tags, hand-written tags, model bindings
│       ├── emit-component.mjs      one .gts per tag
│       ├── emit-index.mjs          components/index.ts, events.ts
│       └── types.mjs               Stencil type → TS type mapping
├── packages/
│   ├── ionic-ember/                section 3
│   └── ionic-ember-router/         section 9
├── standalone-harness/             plain Vite page, no Ember app (section 8.5)
│   ├── index.html
│   ├── src/main.gts                mountIonic(...)
│   ├── src/pages/*.gts
│   ├── vite.config.mjs             @embroider/vite template plugins only
│   └── tests/*.spec.ts             Playwright
└── e2e/                            Playwright against packages/ionic-ember-router/demo-app
    ├── playwright.config.ts        executablePath from PLAYWRIGHT_CHROMIUM or /opt/pw-browsers/chromium
    ├── utils/{drag,animation,nav}.ts
    └── specs/*.spec.ts
```

## 3. `packages/ionic-ember` — files and exports

```
packages/ionic-ember/
├── package.json                    name: ionic-ember; peer: ember-source >=7.4, @ionic/core ^9.0.0, ionicons ^8
├── rollup.config.mjs / babel.config.cjs / tsconfig.json        from the blueprint
├── src/
│   ├── index.ts                    public barrel (section 3.1)
│   ├── setup.ts                    setupIonicEmber, getConfig, isPlatform, getPlatforms
│   ├── core-reexports.ts           utilities and types re-exported from @ionic/core/components
│   ├── components/
│   │   ├── index.ts                GENERATED barrel
│   │   ├── generated/ion-*.gts     GENERATED, one file per tag (72 tags, section 7)
│   │   ├── ion-app.gts
│   │   ├── ion-page.gts
│   │   ├── ion-icon.gts
│   │   ├── ion-nav.gts
│   │   ├── ion-back-button.gts
│   │   ├── ion-tabs.gts
│   │   ├── ion-tab-bar.gts
│   │   ├── ion-tab-button.gts
│   │   ├── ion-router-outlet.gts   non-routed proxy; the routed one is in the router package
│   │   ├── routing/                ion-button, ion-card, ion-fab-button, ion-item, ion-item-option,
│   │   │                           ion-router-link, ion-breadcrumb (.gts each; routerLink aware)
│   │   └── overlays/               ion-modal, ion-popover, ion-alert, ion-action-sheet, ion-loading, ion-toast
│   │                               (.gts each) and inline-overlay.ts (shared base class)
│   ├── modifiers/
│   │   ├── ion-bind.ts             args → element properties, events, class (section 4)
│   │   ├── ion-lifecycle.ts        onIonViewWillEnter / DidEnter / WillLeave / DidLeave
│   │   ├── register-page.ts        IonPage ↔ nav context registration
│   │   └── ion-animation.ts        ionAnimation modifier (CreateAnimation equivalent)
│   ├── overlays/
│   │   ├── delegate.ts             EmberDelegate (section 6.1)
│   │   ├── controllers.ts          modalController, popoverController, alertController, ... (Vue-style)
│   │   ├── use-overlay.ts          shared implementation of the use* functions
│   │   └── use-ion-{modal,popover,alert,toast,action-sheet,loading}.ts
│   ├── nav/
│   │   ├── nav-context.ts          NavContext registry (section 5)
│   │   └── types.ts                RouteInfo, RouterDirection, RouteAction, RouterOptions, HrefArgs
│   ├── hooks/
│   │   ├── use-back-button.ts
│   │   └── use-keyboard.ts
│   ├── standalone/
│   │   ├── owner.ts                createIonicOwner
│   │   └── mount.ts                mountIonic
│   ├── utils/{generate-id.ts, debug.ts, case.ts, class-guard.ts}
│   └── template-registry.ts        Glint loose-mode registry (types only)
├── tests/                          QUnit (see TEST-PLAN.md)
│   ├── test-helper.ts              setupIonicEmber({ mode: 'md', animated: false }) once
│   ├── helpers/{overlay.ts, wait-for-ion.ts}
│   ├── unit/ integration/ types/
└── demo-app/                       kitchen sink used by tests and docs
```

`package.json` `exports`: `.` , `./components/*` (per-component deep import for tree shaking), `./modifiers/*`,
`./standalone`, `./test-support`, `./template-registry`. `sideEffects`: the component modules (they call
`defineCustomElement()` at module evaluation, like `IONIC/packages/react/src/components/components.ts`).

### 3.1 Public API (signatures)

```ts
// setup.ts
export function setupIonicEmber(config?: IonicConfig): void;      // adds html.ion-ce, calls initialize(config)
export function getConfig(): Config | null;                       // window.Ionic.config
export function isPlatform(platform: Platforms): boolean;         // isPlatform(window, platform)
export function getPlatforms(): string[];

// components (all are Glimmer components; Signature = { Element, Args, Blocks: { default: [] } })
export { IonApp, IonPage, IonIcon, IonNav, IonBackButton, IonTabs, IonTabBar, IonTabButton, IonRouterOutlet };
export { IonButton, IonCard, IonFabButton, IonItem, IonItemOption, IonRouterLink, IonBreadcrumb };   // + HrefArgs
export { IonModal, IonPopover, IonAlert, IonActionSheet, IonLoading, IonToast };
export * from './components/index.ts';                            // the 72 generated ones

// overlays
export function useIonModal<S>(context: object, component: ComponentLike<S>, args?: ArgsOrThunk<S>): UseIonModalResult;
export function useIonPopover<S>(context: object, component: ComponentLike<S>, args?: ArgsOrThunk<S>): UseIonPopoverResult;
export function useIonAlert(context: object): UseIonAlertResult;
export function useIonToast(context: object): UseIonToastResult;
export function useIonActionSheet(context: object): UseIonActionSheetResult;
export function useIonLoading(context: object): UseIonLoadingResult;
export { modalController, popoverController, alertController, actionSheetController, loadingController,
         toastController, menuController };

// lifecycle
export { onIonViewWillEnter, onIonViewDidEnter, onIonViewWillLeave, onIonViewDidLeave };   // modifiers

// navigation contract (implemented by ionic-ember-router)
export { getNavContext, setNavContext, type NavContextState, type IonRouterApi, useIonRouter };
export type { RouteInfo, RouterDirection, RouteAction, RouterOptions, HrefArgs };

// hooks without a React/Vue-specific shape
export function useBackButton(context: object, priority: number, handler: BackButtonHandler): { unregister(): void };
export function useKeyboard(context: object): { readonly isOpen: boolean; readonly keyboardHeight: number; unregister(): void };

// animation
export { ionAnimation };                                           // modifier, see 3.3; core's createAnimation is re-exported as is

// utils
export { generateId, createDebugLogger, type DebugLogger };
export * from './core-reexports.ts';                               // same list as IONIC/packages/react/src/components/index.ts

// ionic-ember/standalone
export function createIonicOwner(options?: IonicOwnerOptions): IonicOwner;
export function mountIonic<S>(component: ComponentLike<S>, options: MountOptions<S>): MountResult;
```

Types used above:

```ts
type ArgsOrThunk<S> = ArgsOf<S> | (() => ArgsOf<S>);
interface HookOverlayOptions {                       // same as React
  onDidDismiss?(e: CustomEvent<OverlayEventDetail>): void;
  onDidPresent?(e: CustomEvent<OverlayEventDetail>): void;
  onWillDismiss?(e: CustomEvent<OverlayEventDetail>): void;
  onWillPresent?(e: CustomEvent<OverlayEventDetail>): void;
}
interface UseIonModalResult {
  present(options?: Omit<ModalOptions, 'component' | 'componentProps'> & HookOverlayOptions): Promise<void>;
  dismiss(data?: unknown, role?: string): Promise<void>;
  readonly isOpen: boolean;                          // tracked
}
// UseIonPopoverResult: same shape with PopoverOptions.
interface UseIonAlertResult {
  present(message: string, buttons?: AlertButton[]): Promise<void>;
  present(options: AlertOptions & HookOverlayOptions): Promise<void>;
  dismiss(): Promise<void>;
}
// Toast: present(message, duration?) | present(options). ActionSheet: present(buttons, header?) | present(options).
// Loading: present(message?, duration?, spinner?) | present(options). Same overloads as the React hooks.
```

Differences from React, on purpose:

- The result is an object, not a tuple. `const modal = useIonModal(this, Details, () => ({ item: this.item }))`.
- `context` is any destroyable (a component, a service, the result of `mountIonic`). The owner used to render the
  overlay content is `getOwner(context)`; when the context has none, a shared standalone owner is used. When the
  context is destroyed, an open overlay is dismissed and its render result destroyed
  (`registerDestructor(context, ...)`).
- `present()` returns a promise in all six (React's modal and popover `present` return `void`).

### 3.2 Hand-written components

| Component | Template (shape) | Notes |
| --- | --- | --- |
| `IonApp` | `<ion-app {{ionBind this}} ...attributes>{{yield}}</ion-app>` | No overlay manager: overlay content is rendered with `renderComponent` into its own host. |
| `IonPage` | `<div class="ion-page" {{registerPage this.args}} ...attributes>{{yield}}</div>` | Args: `@onIonViewWillEnter`, `@onIonViewDidEnter`, `@onIonViewWillLeave`, `@onIonViewDidLeave` (optional). Adds `ion-page-invisible` before first paint when the nav context says it is inside a routed outlet (`IONIC/packages/react/src/routing/PageManager.tsx`). Without a router it is a plain `div.ion-page`. |
| `IonIcon` | `<ion-icon {{ionBind this.resolved}} ...attributes />` | `@icon`, `@ios`, `@md`, `@mode`, `@color`, `@flipRtl`, `@lazy`, `@size`, `@src`. Picks `ios`/`md` by `@mode` or `getConfig().get('mode')`, same rule as `IONIC/packages/react/src/components/IonIcon.tsx`. `@name` logs the same warning as React: icons are imported from `ionicons/icons`. Defines the element from `ionicons/components/ion-icon.js`. |
| `IonNav` | `<ion-nav {{ionBind this.withDelegate}} ...attributes />` | `@root` and components passed to `push`/`setRoot`/`ion-nav-link` may be Glimmer components. Sets `delegate = EmberDelegate(owner)`. Yields nothing: views are rendered by the delegate. |
| `IonBackButton` | `<ion-back-button {{on "click" this.onClick}} {{ionBind this}} ...attributes>{{yield}}</ion-back-button>` | Click: inside `ion-nav` do nothing; else `navContext.goBack(@defaultHref ?? config.backButtonDefaultHref, @routerAnimation)` when a router is present, else `location.href = defaultHref` (`IONIC/.../navigation/IonBackButton.tsx`, `IONIC/packages/vue/src/components/IonBackButton.ts`). |
| `IonTabs` | routed: `<div class="ion-page" {{registerPage}}><ion-tabs ...attributes>{{yield this.context}}</ion-tabs></div>`; unrouted: `<ion-tabs ...>` | Decides routed vs unrouted after first render by looking for an `ion-router-outlet` or `ion-tab` child (React inspects children; Glimmer cannot). Throws the same two errors as React when neither or both are present. Yields `{ activeTab, selectTab(tab): boolean, hasRouterOutlet }` (= `IonTabsContext`). Args `@onIonTabsWillChange`, `@onIonTabsDidChange`. |
| `IonTabBar` | `<ion-tab-bar selectedTab={{...}} {{this.setup}} ...attributes>{{yield}}</ion-tab-bar>` | Keeps `tabs: Map<tab, {originalHref, currentHref, originalRouteOptions, currentRouteOptions}>` like `IonTabBarUnwrapped`. Discovers buttons from the DOM (`ion-tab-button` children, MutationObserver for dynamic tabs) and listens for the bubbling `ionTabButtonClick`. Active tab = `matchesTab(pathname, originalHref)` (segment-boundary match, copied from `IonTabBar.tsx`). Calls `navContext.changeTab / resetTab / setCurrentTab`. Works without `IonTabs` (standalone tab bar). |
| `IonTabButton` | `<ion-tab-button {{ionBind this}} ...attributes>{{yield}}</ion-tab-button>` | Args `@tab`, `@href`, `@routerOptions`, `@onClick`. `@onClick` receives the `ionTabButtonClick` CustomEvent, as in React. |
| `IonRouterOutlet` (this package) | `<ion-router-outlet {{ionBind this}} ...attributes>{{yield}}</ion-router-outlet>` | Plain proxy for use without the router package. The routed outlet is `IonRouterOutlet` from `ionic-ember-router`. |
| routing components | `<ion-button href={{this.href}} {{on "click" this.onClick}} {{ionBind this}} ...attributes>{{yield}}</ion-button>` | Section 5.2. |
| overlays | Section 6. | |

### 3.3 `CreateAnimation`

React's `CreateAnimation` is a wrapper component that animates its children. In Ember this is a modifier,
`ionAnimation` (the name `createAnimation` stays core's function):

```gts
<div {{ionAnimation duration=300 fromTo=(hash property="opacity" fromValue="0" toValue="1") play=this.play}} />
```

Named args mirror `CreateAnimationProps` (`IONIC/packages/react/src/components/CreateAnimation.tsx`): `delay`,
`direction`, `duration`, `easing`, `fill`, `iterations`, `id`, `afterAddRead`, `afterAddWrite`, `afterClearStyles`,
`afterStyles`, `afterAddClass`, `afterRemoveClass`, `beforeAddRead`, `beforeAddWrite`, `beforeClearStyles`,
`beforeStyles`, `beforeAddClass`, `beforeRemoveClass`, `onFinish`, `keyframes`, `from`, `to`, `fromTo`, `play`,
`pause`, `stop`, `destroy`, `progressStart`, `progressStep`, `progressEnd`, plus `register?: (animation) => void`
(replaces `ref.animation`). Core's `createAnimation` function is re-exported unchanged.

## 4. Args, properties, attributes, events

### 4.1 The rule

- `@camelCaseArg` on a wrapper → assigned as a **property** on the element (`el[name] = value`).
- `...attributes` → **HTML attributes** on the element: `class`, `id`, `slot`, `style`, `aria-*`, `data-*`, and
  modifiers such as `{{on}}`.
- `@onIonSomething` → `addEventListener('ionSomething', fn)`. `@onDidDismiss` → `didDismiss`. The event name is the
  arg name without `on`, first letter lower-cased (same rule as `attachProps` in
  `IONIC/packages/react/src/components/react-component-lib/utils/attachProps.ts`).

React writes primitives as attributes during render and then all props as properties in `componentDidMount`.
Ember has no server render to hydrate here, so properties are enough, and Stencil reflects the props it declares
`reflect: true`.

Why not write `<ion-input labelPlacement={{@labelPlacement}}>` in the generated template: a binding for an arg the
caller did not pass would assign `undefined` and erase the component's default (`animated`, `swipeGesture`, ...).
The modifier only touches args that were passed.

### 4.2 `ionBind` modifier (`src/modifiers/ion-bind.ts`)

```ts
// Used only by wrappers. Positional: the component's args proxy (or a plain object).
// Named: { events?: readonly string[]; model?: ModelBinding; skip?: readonly string[] }
export default function ionBind(el: HTMLElement, [args]: [Record<string, unknown>], named: IonBindOptions): () => void;
interface ModelBinding { prop: 'value' | 'checked'; event: 'ionChange' | 'ionInput' }
```

Behavior, on install and on every tracked change of any arg:

1. For each own key `k` of `args` (Glimmer's args proxy supports `Object.keys`):
   - `k` starts with `on` + upper-case letter → event (step 2).
   - `k === 'class'` → class handling (4.3). `k` in `named.skip` → ignored (wrapper handles it).
   - otherwise, if the value differs from the last value written: `el[k] = value`. If the new value is `undefined`
     or `null` and `k in HTMLElement.prototype` (a native reflected property such as `id`, `title`, `accessKey`),
     also `removeAttribute(k)` and `removeAttribute(dashCase(k))`, so the element never shows `id="undefined"`
     (React: `isNativeElementProperty` in `attachProps.ts`).
2. Events: one stable listener per event name, stored in a `WeakMap<Element, Map<string, {current: Function}>>`;
   changing the handler swaps `current` without re-adding the listener (React: `syncEvent`).
3. Keys present last time and absent now: properties are left as they are (matches React, which never unsets);
   event handlers are set to no-op.
4. Model binding, when `named.model` is set and `args.onUpdate` is a function: listen for `model.event`; when
   `event.target === el`, call `args.onUpdate(event.detail[model.prop], event)`. The `target` check stops events
   that bubble from children (an `ion-select` inside an `ion-item`, a radio inside a radio group).
5. Teardown: remove listeners.

Booleans: `@disabled={{false}}` assigns the property `false`. No attribute is written by us, so the React problem
of `disabled="false"` (`IONIC/packages/react/src/components/__tests__/createRoutingComponent.spec.tsx`) cannot occur
through args. It can occur through `...attributes` (`disabled={{false}}` in Glimmer removes the attribute, which is
the correct result). Tests cover both.

### 4.3 Classes

Stencil adds host classes (`md`, `ion-color`, `button-solid`, `hydrated`, ...) with `classList`. A dynamic
`class={{...}}` from the caller is an attribute update that replaces the whole `class` attribute (U2).

- Static `class="a b"` is written before hydration and is safe.
- `ionBind` installs a **class guard** on the element (`src/utils/class-guard.ts`): it overrides `setAttribute` and
  `removeAttribute` on that element instance for the name `class` only, and merges: classes the caller owned before
  and dropped are removed, classes the caller adds are added, every other class is kept. This is the algorithm of
  `getClassName` in `attachProps.ts`, applied at the attribute boundary.
- `@class` is also accepted as an arg and goes through the same merge. It is the documented fallback if U2/the guard
  turn out to behave differently; `IonPage` uses the same merge for its user classes so `can-go-back` and
  `ion-page-invisible` survive (`PageManager.updateUserClasses`).

### 4.4 Element access and methods

No `ref`. Use a modifier: `<IonContent {{this.setContent}} />` where `setContent = modifier((el: HTMLIonContentElement) => ...)`,
or any ref addon. `Signature.Element` is the `HTMLIon*Element` type, so `el.scrollToTop()` type checks.

### 4.5 Forms and two-way binding

Ember convention: value down, event up.

```gts
<IonInput @value={{this.name}} {{on "ionInput" this.setNameFromEvent}} />
<IonInput @value={{this.name}} @onUpdate={{this.setName}} />          {{! setName(value: string) }}
<IonToggle @checked={{this.on}} @onUpdate={{fn (mut this.on)}} />
```

`@onUpdate` is generated only for the components in Vue's `componentModels`
(`IONIC/core/stencil.config.ts`, `vueOutputTarget`):

| Tags | prop | event |
| --- | --- | --- |
| `ion-checkbox`, `ion-toggle` | `checked` | `ionChange` |
| `ion-datetime`, `ion-radio-group`, `ion-radio`, `ion-segment`, `ion-segment-button`, `ion-select`, `ion-accordion-group` | `value` | `ionChange` |
| `ion-input`, `ion-input-otp`, `ion-searchbar`, `ion-textarea`, `ion-range` | `value` | `ionInput` |

Form participation (`name`, validity, reset) is core's; the wrappers add nothing. Classes such as `ion-invalid` and
`ion-touched` are the app's (or a form library's) to set, via `class=`.

### 4.6 Glint

Each wrapper exports a `Signature`. `src/template-registry.ts` maps `IonButton: typeof IonButton` etc. for
loose-mode consumers. Arg types come from `Components.IonX` in `@ionic/core/components` (all optional), event arg
types from the generator (`@onIonChange?: (e: IonInputCustomEvent<InputChangeEventDetail>) => void`).

## 5. Navigation contract (NavContext equivalent)

React passes `NavContext` and `IonRouterContext` through React context. Glimmer has no context. `ionic-ember` keeps a
registry keyed by owner, and `ionic-ember-router` fills it.

### 5.1 `src/nav/nav-context.ts`

```ts
export interface NavContextState {
  hasIonicRouter(): boolean;
  readonly routeInfo: RouteInfo | undefined;                    // tracked in the router implementation
  navigate(to: string, direction?: RouterDirection | 'none', action?: RouteAction,
           animation?: AnimationBuilder, options?: RouterOptions, tab?: string): void;
  goBack(defaultHref?: string | RouteInfo, animation?: AnimationBuilder): void;
  setCurrentTab(tab: string, routeInfo: RouteInfo): void;
  changeTab(tab: string, path: string, routeOptions?: unknown): void;
  resetTab(tab: string, originalHref: string, originalRouteOptions?: unknown): void;
  resolveHref(target: RouteTarget): string;                     // Ember addition: route name + models + query → URL
  registerIonPage(page: HTMLElement): PageRegistration | null;  // replaces StackContext.registerIonPage
  isInOutlet(page: HTMLElement): boolean;
  readonly router: IonRouterApi | null;                         // replaces IonRouterContext
}
export interface RouteTarget { route: string; models?: unknown[]; query?: Record<string, unknown> }
export interface PageRegistration { unregister(): void }

export function setNavContext(owner: object | null, ctx: NavContextState): void;
export function getNavContext(context: object | null): NavContextState;   // getOwner(context) → registry → default
export function useIonRouter(context: object): IonRouterApi;              // throws without a router, like React
```

The default context equals React's default (`IONIC/packages/react/src/contexts/NavContext.ts`): `hasIonicRouter()` is
`false`, `navigate`/`changeTab`/`resetTab` set `window.location.pathname`, `goBack` uses `history.back()` or assigns
the given path, `registerIonPage` returns `null`.

`getNavContext(context)` falls back to a context registered with `owner === null` (one per page), which is how a
standalone mount gets one if somebody writes a URL-less router later.

### 5.2 Routing components (`IonButton`, `IonCard`, `IonFabButton`, `IonItem`, `IonItemOption`, `IonRouterLink`, `IonBreadcrumb`)

Extra args (`HrefArgs`), on top of the element's own props:

```ts
interface HrefArgs {
  routerLink?: string;                 // URL, 1:1 with React
  routerDirection?: RouterDirection;   // 'forward' | 'back' | 'root' | 'none'
  routerOptions?: RouterOptions;       // { as?, unmount? }
  routerAnimation?: AnimationBuilder;
  route?: string;                      // Ember addition: route name
  model?: unknown; models?: unknown[]; query?: Record<string, unknown>;
}
```

Behavior (from `IONIC/packages/react/src/components/createRoutingComponent.tsx`):

- `href` = `@href` ?? `@routerLink` ?? (`@route` given → `navContext.resolveHref({route, models, query})`). A router
  target is shown through `navContext.formatHref` (Ember's location `formatURL`: `rootURL`, `#` on the hash
  location); navigation uses the unformatted app URL.
- Click handler runs after the caller's `{{on "click"}}` handlers; if `event.defaultPrevented`, or a modifier key is
  down (`metaKey`, `ctrlKey`, `shiftKey`), it does nothing. Otherwise `preventDefault()` and
  `navContext.navigate(href, @routerDirection, undefined, @routerAnimation, @routerOptions)`.
- No `@routerLink`/`@route`: no click handling at all.
- Without a router, the default context assigns `location.pathname` (same as React without `IonReactRouter`).

## 6. Overlays

### 6.1 `EmberDelegate` (`src/overlays/delegate.ts`)

```ts
export function EmberDelegate(owner?: object): FrameworkDelegate;
```

```
attachViewToDom(container, component, props = {}, cssClasses = []):
  host = document.createElement('div'); host.classList.add(...cssClasses); container.appendChild(host)
  args = toArgs(props)          // plain object; own enumerable getters are kept as getters (V6)
  result = renderComponent(component, { into: host, owner: owner ?? sharedStandaloneOwner(), args })
  results.set(host, result)     // WeakMap<HTMLElement, RenderResult>
  await renderSettled()
  return host
removeViewFromDom(_container, host):
  results.get(host)?.destroy(); host.remove()
```

- `component` may be a Glimmer component, a tag name string, or an `HTMLElement`. For the last two the delegate
  falls back to what core does without a delegate (create/append, assign props).
- `toArgs` copies property descriptors, so `{ get title() { return state.title } }` stays reactive. A function
  (`ArgsOrThunk`) is turned into an object with one getter per key of its first result; keys must be stable.
- Used by: `modalController`/`popoverController` wrappers (as in `IONIC/packages/vue/src/controllers.ts`),
  `useIonModal`/`useIonPopover`, `IonNav`.

### 6.2 `use*` functions

`useIonModal` / `useIonPopover` (`src/overlays/use-overlay.ts`), following `IONIC/packages/react/src/hooks/useOverlay.ts`:

```
present(options):
  if (overlay) return
  { onDidDismiss, onWillDismiss, onDidPresent, onWillPresent, ...rest } = options
  overlay = await controller.create({ ...rest, component, componentProps: args, delegate: EmberDelegate(owner) })
  listen: ion{Modal|Popover}DidDismiss → onDidDismiss?.(e); overlay = undefined; isOpen = false
          ...DidPresent / WillDismiss / WillPresent → callbacks
  isOpen = true; await overlay.present()
dismiss(data, role): await overlay?.dismiss(data, role); overlay = undefined
```

The four controller-only ones follow `IONIC/packages/react/src/hooks/useController.ts` and keep React's argument
overloads (string message, buttons array, ...).

### 6.3 Inline overlay components

Shared base `InlineOverlay` (`src/components/overlays/inline-overlay.ts`), one template per tag:

```gts
<div class="ion-ember-overlay-anchor" style="display: contents">
  <ion-modal {{this.setup}} {{ionBind this.args skip=this.skipped}} ...attributes>
    {{#if this.renderContents}}
      <div class="ion-delegate-host ion-page">{{yield}}</div>
    {{/if}}
  </ion-modal>
</div>
```

- `ion-modal` gets `ion-delegate-host ion-page`; the other five get `ion-delegate-host` only (React:
  `hasDelegateHost`). Alert, action sheet, loading and toast normally have no block.
- `renderContents` = `this.isOpen || @keepContentsMounted`. `isOpen` (tracked) becomes `true` on `ionMount` and on
  `willPresent`, `false` on `didDismiss` (React: `handleIonMount`, `handleWillPresent`, `handleDidDismiss`).
- Core's `CoreDelegate` moves the overlay element under `ion-app` (or `body`) while presented and puts it back
  after (V3). The anchor `div` exists so that Glimmer's bounds for this component are a node that never moves:
  destroying the component removes the anchor, not a node that is somewhere else.
- `setup` modifier teardown (component destroyed): if the overlay element is connected and its parent is not the
  anchor (it is presented and relocated), call `el.dismiss()` without waiting, then `el.remove()`. This covers
  React's "removes an open, relocated overlay on unmount" cases.
- On `didDismiss`, if the content wrapper is not a child of the overlay element, re-append it before flipping
  `isOpen` (React does the same; otherwise Glimmer would clear nodes under the wrong parent).
- Nested overlays (an `IonPopover` inside an `IonModal`) need no special case: nothing is portaled by us.
- Event args on all six: `@onDidPresent`, `@onDidDismiss`, `@onWillPresent`, `@onWillDismiss`, and the long forms
  (`@onIonModalDidDismiss`, ...). `@isOpen`, `@trigger`, and every prop in `Components.IonModal` etc.
- An `IonPage` inside an inline overlay must not register with the routed outlet: `isInOutlet(page)` is
  `page.parentElement` is a routed `ion-router-outlet`, which is false inside an overlay (React needs
  `outsideOutletContext` for this; here the DOM answers it).

### 6.4 Rendering Glimmer components from core-driven UIs

Only modal, popover and nav take user components. `ion-select`'s popover/modal interfaces and `ion-datetime-button`
create their overlays inside core with core components, so they need nothing from us.

## 7. Generator (`scripts/generate-proxies.mjs`)

Input: `@ionic/docs/core.json` (V12), version-locked to `@ionic/core` in the root `package.json` (the script fails
when the two versions differ). Output is committed; CI runs the generator and fails on a diff.

`scripts/generator/config.mjs`:

```js
export const EXCLUDED = ['ion-router', 'ion-route', 'ion-route-redirect'];           // core's own router: not wrapped
export const HAND_WRITTEN = [
  'ion-app', 'ion-icon', 'ion-nav', 'ion-back-button', 'ion-tabs', 'ion-tab-bar', 'ion-tab-button',
  'ion-router-outlet', 'ion-router-link', 'ion-breadcrumb', 'ion-button', 'ion-card', 'ion-fab-button',
  'ion-item', 'ion-item-option', 'ion-modal', 'ion-popover', 'ion-alert', 'ion-action-sheet', 'ion-loading',
  'ion-toast',
];
export const MODELS = { /* table in 4.5 */ };
```

The generated set must equal the 72 exports of `IONIC/packages/react/src/components/components.ts` plus `IonNav`
moved to hand-written (React generates `IonNav` and then overrides it; we skip generating it). The script prints
the list and asserts the count, so a new core component is noticed.

Per tag it emits `src/components/generated/ion-<name>.gts`:

```gts
// GENERATED by scripts/generate-proxies.mjs from @ionic/docs@9.0.15. Do not edit.
import Component from '@glimmer/component';
import type { Components, InputCustomEvent, InputChangeEventDetail, InputInputEventDetail } from '@ionic/core/components';
import { defineCustomElement } from '@ionic/core/components/ion-input.js';
import ionBind from '../../modifiers/ion-bind.ts';

defineCustomElement();

export interface IonInputSignature {
  Element: HTMLIonInputElement;
  Args: Partial<Components.IonInput> & {
    onIonInput?: (event: InputCustomEvent<InputInputEventDetail>) => void;
    onIonChange?: (event: InputCustomEvent<InputChangeEventDetail>) => void;
    onIonBlur?: (event: InputCustomEvent<FocusEvent>) => void;
    onIonFocus?: (event: InputCustomEvent<FocusEvent>) => void;
    onUpdate?: (value: Components.IonInput['value'], event: CustomEvent) => void;
    class?: string;
  };
  Blocks: { default: [] };
}
const MODEL = { prop: 'value', event: 'ionInput' } as const;

export default class IonInput extends Component<IonInputSignature> {
  <template><ion-input {{ionBind this.args model=MODEL}} ...attributes>{{yield}}</ion-input></template>
}
```

Also emitted: `src/components/index.ts` (named re-exports) and the `template-registry.ts` entries. Event detail
types come from `events[].complexType`; a type that is not exported from `@ionic/core/components` falls back to
`CustomEvent<unknown>` with a warning in the generator output.

Hand-written components use the same `ionBind` and take their `Args` from `Components.IonX`, so a prop added in a
core minor reaches them without a code change (the modifier forwards unknown keys).

## 8. Standalone mode (no Ember application)

Use cases: a plain page, an Astro island, a micro-frontend. Entry: `ionic-ember/standalone`.

### 8.1 API

```ts
interface IonicOwnerOptions {
  services?: Record<string, object | (new (owner: IonicOwner) => object)>;   // 'session' → instance or class
}
interface IonicOwner {
  lookup(fullName: string): unknown;            // 'service:session'
  register(fullName: string, value: object | Function, options?: { instantiate?: boolean }): void;
  factoryFor(fullName: string): { class: unknown; create(props?: object): unknown } | undefined;
  hasRegistration(fullName: string): boolean;
  destroy(): void;
}
export function createIonicOwner(options?: IonicOwnerOptions): IonicOwner;

interface MountOptions<S> { into: Element; args?: ArgsOf<S>; owner?: object; config?: IonicConfig }
interface MountResult { owner: object; destroy(): void }
export function mountIonic<S>(component: ComponentLike<S>, options: MountOptions<S>): MountResult;
```

`mountIonic` = `setupIonicEmber(config)` once per page (skipped when `window.Ionic.config` exists) + `renderComponent`.
`destroy()` destroys the render result and, when `mountIonic` created the owner, the owner.

### 8.2 Owner decision

A **minimal owner**, not "no owner".

- `renderComponent` accepts `owner = {}` (V5), so rendering works with nothing. But `@service` calls
  `getOwner(this).lookup('service:x')`, and overlay content, nav pages and the mounted tree should share services.
- `createIonicOwner` is about 60 lines: a `Map` of registrations, lazy singleton instantiation with `setOwner`, and
  `destroy()` that destroys instantiated services (`associateDestroyableChild`). It is not an `ApplicationInstance`:
  no resolver, no initializers, no `-environment:main`.
- Several mounts on one page share an owner when the caller passes the same one; otherwise each mount gets its own.
  `EmberDelegate()` without an owner uses one lazily created shared owner per page.

### 8.3 What works

All wrappers, `ionBind`, icons, inline overlays, `use*` overlay functions, controllers, `IonNav` with Glimmer pages,
`IonTabs` with `IonTab` (core switches tabs itself), lifecycle modifiers inside `IonNav` pages (core fires the
`ionView*` events on nav pages), `useBackButton`, `useKeyboard`, `ionAnimation`.

### 8.4 What degrades

| Feature | Standalone behavior |
| --- | --- |
| `IonRouterOutlet` stack, routed `IonTabs`, `useIonRouter` | Not available. `useIonRouter` throws the same error as React without a router. |
| `@routerLink` | Full page navigation (`location.pathname = ...`), as React without a router. `@route` throws (no route names). |
| `IonBackButton` | Inside `IonNav`: core pops. Elsewhere: `location.href = defaultHref`. |
| Loose-mode components, resolver lookups, `{{component "name"}}` | Not supported (strict renderer). |
| Engines, FastBoot | Not supported. |
| Ember Inspector | Sees the render tree only if the page loads the inspector's standalone hooks; not a goal. |
| Test waiters (`settled()`) | `@ember/test-helpers` is not present; use `renderSettled()` from `@ember/renderer`. |

### 8.5 Standalone router: none in v1

React ships `IonReactMemoryRouter` and `IonReactHashRouter` because React Router has memory and hash routers to
wrap. Ember's router needs an application instance, so there is nothing to wrap. Standalone stack navigation is
`IonNav` (URL-less by design in Ionic 9, V4):

```gts
<IonNav @root={{HomePage}} @rootParams={{hash user=this.user}} {{this.setNav}} />
// this.nav.push(DetailPage, { get item() { return selected.item } })
```

A URL-synced standalone stack (hash only) is possible later on top of the router package's `ViewStacks` and
`LocationHistory`, which are plain classes with no Ember router dependency (9.2). It is out of scope for v1 and is
listed in PARITY.md as "not planned".

`standalone-harness/` is a Vite page that mounts: a kitchen-sink of components, an `IonNav` flow of three pages,
one modal via `useIonModal`, two mounts sharing one owner. Playwright specs run against `vite preview`.

## 9. `packages/ionic-ember-router`

### 9.1 Decision

- **Strategy B is primary**: Ember 7.4+ stable, `RouterService` events + our own stack + direct invocation of route
  templates. It also runs unchanged on 7.5 beta, because it does not touch the outlet machinery that changed.
- **Strategy A is a second route source**, experimental, for Ember ≥ 7.5: a route manager that hands the stack the
  invokable, context and controller through the manager contract instead of container lookups. It shares every
  other module with B. It ships under `ionic-ember-router/route-manager`, is not imported by the main entry, and is
  tested only in the 7.5 CI job (allowed to fail while 7.5 is beta).
- B is dropped only when the minimum supported Ember has a stable Route Manager **and** the gaps in
  ROUTER-REQUIREMENTS.md that B works around are closed there. Until then A stays optional.

Why A is not primary: (1) not in a stable release; (2) RFC 1169 says it is not for app developers; (3) as shipped in
7.5.0-beta.4 it does not remove the hard limits: one bucket per route name per owner and one child per outlet
level (V8). Keep-alive and "same route twice" need our own stack in both strategies.

Rejected alternative for B: capturing outlet state with `{{-get-dynamic-var "outletState"}}` and re-rendering frozen
states with `{{#-with-dynamic-vars}}` (the liquid-fire technique). Both keywords still exist in 7.4 and 7.5, and the
7.4 state tree is freezable (V7). In 7.5 the dynamic variable holds an outlet *provider* cached per bucket whose
context is live (V8), so two entries of one route cannot be frozen separately. A design that breaks on the next
minor is not worth it.

### 9.2 Files

```
packages/ionic-ember-router/
├── package.json            peer: ionic-ember workspace:^, ember-source >=7.4, @ionic/core ^9
├── src/
│   ├── index.ts            IonRouterOutlet, IonRouterService type, useIonRouter, setupIonicRouter, types
│   ├── services/ion-router.ts          IonRouterService: orchestration, registers NavContext
│   ├── components/ion-router-outlet.gts
│   ├── core/                            no Ember imports except @glimmer/tracking
│   │   ├── location-history.ts          port of IONIC/packages/vue-router/src/locationHistory.ts
│   │   ├── view-stacks.ts               port of IONIC/packages/vue-router/src/viewStacks.ts (+ keys, 9.4)
│   │   ├── view-item.ts
│   │   ├── route-info.ts                RouteInfo, RouteParams, NavigationInformation
│   │   ├── history-change.ts            handleHistoryChange, pure function (port of vue-router/src/router.ts)
│   │   └── transition.ts                commit wrapper, lifecycle firing, class helpers
│   ├── history/
│   │   ├── adapter.ts                   HistoryAdapter interface
│   │   ├── browser.ts                   history / hash locations: position stored in history.state
│   │   └── memory.ts                    'none' location and tests
│   ├── sources/
│   │   ├── source.ts                    RouteSource interface
│   │   └── lookup.ts                    strategy B
│   ├── route-manager/                   strategy A, separate entry point
│   │   ├── index.ts                     IonRoute, installIonRouteManager, ManagerRouteSource
│   │   └── manager.ts                   IonRouteManager, reportsFor
│   ├── private/ember.ts                 the only module that touches private Ember API (9.11)
│   ├── private/route-manager.ts         ...except the 7.5-only ones strategy A needs (macro-guarded)
│   └── test-support/index.ts            browserBack, browserForward, swipeBack, lifecycleLog, visibleIonPage
├── tests/                               QUnit acceptance + unit (TEST-PLAN.md)
└── demo-app/                            port of IONIC/packages/react-router/test/base pages; used by e2e/
```

`package.json` `exports`: `.`, `./route-manager`, `./test-support`.

### 9.3 Public API

```ts
// index.ts
export class IonRouterOutlet extends Component<{
  Element: HTMLIonRouterOutletElement;
  Args: {
    swipeGesture?: boolean; animated?: boolean; animation?: AnimationBuilder; mode?: 'ios' | 'md';
    ionPage?: boolean;          // outlet is itself the page (React's ionPage prop)
    parentRoute?: string;       // override for depth detection (9.5)
    id?: string;
  };
}> {}

export interface IonRouterApi {                      // = UseIonRouterResult (React) ∪ Vue's additions
  readonly routeInfo: RouteInfo;                     // tracked
  push(to: string | RouteTarget, direction?: RouterDirection, action?: RouteAction,
       options?: RouterOptions, animation?: AnimationBuilder): void;
  replace(to: string | RouteTarget, animation?: AnimationBuilder): void;          // Vue
  navigate(to: string | RouteTarget, direction?: RouterDirection, action?: RouteAction,
           animation?: AnimationBuilder): void;                                    // Vue
  goBack(animation?: AnimationBuilder): void;
  back(animation?: AnimationBuilder): void;          // alias (React: deprecated; Vue: current)
  forward(animation?: AnimationBuilder): void;       // Vue
  navigateRoot(to: string | RouteTarget, animation?: AnimationBuilder): void;
  canGoBack(deep?: number): boolean;
  nativeBack(): void;
}
export function setupIonicRouter(owner: Owner, options?: { source?: RouteSource; history?: HistoryAdapter }): void;
```

Ember usage:

```ts
import { service } from '@ember/service';
import type { IonRouterService } from 'ionic-ember-router';
class X extends Component { @service declare ionRouter: IonRouterService; }      // idiomatic
const router = useIonRouter(this);                                               // parity, from ionic-ember
```

The service is registered as `service:ion-router` by `setupIonicRouter(owner)`, which the app calls from an instance
initializer (`app/instance-initializers/ionic.ts`; the blueprint adds it). `<IonRouterOutlet>` calls it lazily too,
so a missing initializer only delays `routerLink` support until the first outlet renders.

Route definitions stay Ember's (`Router.map`). There is no `IonRoute` component and no `IonReactRouter` wrapper:
the Ember router is already application-wide.

Route templates rendered in an `IonRouterOutlet` must be components (`.gts`/`.gjs` route templates, the Ember 7
default). A loose `.hbs` route template is rejected with an assertion that names the route (B cannot wrap a
`TemplateFactory` without private API; A can, through `getInvokable`).

```gts
// app/templates/application.gts
<template><IonApp><IonRouterOutlet /></IonApp></template>

// app/templates/item.gts            (Router.map: this.route('item', { path: '/item/:id' }))
<template>
  <IonPage {{on "ionViewWillEnter" @controller.refresh}}>
    <IonHeader><IonToolbar>
      <IonButtons slot="start"><IonBackButton @defaultHref="/" /></IonButtons>
      <IonTitle>{{@model.title}}</IonTitle>
    </IonToolbar></IonHeader>
    <IonContent><IonButton @route="item" @model={{@model.nextId}}>Next</IonButton></IonContent>
  </IonPage>
</template>
```

### 9.4 Data model

```ts
interface RouteInfo {                 // union of React's and Vue's
  id: string; pathname: string; search: string; params?: Record<string, unknown>;
  routeAction?: RouteAction; routeDirection?: RouterDirection; routeAnimation?: AnimationBuilder;
  routeOptions?: unknown; lastPathname?: string; prevRouteLastPathname?: string; pushedByRoute?: string;
  tab?: string; position?: number; delta?: number;
  routeName: string;                  // Ember: leaf route name
}
interface ResolvedLevel {             // one per Ember RouteInfo in the active chain, root first
  name: string;                       // 'tabs.home.details'
  paramValues: Record<string, unknown>;
  pathname: string;                   // URL prefix this level matches, e.g. '/tabs/home'
  component: object;                  // invokable route template
  model: unknown; controller: unknown; owner: object;
}
class ViewItem {
  id: string; outletId: string;
  key: string;                        // 9.4.1
  level: ResolvedLevel;               // component / controller fixed at creation
  @tracked model: unknown;            // refreshed when this view is the entering view again
  @tracked mount: boolean;
  ionPageElement?: HTMLElement; ionRoute: boolean;
  routerAnimation?: AnimationBuilder; registerCallback?: () => void;
}
```

#### 9.4.1 View identity

`key = level.name + '|' + stableStringify(level.paramValues)` for the level's own dynamic segments, plus, for a
**leaf** level, nothing else. Consequences, matching Vue (`viewStacks.findViewItemByPath`: a route with a parameter
gets one view per pathname) and React ("should mount new view item instances of parameterized routes"):

- `/item/1` → `/item/2` creates a second `ViewItem` for route `item`. Both are mounted. `/item/1` keeps the model it
  was created with; Ember's route and controller for `item` are singletons and now belong to `/item/2`.
- A change of query params only does not create a view (React pushes a history entry and reuses the view;
  `search-params.cy.js`). `RouteInfo.search` changes, `LocationHistory` gets an entry, the view's `@model` updates
  if the route refreshed its model.
- A non-leaf level (a tabs layout, a nested-outlet parent) is one view per `name + params`, reused while children
  change.

### 9.5 `IonRouterOutlet` component (both strategies)

Template:

```gts
<ion-router-outlet {{this.setup}} {{ionBind this.outletProps}} ...attributes>
  {{#each this.views key="id" as |view|}}
    <template data-ion-view={{view.id}}></template>
    <view.level.component @model={{view.model}} @controller={{view.level.controller}} />
  {{/each}}
</ion-router-outlet>
```

- `this.views` = `viewStacks.getChildrenToRender(outletId)` (items with `mount === true`), tracked.
- The inert `<template data-ion-view>` marker before each view is how a page finds its `ViewItem`:
  `IonPage`'s `registerPage` modifier calls `navContext.registerIonPage(pageEl)`; the service walks
  `pageEl.previousElementSibling` back to the nearest marker, reads the id, and binds
  `view.ionPageElement = pageEl`. It also records `pageEl → view` in a `WeakMap`. Markers are not `.ion-page`, so
  core's `:scope > .ion-page` queries (`IONIC/core/src/utils/transition/ios.transition.ts:536`) still see pages as
  direct children of the outlet. A wrapper element per view was rejected for that reason.
- A page that is not a direct child of the outlet (no marker before it) is not registered; the service prints the
  same warning as Vue ("does not have the required IonPage component").
- **Depth**: which Ember route level this outlet renders. In `setup` (and lazily, on the first route change, so that
  modifier order does not matter, U3): walk up from the outlet element (itself included) to the first element
  that is a direct child of an outlet with a view marker before it; that view is the parent, and this outlet
  renders the children of its level. This finds the parent whether the view's root is an `IonPage` or not (a bare
  nested outlet, `IonTabs`, plain elements). A presented inline modal or popover sits under `ion-app`, so the walk
  continues from its anchor (`overlayAnchor` from `ionic-ember`; React gets this from context). No parent →
  children of `application`. `@parentRoute` overrides the lookup. `@ionPage={{true}}` makes the outlet element itself the page
  of the parent view (adds `ion-page`, registers itself; port of
  `IONIC/packages/react/src/routing/OutletPageManager.tsx`).
- `setup` also assigns `el.swipeHandler = { canStart, onStart, onEnd }` (9.7) and registers the outlet with the
  service; teardown calls `viewStacks.clear(outletId)`.
- On destroy of a `ViewItem`'s rendered component (it left `this.views`), nothing else is needed: `{{#each}}` removes
  the marker and the page.

### 9.6 Navigation flow

All state lives in `IonRouterService`. Ported from `IONIC/packages/vue-router/src/router.ts` (Vue's router is, like
Ember's, a central router with a route table; React's `StackManager` exists to cope with `<Routes>` being
components).

```
user intent                         staged params                    Ember call
IonButton @routerLink               {action: push, direction, animation}  router.transitionTo(url)
ionRouter.push(url,'root','replace') {action: replace, direction: root}   router.replaceWith(url)
IonBackButton / ionRouter.goBack()  {…prevInfo, action: pop, direction: back}  history.go(delta) | replaceWith(prev) | navigate(defaultHref)
tab button                          {action: push, direction: none, tab}  router.transitionTo(tab's currentHref)
browser back/forward, LinkTo, transitionTo from app code      (nothing staged)
```

1. `routeWillChange(transition)`: remember `transition`; if params are staged and unclaimed, claim them for this
   transition. If a transition is aborted and not replaced by a redirect within the same run loop, discard its
   claim (Vue: `discardStagedStateFor`).
2. `routeDidChange(transition)` (skip when `transition.isAborted` is true or `transition.to` is null):
   a. `nav = historyAdapter.read()` → `{ position, action: 'push' | 'replace' | 'pop', delta }` (9.8).
   b. `routeInfo = handleHistoryChange(location, staged ?? nav, locationHistory, …)` — the pure port. It computes
      `lastPathname`, `pushedByRoute`, `tab`, direction defaults (`push`→`forward`, browser `pop` → `back` when the
      target is the page that pushed the current one, else `none`), and updates `LocationHistory`.
   c. `levels = await source.resolve(transition.to)` (9.9 / 9.10).
   d. `this.routeInfo = routeInfo` (tracked); for each registered outlet, outermost first: `setupViewItem(outlet)`.
3. `setupViewItem(outlet)` (port of the function of that name in `IONIC/packages/vue/src/components/IonRouterOutlet.ts`):
   find the level this outlet renders (9.5). None → outlet is out of scope (React's `handleOutOfScopeOutlet`):
   once per out-of-scope period, fire will/did-leave on its visible views ("leaving with parent") and unmount all
   its views after `VIEW_UNMOUNT_DELAY_MS` (250 ms), unless it comes back in scope first. An `@ionPage` outlet whose
   parent outlet can swipe back keeps its views. (Vue keeps them; the React tests need them gone.) Otherwise find or create the `ViewItem` by key; set
   `view.model = level.model`; if `!view.mount` → `mount = true`, `registerCallback = handlePageTransition`
   (runs when its `IonPage` registers); else call `handlePageTransition` now. A view whose `IonPage` has not
   registered after `ION_PAGE_WAIT_TIMEOUT_MS` (300 ms, React's) is page-less: it becomes the active view, the
   other views' pages are hidden and other page-less views unmounted, since no transition can hide them.
4. `handlePageTransition(outlet)` — port of Vue's:
   - entering = view for `routeInfo`; leaving = view for `routeInfo.lastPathname` in this outlet (fallback
     `prevRouteLastPathname`). Same view → return. Entering visible and leaving hidden → return.
   - no entering page element → warning; return.
   - `enteringEl.classList.add('ion-page-invisible')`;
     `await outletEl.commit(enteringEl, leavingEl, { duration: direction is root/none/undefined && !animation ? 0 : undefined, direction, showGoBack: !!routeInfo.pushedByRoute, progressAnimation: false, animationBuilder })`.
     Core fires `ionViewWillEnter/DidEnter/WillLeave/DidLeave` on the two elements. When there is no leaving
     element, remove `ion-page-invisible` in a `requestAnimationFrame` and dispatch will/did-enter ourselves.
   - after commit: `leavingEl.classList.add('ion-page-hidden')`, `aria-hidden="true"`.
   - unmount rules: `replace` → leaving `mount = false`; `pop`/`back` (anything but `push`+`forward`, and
     direction not `none`) → leaving `mount = false` (except on `pop`, a leaf view without params stays mounted
     and hidden until the next push, React's `isViewItemPreservableOnPop`, so its state survives back/forward), and with linear navigation
     `viewStacks.unmountLeavingViews(outlet, entering, delta)`; `push`+`forward` with linear navigation →
     `mountIntermediaryViews`. Tab switches (`direction: none`) unmount nothing.
   - a commit that does not settle within 5 s is treated as done and the classes are forced (React:
     `StackManager.tsx`, `timeoutMs = 5000`).
5. `navigateRoot(url)`: `push(url, 'root', 'replace')`; `LocationHistory` is cleared and every view except the
   entering one is unmounted in every outlet.
6. Hardware back: `document.addEventListener('ionBackButton', e => e.detail.register(0, next => { nativeBack(); next(); }))`.
7. Leaving the page that contains presented overlays: before `commit`, dismiss overlays whose anchor is inside the
   leaving page (React: `dismissPresentedOverlays`; tests `overlays.cy.js`).

`IonPage` lifecycle args and the `onIonView*` modifiers listen on the page element; no extra plumbing is needed
because core dispatches the events there (`IONIC/core/src/utils/transition/index.ts`).

Loading and error substates: `intermediateTransitionTo` gives no `routeDidChange` (V11). The service also watches
`router.currentRouteName` (tracked) from a render-phase-safe effect (a `routeWillChange`-scheduled `next()` check)
and, when it changes without a `routeDidChange`, treats it as `{action: replace, direction: none}` into the
substate route's view. The following real `routeDidChange` replaces the substate view. Spike item in M9.

### 9.7 Swipe back

Port of `canStart` / `onStart` / `onEnd` in Vue's `IonRouterOutlet.ts`:

- `canStart()`: the outlet's stack has more than one item and a mounted view exists for
  `locationHistory.current().pushedByRoute`.
- `onStart()`: entering = that view, leaving = current view; `commit(enteringEl, leavingEl, { direction: 'back',
  showGoBack: canGoBack(2), progressAnimation: true, animationBuilder })`. Core drives the animation with the finger.
- `onEnd(shouldContinue)`: `true` → `skipTransition = true; handleNavigateBack()`; Ember then runs the real
  transition (model hooks may be async) and the next `handlePageTransition` skips the commit because the pages
  already swapped. `false` → re-hide the entering page (`ion-page-hidden`, `aria-hidden`).

The Ember-specific risk: between `onEnd(true)` and `routeDidChange`, Ember's URL and active route are still the old
ones. The service sets `isSwipeCommitting` and ignores `canStart` until the transition settles; if the Ember
transition aborts (a `routeWillChange` guard calls `abort()`), the service runs a reverse, non-animated commit to
show the leaving page again. See ROUTER-REQUIREMENTS.md R5.

#### 9.7.1 Navigations whose model hooks are pending

React and Vue show the next page as soon as the URL changes; Ember reports a navigation (`routeDidChange`) only
after every model hook resolved. One run loop after `routeWillChange`, if the transition is still running,
`#preview` starts the page transition itself, in the shallowest outlet whose view changes:

- **The target view is mounted** (back, browser back/forward, a page kept on pop): animate to it now, with the
  direction staged by our API or the pending traversal of the history adapter (`pendingTraversal()`), exactly like a
  completed swipe: `skipTransition` is set and `routeDidChange` only does the bookkeeping. Pages already show
  `@model` from their last visit; it updates when the hook resolves.
- **The target view is new** (push): render a loading template as a provisional view (`ViewItem.provisional`) and
  animate it in. The template is the loading substate Ember entered when it renders in that outlet
  (`currentRouteName`, R13), else the first of `<route>_loading`, `<route>-loading`, `<parent>.loading` (`loading`
  at the root) that has a template: Ember creates substate routes only when the resolver sets
  `moduleBasedResolver` (Ember's built-in resolver and ember-resolver do; ember-strict-application-resolver 0.1.1
  does not). Entering a substate fires a `routeWillChange` with `isIntermediate`; it is ignored, since the real
  transition is still pending. The loading tests run both ways. When Ember reports the navigation, the real page replaces the
  provisional one with a `duration: 0` commit and the provisional view is removed: it never is a stack entry.
- Replaces, root navigations and tab switches (direction `none`) are not previewed.

An aborted transition (Ember reports it as an aborted `routeDidChange` back to the current route) animates back to
the page that was left. A redirect that ends on another view undoes the swap and transitions normally.

**Known gap: error substates.** When a model rejects and Ember enters `<route>_error`, Ember reports `routeDidChange`
with `to` = the route that failed while `currentRouteName` is the error substate (see `repros/substates-strict-resolver`).
The router does not render the error template: the previous page stays on screen. Not yet handled.

### 9.8 History adapters

```ts
interface HistoryAdapter {
  read(transition: Transition): { position: number; action: RouteAction; delta?: number };
  go(delta: number): void;
  readonly canUseBrowserHistory: boolean;
}
```

- `BrowserHistoryAdapter` (Ember `history` and `hash` locations). Ember stores `{path, uuid}` and no index (V10). After
  every `routeDidChange` the adapter reads `history.state?.ionPosition`:
  - defined → a traversal: `action: 'pop'`, `delta = ionPosition - current`; positive delta is reported as
    `push`/`forward` like Vue (`info.type === 'pop' && info.delta >= 1 ? 'push'`).
  - undefined → a new entry. `replace` when the transition was a replace (`private/ember.ts: isReplace(transition)`
    reads `transition.urlMethod === 'replace'`, U6; staged params from our own API take precedence), else `push`.
    Then `history.replaceState({ ...history.state, ionPosition: n }, '')`, which keeps Ember's `path` and `uuid`.
  Positions survive reload (they are in `history.state`), which gives Vue's `initialHistoryPosition` behavior.
- `MemoryHistoryAdapter` (Ember `none` location, used by QUnit acceptance tests): keeps its own entry array and
  index; `go(delta)` calls `router.transitionTo(entry.url)` flagged as a traversal. `test-support` exposes
  `browserBack()` / `browserForward()` on top of it so React's "Browser Back" tests can run in QUnit.

### 9.9 Strategy B source: `sources/lookup.ts`

```ts
interface RouteSource { resolve(to: RouteInfoWithAttributes): Promise<ResolvedLevel[]> | ResolvedLevel[] }
```

For each `RouteInfo` from root to leaf (`to`, `to.parent`, ...; public API):

| Field | How | API status |
| --- | --- | --- |
| `name`, `paramNames`, `params` | `routeInfo.name`, `.paramNames`, `.params` | public |
| `model` | `routeInfo.attributes` (`RouteInfoWithAttributes`) | public |
| route instance | `owner.lookup('route:' + name)` | container key convention |
| `controller` | `route.controller` | public property |
| `component` | `owner.lookup('template:' + (route.templateName ?? name))`; must have a component manager | resolver convention; private-ish |
| `pathname` | `router.urlFor(name, ...ancestor and own param values)` without query | public |

`application` is level 0 and is never rendered by an outlet (Ember renders it; it contains the root outlet).
Engines: the route owner differs from the app owner; B does not support engine routes in v1 (assert).

### 9.10 Strategy A source: `route-manager/`

```ts
// ionic-ember-router/route-manager  (Ember >= 7.5)
export class IonRoute<Model = unknown> extends Route<Model> {}  // app routes extend this to opt in
export function installIonRouteManager(): boolean;              // setRouteManager(owner => new IonRouteManager(...), IonRoute); false on 7.4
export function isRouteManagerSupported(): boolean;
export class ManagerRouteSource extends LookupRouteSource {     // setupIonicRouter(owner, { source: new ManagerRouteSource(owner) })
  constructor(owner: Owner, urlFor?: (name: string, models: unknown[]) => string);
  reportFor(name: string): LevelReport | undefined;
}
```

`IonRouteManager` (`route-manager/manager.ts`) wraps a classic manager for the owner
(`private/route-manager.ts`: `getRouteManager(Route)(owner)`, private import behind `@embroider/macros`, V9) and
forwards every method to it, bound to the classic instance, with the classic bucket and capabilities unchanged. As
built in M14 (details and Ember line references in docs/ROUTE-MANAGER-SPIKE.md):

- `willEnter`: forwards, then starts `getInvokable` (one promise per bucket, shared with Ember's outlets).
- `didEnter`: forwards; records `{ name, component, hasTemplate, context: internalRouteInfo.context,
  controller: bucket.controller, owner: bucket.owner, wrapper }` per full route name and root owner
  (`reportsFor(owner)`). Updates (`enter: false`) and substates are recorded too.
- `exit`: forwards; forgets the level.
- `getRouteWrapper()`: forwarded. The wrapper is in the report: invoking it would give engine routes their owner
  (`hasSubOwner`); `IonRouterOutlet` does not do that yet.

`ManagerRouteSource extends LookupRouteSource` and overrides its per-level step: what the manager reported for
levels whose route extends `IonRoute`, `LookupRouteSource` for the others, so apps can migrate route by route. What A
adds over B today: hbs route templates, the owner of engine routes (reported, not yet used by the outlet), and no
`template:` lookup for the invokable (template *presence* is still a lookup). What it does not add: keyed instances, keep-alive, direction
(ROUTER-REQUIREMENTS.md). Later, the same manager is where `willExit`/`exit` could be deferred for views that stay
in the stack (R7); not in v1.

### 9.11 Private Ember API used (all in `src/private/ember.ts`, and `src/private/route-manager.ts` for A)

| Use | Strategy | API | Fallback |
| --- | --- | --- | --- |
| route template lookup | B | `owner.lookup('template:name')` | none; assertion with instructions |
| replace detection | B, A | `transition.urlMethod` | treat as push unless staged by our API |
| classic manager access | A | `@ember/-internals/routing/route-managers/registry` `getRouteManager` (in `src/private/route-manager.ts`, macro-guarded so the 7.4 build never imports it) | A unavailable: `installIonRouteManager()` returns `false` |
| context per RouteInfo | A | `state.internalRouteInfo.context` (classic interop arg) | lookup source for that level |
| template presence | A | `owner.lookup('template:' + (templateName \|\| routeName))` | none |

### 9.12 Known behavioral differences from React/Vue (router)

1. One controller and one route object per route name: two stacked views of `item` share `@controller` (and its
   query params). Pages should read `@model`, not controller state, for per-view data.
2. Ember runs `deactivate`/`resetController` when a route leaves the active hierarchy even though its view stays
   mounted in the stack, and runs `model()` again on back. The kept view keeps its component state; `@model` updates.
3. A new view renders after its route's model hooks resolve (Ember semantics). The page transition does not wait
   for them (9.7.1): back to a mounted view animates at once, and a push shows the route's loading template as the
   entering page. Without a loading template, a push still waits for the model.
4. Route tables are static: React's "dynamic routes" tests do not apply.
5. A relative `routerLink` (`page-a`, `../list`) resolves as React Router 6's `<Link>` does, against the URLs matched
   by the route it is rendered in (the view whose DOM holds the element) and its parents; a leading `..` goes up a
   route level. Index and `path: ''` routes add no level. A `*path` route counts its whole matched URL, as React
   Router does with `v7_relativeSplatPath`. A link outside any view resolves from `/`, and its `href` is set once the
   element is in the DOM.
6. Ember Inspector's route/outlet tree does not show views rendered by `IonRouterOutlet` as outlets.

## 10. Tooling and versions

| Tool | Version | Note |
| --- | --- | --- |
| Node | 22 (`.nvmrc`: `22`; verified 22.23.5 locally) | `ember-source` 7.5 needs ≥ 20.19 |
| pnpm | 10.x (`packageManager: pnpm@10.28.0`) | fixed decision |
| ember-cli / blueprint | `ember-cli@7.4.0`, `@ember/addon-blueprint` (0.22.0 on npm today) | generates Babel 8, Vite 8, TS 6, eslint 10 per the spike; keep what it generates |
| ember-source | dev: `~7.4.2`; CI matrix adds `7.5.0-beta.4` (`beta` dist-tag) | peer `>=7.4.0` |
| @ionic/core, @ionic/docs | `9.0.15` exact in dev; peer `^9.0.0` | generator asserts both match |
| ionicons | `^8.1.1` | same as core's dependency |
| @glimmer/component | `^2.2.1` | |
| @ember/test-helpers, ember-qunit | `^5.8.1`, `^9.2.1` | |
| (resolver) | Ember's built-in `StrictResolver` (`Application` + `modules`, ember-source ≥ 7.2) | test and demo apps; no resolver package |
| @playwright/test | `^1.65` with `executablePath` → `/opt/pw-browsers/chromium-1243/chrome-linux64/chrome` | no browser download |
| TypeScript | what the blueprint pins (6.x) | `@ionic/react` needs ≥ 5.4 for `NoInfer`; we use `NoInfer` in `useIonModal` |

Headless test command per package: `CI=true pnpm test` with `PATH` including
`/opt/pw-browsers/chromium-1243/chrome-linux64` (testem launches `chrome`).

`tests/test-helper.ts` in both packages calls `setupIonicEmber({ mode: 'md', animated: false })` once. Tests that
need iOS mode or animations set `mode="ios"`/`animated` per element or run in Playwright.

## 11. Test strategy (summary; details in TEST-PLAN.md)

- Tier Q: QUnit rendering/unit tests in `packages/ionic-ember/tests`.
- Tier A: QUnit acceptance tests in `packages/ionic-ember-router/tests` with the memory history adapter.
- Tier E: Playwright in `e2e/` against the router `demo-app` (real history, swipe, animations).
- Tier S: Playwright in `standalone-harness/tests`.

## 12. Implementation plan

Each milestone ends with: `pnpm lint` and `CI=true pnpm test` green in the touched packages, and the listed criteria.

| # | Milestone | Acceptance criteria |
| --- | --- | --- |
| M0 | Workspace: root files, two addons from the blueprint, CI workflow, `docs/`. | `pnpm install && pnpm -r build && CI=true pnpm -r test` pass with the blueprint's sample tests, headless. |
| M1 | `setupIonicEmber`, `ionBind`, class guard, one hand-made `IonButton` (no routing) and `IonInput`. Spikes U1, U2. | Tests `bind-props-test`, `class-merge-test`: props are properties; unset arg does not erase a default; `id` undefined removes the attribute; handler swap keeps one listener; dynamic `class=` keeps `md`/`hydrated`. `<ion-button>` has `.hydrated` and a shadow root. |
| M2 | Generator + all 72 generated components + Glint registry. | `pnpm generate` is idempotent (CI diff check); count assertion passes; `tests/integration/generated-smoke-test` renders every generated component and checks `customElements.get(tag)`; type tests compile. |
| M3 | `IonApp`, `IonPage` (no router), `IonIcon`, model bindings (`@onUpdate`), `core-reexports`. | Ports of React `icons.cy.ts`, `inputs.cy.ts` pass (TEST-PLAN). |
| M4 | `EmberDelegate`, controllers, `use*` functions. | Ports of `overlay-hooks/*.cy.ts` pass; content component can inject a service from the caller's owner; context destroy dismisses. |
| M5 | Inline overlays (six), anchor + teardown logic, `keepContentsMounted`, nested. | Ports of `overlay-components/*.cy.ts` and the applicable `createInlineOverlayComponent.spec` cases pass. |
| M6 | `IonNav`, unrouted `IonTabs`/`IonTabBar`/`IonTabButton`, `IonBackButton` (no router), lifecycle modifiers, `useBackButton`, `useKeyboard`, `ionAnimation` modifier. | Ports of `navigation/IonNav*.cy.ts`, tabs "Without IonRouterOutlet" pass. |
| M7 | Standalone: `createIonicOwner`, `mountIonic`, harness + tier S specs. | Harness specs pass against `vite preview`; a service is shared between a mount and a modal opened from it; `destroy()` empties the host. |
| M8 | Nav contract + routing components in `ionic-ember` (default context). Router package `core/` ports: `LocationHistory`, `ViewStacks`, `handleHistoryChange`, with unit tests. | Ports of `LocationHistory.spec.ts`, `createRoutingComponent.spec.tsx`, `router-link-modifier-click` pass; `core/` has no `@ember/*` import except `@glimmer/tracking` (lint rule). |
| M9 | Strategy B vertical slice: service, memory adapter, `LookupRouteSource`, `IonRouterOutlet`, `IonPage` registration, push/back, `IonBackButton`. Spikes U3, U4, substates. | Acceptance: home → details/1 → details/2 → back → back, with the three views mounted while stacked, `ion-page-hidden` on the hidden ones, lifecycle order asserted, `can-go-back` class, back button `defaultHref`. Same-route-twice shows two page elements with their own `@model`. |
| M10 | Replace, root, redirects, query params, multi-step back, browser back/forward helpers, `navigateRoot`, hardware back. | Ports of `replace-*`, `multi-step-back`, `search-params`, `redirect-params`, `navigate-root`, `direction-none-*` pass (tier A). |
| M11 | Nested outlets, `@ionPage`, out-of-scope outlets, parent-leave forwarding. | Ports of `nested-outlets`, `nested-params`, `cross-route-navigation`, `stale-view-cleanup`, `overlays` pass. |
| M12 | Routed tabs: `IonTabs` + `IonTabBar` + per-tab history. | Ports of `routing.cy.js`, `tabs.cy.js`, `tab-history-isolation`, `tab-search-params`, `tab-lifecycle`, `multiple-tabs`, `index-route-reuse`, and base `tabs-direct-navigation` pass. |
| M13 | Browser history adapter, swipe handler, demo-app pages, tier E. | `e2e` specs for swipe (go back, abort, within tab, `swipeGesture=false`), animation classes, real back/forward, reload-then-back pass in headless Chromium. |
| M14 | Strategy A: spike U5 first; `route-manager` entry, `ManagerRouteSource`; CI job on 7.5 beta running the tier A suite with all demo routes extending `IonRoute`. | Spike result written to `docs/ROUTE-MANAGER-SPIKE.md`. If the proxy works: tier A suite green on 7.5 beta with A. If not: document why, keep the entry unpublished, B suite green on 7.5 beta. |
| M15 | Docs site content in `demo-app`s, README, migration notes from React, release config (`release-plan`). | `pnpm -r build` outputs publishable packages; `publint`/`attw` clean. |

B on 7.5 beta (tier A suite without `IonRoute`) is part of CI from M9 on and is required to pass.
