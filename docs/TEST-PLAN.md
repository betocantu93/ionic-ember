# Test plan

Every test case in `packages/react/src/**/__tests__`, `packages/react/test/base`, and
`packages/react-router/test/base` of Ionic 9.0.15, mapped to the ionic-ember test to write. Vue's tests follow in a
second part, file by file. Paths under "Source" are relative to `ionic-framework/packages/`.

The tables below were produced by a script that extracts `describe` / `it` / `test` titles from the source files
and applies per-file and per-pattern rules written for this plan. Titles are copied verbatim. A title that the
upstream file builds from a template string keeps its `${...}` placeholder. Nothing in this plan has been run.

## How to read a row

- **Ember test name** = the source title, unchanged. The QUnit module name is the source `describe` chain
  (shown before `›`), prefixed with the target file's base name. Example: source
  `IonTabs › Without IonRouterOutlet › should fire tab change events once on tab click` becomes
  `module('ion-tabs | Without IonRouterOutlet')`, `test('should fire tab change events once on tab click')`.
- **Target** is given once per source file. A row whose tier differs from the file default names its own file in
  the Note column.
- **Tier**
  - `Q` — QUnit rendering or unit test in `packages/ionic-ember/tests` (`setupRenderingTest`, or plain unit).
  - `A` — QUnit acceptance test in `packages/ionic-ember-router/tests` (`setupApplicationTest`, Ember `none`
    location, `MemoryHistoryAdapter`). "Browser Back/Forward" in a title means `browserBack()` /
    `browserForward()` from `ionic-ember-router/test-support`.
  - `E` — Playwright in `e2e/specs` against the built `packages/ionic-ember-router/demo-app` (real history, real
    pointer input, animations on).
  - `S` — Playwright in `standalone-harness/tests`.
- **Status**
  - `port` — write the same scenario with the same assertions.
  - `done` — written and passing.
  - `adapt` — same intent, different mechanics; the note says how.
  - `n/a` — tests something that exists only in React (or the upstream test harness). Not written.
  - `not possible` — the behavior cannot exist on Ember today. Not written; listed in ROUTER-REQUIREMENTS.md.

## Conventions for the ports

- Each source page under `test/base/src/pages/<name>` becomes routes in the demo app of the owning package with the
  same URL paths, so the scenarios read the same. React `<Route path>` trees become `Router.map` entries.
- Cypress helpers map as follows: `cy.ionPageVisible(id)` → `assertIonPageVisible(id)`,
  `cy.ionPageHidden(id)` → `assertIonPageHidden(id)`, `cy.ionPageDoesNotExist(id)` → `assert.dom(...).doesNotExist()`,
  `cy.ionNav(el, text)` → `click` on the element with that text, `cy.ionSwipeToGoBack(complete)` →
  `swipeBack(page, { complete })` (tier E), `cy.ionBackClick(id)` → `click` on that page's `ion-back-button`,
  `cy.ionTabClick(text)` → `click` on the tab button, `cy.ionGoBack()` / `cy.ionGoForward()` →
  `browserBack()` / `browserForward()`, `cy.ionMenuClick()` / `cy.ionMenuNav(text)` → open the menu and click the
  item, `cy.ionHardwareBackEvent()` → `hardwareBack()` (dispatches `backbutton` on `document`). All live in `ionic-ember-router/test-support`.
- Overlay tests wait with `waitForOverlay(el, 'didPresent' | 'didDismiss')` from `ionic-ember/test-support`,
  not with timeouts.
- QUnit runs with `mode: 'md'`, `animated: false`. A case that asserts animation classes or timing is tier `E`.
- Tier E ports copy upstream's Playwright helpers into `e2e/specs/utils/` and keep its calls. Upstream runs on a
  Pixel 5 profile (Playwright) or a desktop viewport (Cypress), so a URL without `ionic:mode` is md there; the demo
  app defaults to ios, so those ports open the URL through `md()`. `pageSelector` also matches an `ion-page` whose
  `ion-tabs` child carries the `data-pageid`, since `IonTabs` puts its attributes on `ion-tabs`.
- Lifecycle assertions use `lifecycleLog()` (records `ionViewWillEnter` … `ionViewDidLeave` per page id), the
  counterpart of `test/base/src/utils/lifecycleEvents.ts`.

## Tests with no upstream counterpart (write these too)

| File | Tests |
| --- | --- |
| `packages/ionic-ember/tests/integration/class-merge-test.gts` | dynamic `class=` keeps Stencil host classes; `@class` add/remove; static class survives hydration |
| `packages/ionic-ember/tests/integration/generated-smoke-test.gts` | one test per generated component: renders, element is defined, a string arg lands as a property, an `@onIon*` arg receives a dispatched event |
| `packages/ionic-ember/tests/integration/model-binding-test.gts` | `@onUpdate` for each row of the model table; a bubbling child event does not call the parent's `@onUpdate` |
| `packages/ionic-ember/tests/integration/lifecycle-modifiers-test.gts` | the four modifiers on an element inside `IonNav` pages; returned destructor runs |
| `packages/ionic-ember/tests/unit/standalone-owner-test.ts` | register/lookup, lazy singleton, class vs instance, destroy destroys services |
| `packages/ionic-ember/tests/unit/ember-delegate-test.ts` | attach returns host with css classes; getter args stay reactive; remove destroys and detaches |
| `packages/ionic-ember/tests/unit/nav-context-test.ts` | default context behavior; owner-keyed lookup; null-owner fallback |
| `packages/ionic-ember-router/tests/unit/view-stacks-test.ts` | key rule (name + params), add/remove/clear, `unmountLeavingViews`, `mountIntermediaryViews` |
| `packages/ionic-ember-router/tests/unit/history-change-test.ts` | `handleHistoryChange` table: push, replace, pop with delta, root, tab switch, redirect with staged params |
| `packages/ionic-ember-router/tests/unit/memory-history-test.ts` | positions, `go(delta)`, replace does not grow |
| `packages/ionic-ember-router/tests/acceptance/same-route-twice-test.gts` | `/item/1` → `/item/2`: two pages mounted, each shows its own `@model`; back shows `/item/1` state intact; shared `@controller` documented by an assertion |
| `packages/ionic-ember-router/tests/acceptance/ember-native-navigation-test.gts` | `<LinkTo>`, `router.transitionTo`, `router.replaceWith` from app code get default directions |
| `packages/ionic-ember-router/tests/acceptance/substates-test.gts` | loading substate shows without animation and is replaced; error substate |
| `packages/ionic-ember-router/tests/acceptance/aborted-transition-test.gts` | `routeWillChange` abort leaves stack and history untouched; staged direction is discarded |
| `packages/ionic-ember-router/tests/acceptance/route-manager/*-test.gts` | strategy A: the tier A suite re-run with routes extending `IonRoute` (7.5 CI job only) |
| `e2e/specs/history-reload.spec.ts` | reload in the middle of a stack, then browser back and `IonBackButton` |
| `standalone-harness/tests/*.spec.ts` | mount/destroy, shared owner service in modal, `IonNav` push/pop with Glimmer pages, two mounts on one page, mount inside a shadow root |

## Counts (React and React Router parts)

| Tier | Status | Count |
| --- | --- | --- |
| A | adapt | 43 |
| A | done | 285 |
| E | done | 42 |
| Q | adapt | 27 |
| Q | done | 105 |
| — | adapt | 2 |
| — | n/a | 26 |
| — | not possible | 3 |

Totals by status: done: 432, adapt: 72, port: 0, n/a: 26, not possible: 3. Total cases: 533.

## Part 1 — `@ionic/react` and `@ionic/react-router`

### `react/src/components/react-component-lib/__tests__/createComponent.spec.tsx`

Target: `packages/ionic-ember/tests/integration/bind-props-test.gts` · default tier Q · default status port

Run against `IonBackButton` and generated `IonInput` (ion-checkbox doesn't reflect `disabled`); props arrive as `@args`.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should not leave a disabled="false" attribute when disabled={false} | Q | done | On `IonBackButton` (React builds it with `createReactComponent`) and generated `IonInput`, as `@disabled` and as `disabled=`. |
| 2 | should preserve aria-* attributes set to false | Q | adapt | `aria-expanded="false"`: Glimmer drops any attribute bound to `{{false}}`. `ion-input` moves aria-* to its native input; asserted there. |
| 3 | should keep the disabled attribute when disabled={true} | Q | done | `IonBackButton` and `IonInput`, `@disabled` and `disabled=`; core reflects `disabled`. |
| 4 | should drop the attribute when toggling disabled true -> false | Q | done | `IonBackButton` and `IonInput`, `@disabled` and `disabled=`. |
| 5 | should not render an attribute for an unset optional prop | Q | done | `@id` and `id=` on `IonBackButton` and `IonInput`. |
| 6 | should remove the attribute when the prop goes back to undefined | Q | done | `@id` and `id=` on `IonBackButton` and `IonInput`. |

### `react/src/components/__tests__/utils.spec.ts`

Target: `packages/ionic-ember/tests/unit/ion-bind-test.ts` · default tier Q · default status port

`attachProps` → `ionBind` called directly on an element.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should identify standard events as covered by React | — | n/a | React synthetic-event detection; `ionBind` adds a listener for every `@on*` arg. |
| 2 | should identify custom events as not covered by React | — | n/a | React synthetic-event detection; `ionBind` adds a listener for every `@on*` arg. |
| 3 | should add event on sync and readd on additional syncs | Q | adapt | `ionBind` keeps one listener per event and swaps the handler: a second sync neither removes nor adds; the latest handler runs once. |
| 4 | should pass props to a dom node | Q | adapt | No `children`/`style`/`ref` args in Ember; with no synthetic events `@onClick` gets its own listener, so listeners are `click` and `ionClick`. |
| 5 | should not write an attribute for a reflected prop passed as undefined | Q | done | `IonBind#modify` called directly, once per `attachProps` call. |
| 6 | should not write an attribute for a reflected prop passed as null | Q | done | `IonBind#modify` called directly, once per `attachProps` call. |
| 7 | should remove the attribute when a reflected prop becomes undefined | Q | done | `IonBind#modify` called directly, once per `attachProps` call. |
| 8 | should remove both attribute spellings of a camel cased reflected prop | Q | done | `IonBind#modify` called directly, once per `attachProps` call. |
| 9 | should not leave a stringified value for a nullish enumerated prop | Q | done | `IonBind#modify` called directly, once per `attachProps` call. |
| 10 | should still assign a component prop set to null | Q | done | `IonBind#modify` called directly, once per `attachProps` call. |
| 11 | should not remove the attribute of a component prop set to null | Q | adapt | `ionBind` writes no attribute for a string arg (DESIGN 4.1): the attribute is set up front, and must survive `null`. |
| 12 | attachProps boolean attributes › should strip a stray disabled="false" attribute when the prop is false | Q | adapt | We never write boolean attributes from args; assert no attribute is written and that `...attributes` values are untouched. |
| 13 | attachProps boolean attributes › should preserve aria-* attributes set to false | Q | adapt | We never write boolean attributes from args; assert no attribute is written and that `...attributes` values are untouched. |
| 14 | attachProps boolean attributes › should preserve data-* attributes set to false | Q | adapt | We never write boolean attributes from args; assert no attribute is written and that `...attributes` values are untouched. |
| 15 | attachProps boolean attributes › should preserve enumerated attributes set to false (e.g. draggable) | Q | adapt | We never write boolean attributes from args; assert no attribute is written and that `...attributes` values are untouched. |

### `react/src/components/__tests__/createInlineOverlayComponent.spec.tsx`

Target: `packages/ionic-ember/tests/integration/overlays/inline-overlay-teardown-test.gts` · default tier Q · default status port

"unmount" = the wrapper leaves an `{{#if}}`. "relocated" = presented, so core moved it under `ion-app`.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | redirects cachedOriginalParent for a portaled overlay but not a nested one | Q | adapt | Assert the overlay returns under its anchor after dismiss (we do not portal, so no redirect is needed). |
| 2 | removes a relocated overlay on unmount even when it never opened | Q | done |  |
| 3 | removes a normally-portaled overlay on unmount (no relocation) | Q | done |  |
| 4 | removes an open, relocated overlay on unmount | Q | done | Presented for real (core relocates it) instead of a synthetic `willPresent` and a manual teleport. |
| 5 | does not orphan a relocated overlay across a StrictMode mount/unmount cycle | — | n/a | React StrictMode double mount. |
| 6 | removes a relocated nested overlay on unmount even when it never opened | Q | done |  |
| 7 | removes an open, relocated nested overlay on unmount | Q | done | Presented for real (core relocates it) instead of a synthetic `willPresent` and a manual teleport. |
| 8 | leaves a relocated nested overlay alone while a Suspense boundary hides it | — | n/a | React Suspense/Activity hidden subtrees; Glimmer has no hidden-but-mounted state. The destroy-while-open cases above cover the Ember analog. |
| 9 | keeps a hidden overlay wired up to the app for the rest of that open | — | n/a | React Suspense/Activity hidden subtrees; Glimmer has no hidden-but-mounted state. The destroy-while-open cases above cover the Ember analog. |
| 10 | keeps a portaled overlay wired up to the app across a hide | — | n/a | React Suspense/Activity hidden subtrees; Glimmer has no hidden-but-mounted state. The destroy-while-open cases above cover the Ember analog. |
| 11 | puts a relocated portaled host back where it was after a hide | — | n/a | React Suspense/Activity hidden subtrees; Glimmer has no hidden-but-mounted state. The destroy-while-open cases above cover the Ember analog. |
| 12 | presents and dismisses a nested overlay after the reveal | — | n/a | React Suspense/Activity hidden subtrees; Glimmer has no hidden-but-mounted state. The destroy-while-open cases above cover the Ember analog. |
| 13 | survives a hide of a nested overlay whose own contents suspended while presenting | — | n/a | React Suspense/Activity hidden subtrees; Glimmer has no hidden-but-mounted state. The destroy-while-open cases above cover the Ember analog. |
| 14 | removes a relocated nested overlay destroyed while it was hidden | — | n/a | React Suspense/Activity hidden subtrees; Glimmer has no hidden-but-mounted state. The destroy-while-open cases above cover the Ember analog. |
| 15 | detaches an open portaled overlay destroyed while it was hidden | — | n/a | React Suspense/Activity hidden subtrees; Glimmer has no hidden-but-mounted state. The destroy-while-open cases above cover the Ember analog. |
| 16 | detaches an open overlay when the shadow host holding the React root is destroyed | Q | adapt | Tier S: destroy a `mountIonic` result inside a shadow root while a modal is open. |
| 17 | detaches an overlay that only started presenting after the hide | — | n/a | React Suspense/Activity hidden subtrees; Glimmer has no hidden-but-mounted state. The destroy-while-open cases above cover the Ember analog. |
| 18 | moves the wrapper back under the host when a dismiss lands while hidden | — | n/a | React Suspense/Activity hidden subtrees; Glimmer has no hidden-but-mounted state. The destroy-while-open cases above cover the Ember analog. |
| 19 | redirects cachedOriginalParent once across repeated hide/reveal cycles | — | adapt | Assert the overlay returns under its anchor after dismiss (we do not portal, so no redirect is needed). |
| 20 | leaves the cachedOriginalParent redirect to the reveal when the host is ready while hidden | — | adapt | Assert the overlay returns under its anchor after dismiss (we do not portal, so no redirect is needed). |
| 21 | leaves a wrapper that is already a direct child in place | Q | adapt | No Suspense hide in Glimmer: `didDismiss` lands on the mounted wrapper, which stays before core's nodes. |
| 22 | releases the destroy watch on a reveal | — | n/a | React Suspense/Activity hidden subtrees; Glimmer has no hidden-but-mounted state. The destroy-while-open cases above cover the Ember analog. |
| 23 | leaves no destroy watch behind after a StrictMode mount/unmount cycle | — | n/a | React Suspense/Activity hidden subtrees; Glimmer has no hidden-but-mounted state. The destroy-while-open cases above cover the Ember analog. |
| 24 | cleans up when an ancestor of the marker is destroyed while hidden | — | n/a | React Suspense/Activity hidden subtrees; Glimmer has no hidden-but-mounted state. The destroy-while-open cases above cover the Ember analog. |
| 25 | leaves a host moved elsewhere during the hidden window where it is | — | n/a | React Suspense/Activity hidden subtrees; Glimmer has no hidden-but-mounted state. The destroy-while-open cases above cover the Ember analog. |
| 26 | shares one destroy observer across overlays hidden together | — | n/a | React Suspense/Activity hidden subtrees; Glimmer has no hidden-but-mounted state. The destroy-while-open cases above cover the Ember analog. |
| 27 | does not orphan a relocated nested overlay across a StrictMode mount/unmount cycle | — | n/a | React StrictMode double mount. |

### `react/src/components/__tests__/createRoutingComponent.spec.tsx`

Target: `packages/ionic-ember/tests/integration/routing-component-test.gts` · default tier Q · default status port

`IonButton` with `@disabled` and with `disabled={{...}}` through `...attributes`.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should not leave a disabled="false" attribute when disabled={false} | Q | done | `@disabled` and `disabled=` on `IonButton`. |
| 2 | should preserve aria-* attributes set to false (meaningful, not boolean attributes) | Q | adapt | `aria-expanded="false"`: Glimmer drops any attribute bound to `{{false}}`. `ion-button` moves aria-* to its inner `<button>`; asserted there. |
| 3 | should preserve enumerated attributes set to false (e.g. draggable) | Q | done | `draggable={{false}}` through `...attributes`. |
| 4 | should preserve camelCased enumerated attributes set to false (e.g. spellCheck) | Q | adapt | `spellcheck={{false}}`; asserts `spellcheck`, the real attribute (React's `spell-check` is its dash-casing of `spellCheck`). |
| 5 | should keep the disabled attribute when disabled={true} | Q | done | `@disabled` and `disabled=` on `IonButton`. |
| 6 | should disable the element when toggling disabled false -> true | Q | done | `@disabled` and `disabled=` on `IonButton`. |
| 7 | should drop the attribute when toggling disabled true -> false | Q | done | `@disabled` and `disabled=` on `IonButton`. |
| 8 | should not re-add disabled="false" after an unrelated re-render | Q | done | `@disabled` and `disabled=` on `IonButton`. |

### `react/src/hooks/__tests__/overlay-hook-types.spec.tsx`

Target: `packages/ionic-ember/tests/types/overlay-types-test.gts` · default tier Q · default status adapt

Glint type test (`// @ts-expect-error` cases) for `useIonModal`/`useIonPopover` args.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | type checks component props at compile time | Q | adapt |  |

### `react/src/hooks/__tests__/hooks.spec.tsx`

Target: `packages/ionic-ember/tests/unit/use-overlay-test.ts` · default tier Q · default status adapt

"memorised" → `present`/`dismiss` are stable own properties of the result object across renders.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should pass | — | n/a | placeholder test |
| 2 | should be memorised | Q | adapt |  |
| 3 | should be memorised | Q | adapt |  |
| 4 | should be memorised | Q | adapt |  |
| 5 | should be memorised | Q | adapt |  |
| 6 | should be memorised | Q | adapt |  |
| 7 | should be memorised | Q | adapt |  |
| 8 | should be memorised | Q | adapt |  |
| 9 | should be memorised | Q | adapt |  |

### `react/src/routing/__tests__/LocationHistory.spec.ts`

Target: `packages/ionic-ember-router/tests/unit/location-history-test.ts` · default tier A · default status port

Same scenarios driven through `LocationHistory.add` with `position` supplied (Vue-style API).

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | Popping history › page1 > page2 › then should be at /page2 canGoBack should be true | A | done |  |
| 2 | Popping history › page1 > page2 › when going back, should be on /page1 and canGoBack should be false | A | done |  |
| 3 | Popping history › page1 > page2 › tab1 > tab2 > Back › then should be on tab1 and should not be able to go back | A | done |  |
| 4 | Popping history › page1 > page2 › tab1 > tab2 > tab3 › when back once, then should be on tab2 and should be able to go back | A | done |  |
| 5 | Popping history › page1 > page2 › tab1 > tab2 > tab3 › when going back twice, should be on tab1 and not be able to go back | A | done |  |
| 6 | Popping history › page1 > page2 › tab1 > tab1/details/1, then tab1/details/2 › then should be at details2 and able to go back | A | done |  |
| 7 | Popping history › page1 > page2 › tab1 > tab1/details/1, then tab1/details/2 › when going back, should be at details1 and able to go back | A | done |  |
| 8 | Popping history › page1 > page2 › tab1 > tab1/details/1, then tab1/details/2 › when going back twice, should be at home and not able to go back | A | done |  |
| 9 | Switching tabs › tab1 > tab2 > tab1 › then locationHistory should have 3 entries | A | done |  |
| 10 | Switching tabs › tab1 > tab2 > tab1 › then tab1 and tab2 should have one entry | A | done |  |
| 11 | Switching tabs › tab1 > tab2 > tab1 › tab1 > tab2 > tab3 > Back › when going back, then locationHistory should have 2 entries | A | done |  |
| 12 | Switching tabs › tab1 > tab2 > tab1 › tab1 > tab2 > tab3 > Back › when going back, then tab1, tab2, and tab3 should have one entry | A | done |  |
| 13 | Replacing history › tab1 > tab1/details/1, tab1/details/2, Replace to tab1/details/3 › then should be at details3 | A | done |  |
| 14 | Replacing history › tab1 > tab1/details/1, tab1/details/2, Replace to tab1/details/3 › tab1 history should have 3 entries and they should have correct paths | A | done |  |
| 15 | Replacing history › tab1 > tab1/details/1, tab1/details/2, Replace to tab1/details/3 › locationHistory should have 3 entries and they should have correct paths | A | done |  |

### `react/src/utils/__tests__/debug.spec.ts`

Target: `packages/ionic-ember/tests/unit/debug-test.ts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | gating › should stay silent before Ionic has initialized | Q | done |  |
| 2 | gating › should stay silent at the default log level | Q | done |  |
| 3 | gating › should stay silent at log levels below DEBUG | Q | done |  |
| 4 | gating › should log at the DEBUG log level | Q | done |  |
| 5 | gating › should accept a log level in any casing, since query parameters are raw strings | Q | done |  |
| 6 | gating › should track the log level changing after the logger is created | Q | done |  |
| 7 | output › should not build a payload while disabled | Q | done |  |
| 8 | output › should log a namespaced event with its serialized payload | Q | done |  |
| 9 | output › should log events that carry no payload | Q | done |  |
| 10 | output › should keep logging when a payload cannot be serialized | Q | done |  |

### `react/test/base/src/App.test.tsx`

Target: `packages/ionic-ember/tests/integration/smoke-test.gts` · default tier Q · default status port

Render the demo-app root inside `IonApp`.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | renders without crashing | Q | done |  |

### `react/test/base/src/OutputTarget.test.tsx`

Target: `packages/ionic-ember/tests/integration/bind-props-test.gts` · default tier Q · default status adapt

`{{on "dblclick"}}` on `IonButton` fires; native events pass through `...attributes`.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should support onDoubleClick bindings | Q | adapt |  |

### `react/test/base/tests/e2e/specs/components/icons.cy.ts`

Target: `packages/ionic-ember/tests/integration/ion-icon-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should use ios svg | Q | done | `?ionic:mode=` → core config `mode` set for the test. |
| 2 | should use md svg | Q | done | `?ionic:mode=` → core config `mode` set for the test. |
| 3 | should use fallback md svg | Q | done | `?ionic:mode=` → core config `mode` set for the test. |

### `react/test/base/tests/e2e/specs/components/inputs.cy.ts`

Target: `packages/ionic-ember/tests/integration/inputs-test.gts` · default tier Q · default status port

"ref" tests → tracked value updated through `@onUpdate` / `{{on "ionInput"}}`.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | basic functionality › should have default value | Q | done |  |
| 2 | basic functionality › should set/reset values | Q | done |  |
| 3 | basic functionality › should reflect props when component has a default value | Q | done |  |
| 4 | updating text input refs › typing into input should update ref | Q | done |  |
| 5 | updating text input refs › typing into input-otp should update ref | Q | done |  |
| 6 | updating text input refs › typing into searchbar should update ref | Q | done |  |
| 7 | updating text input refs › typing into textarea should update ref | Q | done |  |

### `react/test/base/tests/e2e/specs/components/tabs-direct-navigation.cy.ts`

Target: `packages/ionic-ember-router/tests/acceptance/tabs-direct-navigation-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should select the correct tab when navigating directly to home route | A | done |  |
| 2 | should select the correct tab when navigating directly to radio route | A | done |  |
| 3 | should select the correct tab when navigating directly to library route | A | done |  |
| 4 | should select the correct tab when navigating directly to search route | A | done |  |
| 5 | should update tab selection when navigating between tabs | A | done |  |

### `react/test/base/tests/e2e/specs/navigation/IonNav.cy.ts`

Target: `packages/ionic-ember/tests/integration/ion-nav-test.gts` · default tier Q · default status port

"ref defined" → modifier receives `HTMLIonNavElement`.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should render the root page | Q | done |  |
| 2 | should have a ref defined | Q | done |  |
| 3 | should push a page | Q | done |  |
| 4 | should pop a page | Q | done |  |
| 5 | should pass params to the page | Q | done |  |
| 6 | should pass componentProps to sub pages | Q | done |  |
| 7 | should unmount pages when popping to root | Q | done |  |

### `react/test/base/tests/e2e/specs/navigation/IonNavModal.cy.ts`

Target: `packages/ionic-ember/tests/integration/ion-nav-modal-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should fire click handlers inside a modal that lives in IonNav | Q | done |  |
| 2 | should fire input change handlers inside a modal that lives in IonNav | Q | done |  |
| 3 | should dismiss the modal via a click handler inside it | Q | done |  |

### `react/test/base/tests/e2e/specs/overlay-hooks/useIonModal.cy.ts`

Target: `packages/ionic-ember/tests/integration/overlays/use-ion-modal-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | display modal using component param | Q | done |  |
| 2 | display modal using element param | — | n/a | No element values in Glimmer; covered by "component param" with args. |
| 3 | display modal and call dismiss to close it | Q | done |  |
| 4 | display modal and dismiss with data and role | Q | done |  |
| 5 | display modal with context | Q | adapt | Skipped in React. Ember: content component injects a service from the caller's owner.; skipped upstream |
| 6 | should render nested modal when modals are added and removed at the same time | Q | done |  |

### `react/test/base/tests/e2e/specs/overlay-hooks/useIonPopover.cy.ts`

Target: `packages/ionic-ember/tests/integration/overlays/use-ion-popover-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | display popover using component param | Q | done |  |
| 2 | display popover using element param | — | n/a | No element values in Glimmer. |
| 3 | display popover and call dismiss to close it | Q | done |  |

### `react/test/base/tests/e2e/specs/overlay-hooks/useIonAlert.cy.ts`

Target: `packages/ionic-ember/tests/integration/overlays/use-ion-alert-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | display alert using options | Q | done |  |
| 2 | display alert using params | Q | done |  |
| 3 | display alert and call dismiss to close it | Q | done |  |

### `react/test/base/tests/e2e/specs/overlay-hooks/useIonToast.cy.ts`

Target: `packages/ionic-ember/tests/integration/overlays/use-ion-toast-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | display toast using options | Q | done |  |
| 2 | display toast using params | Q | done |  |
| 3 | display toast and call dismiss to close it | Q | done |  |

### `react/test/base/tests/e2e/specs/overlay-hooks/useIonActionSheet.cy.ts`

Target: `packages/ionic-ember/tests/integration/overlays/use-ion-action-sheet-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | display action sheet using options | Q | done |  |
| 2 | display action sheet using params | Q | done |  |
| 3 | display action and call dismiss to close it | Q | done |  |

### `react/test/base/tests/e2e/specs/overlay-hooks/useIonLoading.cy.ts`

Target: `packages/ionic-ember/tests/integration/overlays/use-ion-loading-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | display loading using options | Q | done |  |
| 2 | display loading using params | Q | done |  |
| 3 | display loading and call dismiss to close it | Q | done |  |

### `react/test/base/tests/e2e/specs/tabs/tabs.cy.ts`

Target: `packages/ionic-ember/tests/integration/ion-tabs-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | Similar Route Prefixes › should select the correct tab when routes have similar prefixes | A | done | routed: lives in packages/ionic-ember-router/tests/acceptance/tabs-basic-test.gts |
| 2 | Similar Route Prefixes › should select the correct tab when navigating via tab buttons | A | done | routed: lives in packages/ionic-ember-router/tests/acceptance/tabs-basic-test.gts |
| 3 | Similar Route Prefixes › should select the correct tab when directly navigating to home3 | A | done | routed: lives in packages/ionic-ember-router/tests/acceptance/tabs-basic-test.gts |
| 4 | Similar Route Prefixes › With IonRouterOutlet › should handle onClick handlers on IonTabButton | A | done | routed: lives in packages/ionic-ember-router/tests/acceptance/tabs-basic-test.gts |
| 5 | Similar Route Prefixes › Without IonRouterOutlet › should show correct tab when clicking the tab button | Q | done | skipped upstream; passes here |
| 6 | Similar Route Prefixes › Without IonRouterOutlet › should not change the URL when clicking the tab button | Q | done |  |
| 7 | Similar Route Prefixes › Without IonRouterOutlet › should fire tab change events once on tab click | Q | done |  |
| 8 | Similar Route Prefixes › Without IonRouterOutlet › should select a tab with selectTab from IonTabsContext | Q | done |  |
| 9 | Similar Route Prefixes › Without IonRouterOutlet › should return false from selectTab for a tab that does not exist | Q | done |  |
| 10 | Similar Route Prefixes › Without IonRouterOutlet › should update activeTab on IonTabsContext when the selected tab changes | Q | done |  |
| 11 | Similar Route Prefixes › Function Children Without IonRouterOutlet › should render the tabs returned by the function | Q | adapt | Function children → block form `<IonTabs as |tabs|>`. |

### `react/test/base/tests/e2e/specs/overlay-components/IonModalSheetChildRoute.cy.ts`

Target: `packages/ionic-ember-router/tests/acceptance/modal-sheet-child-route-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should render parent content and child modal | A | done |  |
| 2 | should allow interacting with parent content while modal is open in child route | A | done |  |
| 3 | should allow multiple interactions with parent content while modal is open | A | done |  |

### `react/test/base/tests/e2e/specs/overlay-components/IonActionSheet.cy.ts`

Target: `packages/ionic-ember/tests/integration/overlays/ion-action-sheet-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | display action sheet | Q | done |  |
| 2 | display action and call dismiss to close it | Q | adapt | Upstream reads `onDidDismiss count: 0` while the sheet animates out; with animations off the test waits for `didDismiss` and asserts the settled counts (willPresent 1, didDismiss 1). |

### `react/test/base/tests/e2e/specs/overlay-components/IonModalFocusTrap.cy.ts`

Target: `packages/ionic-ember/tests/integration/overlays/ion-modal-focus-trap-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should allow interacting with background when focusTrap=false | Q | done |  |
| 2 | should prevent interacting with background when focusTrap=true | Q | done |  |

### `react/test/base/tests/e2e/specs/overlay-components/IonModal.cy.ts`

Target: `packages/ionic-ember/tests/integration/overlays/ion-modal-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | display modal | Q | done |  |
| 2 | display modal and call dismiss to close it | Q | done |  |
| 3 | display modal with context | Q | adapt | React context → service from the owner is reachable in block content. |
| 4 | IonModal: conditional rendering › should push a new IonCard when dismissed | Q | done |  |
| 5 | IonModal: conditional rendering › should be conditionally rendered | Q | done |  |
| 6 | IonModal: conditional rendering › should display an inline modal within a modal | Q | done |  |
| 7 | IonModal: multiple children › should render a root .ion-page when passed multiple children | Q | done |  |

### `react/test/base/tests/e2e/specs/overlay-components/IonAlert.cy.ts`

Target: `packages/ionic-ember/tests/integration/overlays/ion-alert-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | display alert | Q | done |  |
| 2 | display alert and call dismiss to close it | Q | done |  |

### `react/test/base/tests/e2e/specs/overlay-components/IonLoading.cy.ts`

Target: `packages/ionic-ember/tests/integration/overlays/ion-loading-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | display loading | Q | done |  |
| 2 | display loading and call dismiss to close it | Q | done |  |

### `react/test/base/tests/e2e/specs/overlay-components/IonModalTeleport.cy.ts`

Target: `packages/ionic-ember/tests/integration/overlays/ion-modal-teleport-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should render and remain interactive when appended into a page container | Q | done |  |
| 2 | should allow background interaction when showBackdrop=false | Q | done |  |

### `react/test/base/tests/e2e/specs/overlay-components/KeepContentsMounted.cy.ts`

Target: `packages/ionic-ember/tests/integration/overlays/keep-contents-mounted-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | modal › should not mount component if false | Q | done |  |
| 2 | modal › should mount component if true | Q | done |  |
| 3 | modal › should keep component mounted after dismissing if true | Q | done |  |
| 4 | modal › should display contents consistently on re-open | Q | done |  |
| 5 | popover › should not mount component if false | Q | done |  |
| 6 | popover › should mount component if true | Q | done |  |
| 7 | popover › should keep component mounted after dismissing if true | Q | done |  |

### `react/test/base/tests/e2e/specs/overlay-components/IonPopover.cy.ts`

Target: `packages/ionic-ember/tests/integration/overlays/ion-popover-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | display popover | Q | done |  |
| 2 | display popover and call dismiss to close it | Q | done |  |
| 3 | display popover and remove containing element | Q | done |  |
| 4 | IonPopover: nested › display nested popover | Q | done |  |

### `react/test/base/tests/e2e/specs/overlay-components/IonToast.cy.ts`

Target: `packages/ionic-ember/tests/integration/overlays/ion-toast-test.gts` · default tier Q · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | display toast | Q | done |  |
| 2 | display toast and call dismiss to close it | Q | done |  |

### `react-router/test/base/src/App.test.tsx`

Target: `packages/ionic-ember-router/tests/acceptance/smoke-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | renders without crashing | A | done |  |

### `react-router/test/base/src/utils/__tests__/dev.spec.ts`

Target: `—` · default tier — · default status n/a

Test of a test utility (`isDevMode`).

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | by default, should return false since we are in test | — | n/a |  |
| 2 | when in dev mode, should return true | — | n/a |  |

### `react-router/test/base/tests/e2e/specs/content-change-navigation.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/content-change-navigation-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should navigate to list page correctly | A | done |  |
| 2 | when clearing items and navigating, should show home page, not empty view | A | done |  |
| 3 | direct navigation to home should work correctly | A | done |  |
| 4 | direct navigation to list should work correctly | A | done |  |

### `react-router/test/base/tests/e2e/specs/cross-route-navigation.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/cross-route-navigation-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should navigate from home to routing and back correctly | A | done |  |
| 2 | should navigate from home to multiple-tabs correctly | A | done |  |
| 3 | should navigate home -> routing -> back -> routing again | A | done |  |
| 4 | should navigate home -> multiple-tabs -> back -> multiple-tabs again | A | done |  |
| 5 | should navigate home -> routing -> home -> multiple-tabs without stale views | A | done |  |
| 6 | should navigate home -> multiple-tabs -> home -> routing without stale views | A | done |  |
| 7 | should not have overlay issues when navigating between different routes | A | done |  |

### `react-router/test/base/tests/e2e/specs/direction-none-back.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/direction-none-back-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | back button should return to Page A after navigating with direction "forward" | A | done |  |
| 2 | back button should return to Page A after navigating with direction "none" | A | done |  |

### `react-router/test/base/tests/e2e/specs/dynamic-ionpage-classnames.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/dynamic-ionpage-classnames-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | /dynamic-ionpage-classnames, when a class is added to an IonPage, the class should be applied to the element and the page should still be visible | A | done |  |
| 2 | should preserve framework-added classes like can-go-back when className prop changes | A | done |  |

### `react-router/test/base/tests/e2e/specs/dynamic-routes.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/dynamic-routes-test.gts` · default tier A · default status port

Routes cannot be added at runtime in Ember.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | /dynamic-routes/home loads directly | A | done |  |
| 2 | /dynamic-routes, when adding a dynamic route, we should be able to navigate to it | — | not possible | Static route table (ROUTER-REQUIREMENTS R12). |
| 3 | /dynamic-routes, when trying to navigate to a route that has not been added, it should fail | A | done | No runtime routes: the link to a route that was never added lands on the `*path` fallback. |

### `react-router/test/base/tests/e2e/specs/dynamic-tabs.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/dynamic-tabs-test.gts` · default tier A · default status adapt

Tab buttons can be added at runtime; their routes must already exist in `Router.map`.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | /dynamic-tabs > Tab 1 should be visible | A | adapt |  |
| 2 | /dynamic-tabs > Add Tab 2 Button Click > Tab2 Tab, Tab2 should be visible | A | adapt |  |
| 3 | /dynamic-tabs/tab2 > Default route should kick back to Tab 1 | A | adapt |  |

### `react-router/test/base/tests/e2e/specs/index-param-priority.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/index-param-priority-test.gts` · default tier A · default status port

Matching priority is route-recognizer's; the tests keep their value for view reuse (index vs `:slug` vs `*wild`).

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should show the index page on initial visit | A | done |  |
| 2 | should navigate to slug and back to index via routerLink | A | done |  |
| 3 | should navigate to slug and back to index via browser back | A | done |  |
| 4 | should handle round-trip: index -> slug -> index -> slug -> index | A | done |  |
| 5 | should handle browser back through multiple navigations | A | done |  |
| 6 | should handle direct deep link to slug then navigate to index | A | done |  |
| 7 | should navigate to wildcard page for multi-segment path and back to index | A | done |  |
| 8 | should navigate slug -> index -> wildcard -> index round-trip | A | done |  |
| 9 | should handle browser back from wildcard to index | A | done |  |
| 10 | should show wildcard page on direct deep-link to multi-segment path | A | done |  |

### `react-router/test/base/tests/e2e/specs/index-route-reuse.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/index-route-reuse-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should show tab1 index content by default | A | done |  |
| 2 | should show tab2 index content when switching to tab2 | A | done |  |
| 3 | should show tab3 index content when switching to tab3 | A | done |  |
| 4 | should correctly show each tab index when cycling through all tabs | A | done |  |
| 5 | should preserve tab1 detail navigation and return correctly | A | done |  |
| 6 | should show correct content after rapid tab switching | A | done |  |

### `react-router/test/base/tests/e2e/specs/ion-route-props.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/ion-route-props-test.gts` · default tier A · default status port

`IonRoute` does not exist.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | index prop › should render the index route when navigating to parent path | A | adapt | Ember index routes. |
| 2 | index prop › should navigate from index route to details and back | A | adapt | Ember index routes. |
| 3 | caseSensitive prop › should match the exact case path | — | not possible | route-recognizer has no per-route case sensitivity option. |
| 4 | caseSensitive prop › should not match a different case path when caseSensitive is true | — | not possible | route-recognizer has no per-route case sensitivity option. |

### `react-router/test/base/tests/e2e/specs/modal-aria-hidden.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/modal-aria-hidden-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should not leave aria-hidden on root outlet when modal is removed via navigation | A | done |  |

### `react-router/test/base/tests/e2e/specs/multi-step-back.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/multi-step-back-test.gts` · default tier A · default status port

`navigate(-n)` → `historyAdapter.go(-n)` via test-support `browserGo(-n)`.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | A > B > C > navigate(-2) should show Page A | A | done |  |
| 2 | A > B > C > D > navigate(-2) should show Page B | A | done |  |
| 3 | A > B > C > D > navigate(-3) should show Page A | A | done |  |
| 4 | A > B > C > navigate(-2) > Browser Forward should show Page B | A | done |  |

### `react-router/test/base/tests/e2e/specs/multiple-tabs.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/multiple-tabs-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | /multiple-tabs > PageA should be visible | A | done |  |
| 2 | /multiple-tabs > Page B Tab, PageB should be visible | A | done |  |
| 3 | /multiple-tabs > Menu > Tab 2, Page C should be visible | A | done |  |
| 4 | /multiple-tabs > Page B Tab > Menu > Tab 2, Page D, Menu > Tab 1, Page A should be visible | A | done |  |

### `react-router/test/base/tests/e2e/specs/nested-outlets.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/nested-outlets-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | /nested-outlet > First Page should be visible | A | done |  |
| 2 | /nested-outlet > Go to second page Button click, Second Page should be visible | A | done |  |
| 3 | /nested-outlet > Go to second page Button click, Back with direction "back" Button click, FirstPage should be visible | A | done |  |
| 4 | /nested-outlet > Go to second page Button click, Back with direction "root" Button click, FirstPage should be visible | A | done |  |
| 5 | /nested-outlet/secondpage > Back with direction "root" Button click, FirstPage should be visible | A | done |  |
| 6 | /nested-outlet2 > First Page should be visible | A | done |  |
| 7 | /nested-outlet2 > Go to Welcome IonItem click > Welcome page should be visible | A | done |  |
| 8 | /nested-outlet2 > Go to Welcome IonItem click > Go to list from Welcome IonItem click > List page should be visible | A | done |  |
| 9 | /nested-outlet2 > Go to Welcome IonItem click > Go to list from Welcome IonItem click > Item#1 IonItem Click > Item page should be visible | A | done |  |
| 10 | /nested-outlet2 > Go to list from Home IonItem click > Item#1 IonItem Click > Item page should be visible > Back > List page should be visible | A | done |  |
| 11 | /nested-outlet2 > Go to list from Home IonItem click > Item#1 IonItem Click > Item page should be visible > Back > List page should be visible > Back > Home page should be visible | A | done |  |
| 12 | /nested-outlet2 > Browser back/forward across nested outlets should show correct page | A | done |  |

### `react-router/test/base/tests/e2e/specs/nested-params.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/nested-params-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | /nested-params > Landing page should be visible | A | done |  |
| 2 | /nested-params > Navigate to user details > Params should be available | A | done |  |
| 3 | /nested-params > Navigate between sibling routes > Params should be maintained | A | done |  |
| 4 | /nested-params > Direct navigation to nested route > Params should be available | A | done |  |
| 5 | /nested-params > Deep link to child then navigate to landing > Landing should show correctly | A | done |  |
| 6 | /nested-params > Deep link then navigate to landing and back > Round-trip should work | A | done |  |
| 7 | /nested-params > Navigate to user then back > No visual overlap during transition | E | done | layout assertion; file: `e2e/specs/nested-params.spec.ts` |
| 8 | /nested-params > Navigate to user, back, forward, back > Pages should not persist | A | done |  |
| 9 | /nested-params > Different users should have different params | A | done |  |
| 10 | /nested-params > Full back navigation from sibling routes to root > Root page should show | A | done |  |
| 11 | /nested-params > Sibling route transitions (details <-> settings) > No visual overlap | E | done | layout assertion; file: `e2e/specs/nested-params.spec.ts` |
| 12 | /nested-params > Deep nesting > Navigate to profile edit (4 levels deep) | A | done |  |
| 13 | /nested-params > Deep nesting > Direct navigation to 4th level route | A | done |  |
| 14 | /nested-params > Deep nesting > Navigate between 4th level siblings (edit <-> view) | A | done |  |
| 15 | /nested-params > Deep nesting > Back navigation from 4th level to root | A | done |  |
| 16 | /nested-params > Sibling route transitions > No nested scrollbars during transition | E | done | layout assertion; file: `e2e/specs/nested-params.spec.ts` |

### `react-router/test/base/tests/e2e/specs/nested-tabs-relative-links.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/nested-tabs-relative-links-test.gts` · default tier A · default status port

React Router's `<Link to>` → `<IonRouterLink @routerLink>`, which resolves a relative link the same way: against the route it is rendered in.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should navigate to tab1 by default | A | done |  |
| 2 | should have correct href for relative link | A | done |  |
| 3 | should navigate to Page A via relative link | A | done |  |
| 4 | should navigate to Page A via absolute link | A | done |  |
| 5 | should navigate to Page B via relative link | A | done |  |
| 6 | should navigate to Page A and back | A | done |  |
| 7 | should directly visit Page A via URL | A | done |  |
| 8 | should navigate from home page to nested tabs | A | done |  |
| 9 | should switch tabs and maintain correct relative link resolution | A | done |  |

### `react-router/test/base/tests/e2e/specs/nonlinear-forward.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/nonlinear-forward-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | Home > D1 > Settings Tab > Browser Back > Browser Forward, should correctly detect forward after non-linear POP back | A | done |  |
| 2 | Home > D1 > Settings Tab > Browser Back > Browser Forward > Browser Back, forward stack should not be corrupted | A | done |  |
| 3 | Home > D1 > Settings Tab > Browser Back > Browser Forward, forward navigation should have correct routeDirection | A | done |  |

### `react-router/test/base/tests/e2e/specs/outlet-ref.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/outlet-ref-test.gts` · default tier A · default status adapt

`ref` → modifier on `IonRouterOutlet` receives the element; `@id` is applied.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | /outlet-ref, page should contain the id of the ion-router-outlet | A | adapt |  |

### `react-router/test/base/tests/e2e/specs/overlays.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/overlays-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should remove the overlay when going back to the previous route | A | done |  |
| 2 | should remove the overlay when pushing to a new route | A | done |  |
| 3 | should remove the overlay when replacing the route | A | done |  |

### `react-router/test/base/tests/e2e/specs/prefix-match-wildcard.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/prefix-match-wildcard-test.gts` · default tier A · default status adapt

React-specific matching heuristics; ported as plain wildcard-route scenarios.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should navigate to settings (specific route match) | A | adapt |  |
| 2 | should navigate to setup via wildcard (shares "set" prefix with settings) | A | adapt |  |
| 3 | should navigate to unknown path via wildcard | A | adapt |  |
| 4 | should load settings directly when visiting URL | A | adapt |  |
| 5 | should load setup directly via wildcard when visiting URL (no prior mount path) | A | adapt |  |
| 6 | should navigate to wildcard, go back, then navigate to settings | A | adapt |  |

### `react-router/test/base/tests/e2e/specs/redirect-params.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/redirect-params-test.gts` · default tier A · default status port

`<Navigate>` → `Route#redirect`.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | Tabs with catch-all Navigate redirect › should have correct params after redirect then tab navigation | A | done |  |
| 2 | Tabs with catch-all Navigate redirect › should have correct params after redirect then button navigation | A | done |  |
| 3 | Flat outlet with catch-all Navigate redirect › should have correct params after redirect then navigation to parameterized route | A | done |  |
| 4 | Flat outlet with catch-all Navigate redirect › should have correct params for multiple different parameterized navigations after redirect | A | done |  |

### `react-router/test/base/tests/e2e/specs/refs.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/refs-test.gts` · default tier A · default status adapt

`ref` on FC/class → element modifiers on generated and hand-written components.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | /refs, when ref is used on an FC, className should be added to ionic component | A | adapt |  |
| 2 | /refs/class, when ref is used on a Class, className should be added to ionic component | A | adapt |  |

### `react-router/test/base/tests/e2e/specs/relative-paths.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/relative-paths-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should navigate to the relative paths home page | A | done | Route defined as nested route in `Router.map`. |
| 2 | should navigate to Page A (defined with absolute path) | A | done |  |
| 3 | should navigate to Page B (defined with relative path - no leading slash) | A | done | Route defined as nested route in `Router.map`. |
| 4 | should navigate directly to Page B via URL | A | done |  |
| 5 | should navigate to Page B and back | A | done |  |
| 6 | should render catch-all * route for unknown paths via navigation | A | done | `*path` route. |
| 7 | should render catch-all * route for unknown paths via direct URL | A | done | `*path` route. |
| 8 | should navigate to catch-all and back to home | A | done | `*path` route. |

### `react-router/test/base/tests/e2e/specs/replace-actions.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/replace-actions-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | /replace-action > Goto Page2 > Goto Page3 > Browser Back > Page1 should be visible and Page2 should be gone | A | done |  |
| 2 | /replace-action > Goto Page2 > Goto Page3 > Browser Back > Browser Forward > Page3 should be visible | A | done |  |

### `react-router/test/base/tests/e2e/specs/root-splat-tabs.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/root-splat-tabs-test.gts` · default tier A · default status port

React Router's `<Link to>` → `<IonRouterLink @routerLink>` (see nested-tabs-relative-links).

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should navigate to tab1 by default when visiting /root-splat-tabs | A | done |  |
| 2 | should load tab1 when directly visiting /root-splat-tabs/tab1 | A | done |  |
| 3 | should load Page A when directly visiting /root-splat-tabs/tab1/page-a | A | done |  |
| 4 | should navigate to Page A via relative link | A | done |  |
| 5 | should navigate to Page A via absolute link | A | done |  |
| 6 | should have correct href for relative link | A | done |  |
| 7 | should navigate between tabs correctly | A | done |  |
| 8 | should navigate to Page A and back to Tab 1 | A | done |  |

### `react-router/test/base/tests/e2e/specs/route-context-shape.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/route-context-shape-test.gts` · default tier A · default status n/a

Asserts the shape of React Router's internal route context.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should produce valid constructed context shape at root outlet level | — | n/a |  |
| 2 | should produce valid constructed context shape at nested level with params | — | n/a |  |

### `react-router/test/base/tests/e2e/specs/routing.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/routing-test.gts` · default tier A · default status port

The main suite. `PropsTest` → tracked state on the parent passed through a service.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | / > Details 1, the details screen should appear | A | done |  |
| 2 | / > Details 1 > Back, should go back to home | A | done |  |
| 3 | / > Details 1 > Settings Tab > Home Tab, should go back to details 1 on home tab | A | done |  |
| 4 | / > Details 1 > Settings Tab > Home Tab > Home Tab, should go back to home | A | done |  |
| 5 | When going directly to /tabs, it should load home page | A | done |  |
| 6 | When going directly to /tabs/home, it should load home page | A | done |  |
| 7 | When going directly to /tabs/settings, it should load settings page | A | done |  |
| 8 | Home Details 1 > Settings Tab > Home Tab, details 1 page should still be active | A | done |  |
| 9 | / > Home Details 1+2+3 > Settings Tab > Setting Details 1+2+3 > Home Tab > Back * 3 > Settings Tab > Back * 3, should be at settings page | A | done |  |
| 10 | / > Details 1 with Query Param > Details 2 > Back,  Query param should show on screen | A | done |  |
| 11 | / > Details 1 with Query Param > Settings Tab > Home Tab > Query param should show on screen | A | done |  |
| 12 | Home Details 1 > Home Tab > Details 1 > Home Tab, should be on home page | A | done |  |
| 13 | Home > Session Details Link > Session Details 2 > Back > Back, should be at home page | A | done |  |
| 14 | Tab 3 > Other Page > Back, should be back on Tab 3 | A | done |  |
| 15 | Tab 3 > Other Page, tab page should not flash blank during transition | E | done | needs real animation timing; file: `e2e/specs/routing.spec.ts`; the Other Page link is clicked through `filter({ visible: true })`, since the menu holds a second one |
| 16 | Home > Other Page, tab page should not flash blank during transition | E | done | needs real animation timing; file: `e2e/specs/routing.spec.ts`; the Other Page link is clicked through `filter({ visible: true })`, since the menu holds a second one |
| 17 | / > Menu > Favorites > Menu > Tabs, should be back on Home | A | done |  |
| 18 | / > Session Details > Details 2 > Details 3 > Browser Back * 3, should be back on home | A | done |  |
| 19 | / > Details 1 > Details 2 > Details 3 > Settings Tab > Home Tab > Browser Back, should be back on home | A | done |  |
| 20 | / > Details 1 > Details 2 > Details 3 > Browser Back > Back > Back, should be back on home | A | done |  |
| 21 | / > Details 1 > Details 2 > Details 3 > Browser Back > Browser Forward, should be back on Details 3 | A | done |  |
| 22 | / > Details 1 > Settings Details 1 > Browser Back > Browser Forward, should show Settings Details 1 | A | done |  |
| 23 | when props get passed into a route render, the component should update | A | done | Parent state reaches the page through `@controller`/service; assert it updates. |
| 24 | /routing/asdf, when accessing a route not defined from root outlet, should show not found page | A | done |  |
| 25 | /tabs/home > Details 1 on settings > Home Tab, should be back on home page | A | done |  |
| 26 | / > Details 1 on settings > Back > Settings Tab, should be on setting home | A | done |  |
| 27 | /routing/tabs/redirect > Should be on settings page > Home Tab > Should be on home page | A | done |  |
| 28 | /routing/ > Details 1 > Details 2 > Details 3 > Back > Settings Tab > Home Tab > Should be at details 2 page | A | done |  |
| 29 | /routing/tabs/home Menu > Favorites > Menu > Home with redirect, Home page should be visible, and Favorites should be hidden | A | done |  |
| 30 | /routing/tabs/home Menu > Favorites > Menu > Home with router, Home page should be visible, and Favorites should be hidden | A | done |  |
| 31 | should show back button when going back to a pushed page | A | done |  |
| 32 | should mount new view item instances of parameterized routes | A | done |  |
| 33 | should complete chained Navigate redirects from root to /routing/tabs/home | A | done |  |
| 34 | Details 1 with Query Params > pop a same-URL history entry, should stay on details 1 | A | done |  |
| 35 | Details 1 > Settings Details 1 > Back > Settings Tab > pop a same-URL history entry, should stay on settings | A | done |  |

### `react-router/test/base/tests/e2e/specs/search-params.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/search-params-test.gts` · default tier A · default status port

Query params are declared on controllers in Ember.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should navigate when adding search params to the same path | A | done |  |
| 2 | should navigate when changing search params on the same path | A | done |  |
| 3 | should navigate when removing search params from the same path | A | done |  |
| 4 | should restore search params when navigating back from another page | A | done |  |
| 5 | should support back through multiple search param changes | A | done |  |

### `react-router/test/base/tests/e2e/specs/shadow-matchroutes.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/shadow-matchroutes-test.gts` · default tier A · default status adapt

React Router `matchRoutes` shadowing; ported as "absolute and nested routes resolve to the right outlet".

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should match absolute routes at root outlet | A | adapt |  |
| 2 | should match relative routes in nested outlet | A | adapt |  |
| 3 | should match routes after tab switch | A | adapt |  |
| 4 | should match routes after switching tabs back | A | adapt |  |

### `react-router/test/base/tests/e2e/specs/stale-view-cleanup.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/stale-view-cleanup-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should clean up stale non-IonPage view after navigating to another non-IonPage view | A | done |  |

### `react-router/test/base/tests/e2e/specs/tab-context.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/tab-context-test.gts` · default tier A · default status port

`IonTabsContext.selectTab` → yielded `tabs.selectTab`.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | /tab-context > Go to tab2 > should be on tab2 | A | done |  |
| 2 | /tab-context/tab1 > Go to tab1 > should be on tab1 | A | done |  |

### `react-router/test/base/tests/e2e/specs/tab-history-isolation.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/tab-history-isolation-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should NOT navigate back to previous tab when using back button after tab bar switch | A | done |  |
| 2 | should NOT allow back navigation through multiple tab switches | A | done |  |
| 3 | should navigate back within the same tab when using back button | A | done |  |
| 4 | should only navigate back within current tab after switching tabs and navigating | A | done |  |
| 5 | should preserve tab history when switching away and back | A | done |  |
| 6 | should have no back navigation when first visiting a tab | A | done |  |
| 7 | should preserve tab context through browser back from detail page within a tab | A | done |  |
| 8 | should handle browser forward after browser back within a tab | A | done |  |
| 9 | should preserve per-tab history when using browser back after navigating within a tab and switching tabs | A | done |  |

### `react-router/test/base/tests/e2e/specs/tab-search-params.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/tab-search-params-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should preserve query params when navigating to a tab for the first time | A | done |  |
| 2 | should preserve query params when switching to another tab | A | done |  |
| 3 | should preserve query params when switching back to a previously visited tab | A | done |  |
| 4 | should preserve query params when clicking the already active tab | A | done |  |

### `react-router/test/base/tests/e2e/specs/tabs.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/tabs-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should return to previous tab instance when using the ion-back-button | A | done |  |
| 2 | should hide /tabs views when navigating to /tabs-secondary (segment-aware scope) | A | done |  |
| 3 | should return to correct view and url when going back from child page after switching tabs | A | done |  |

### `react-router/test/base/tests/e2e/specs/tail-slice-ambiguity.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/tail-slice-ambiguity-test.gts` · default tier A · default status adapt

React-specific path slicing; ported as wildcard scenarios.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should show details page for /details/:id | A | adapt |  |
| 2 | should show catch-all when path has extra segments before details | A | adapt |  |
| 3 | should show catch-all for ambiguous path on direct navigation | A | adapt |  |
| 4 | should correctly navigate: details → list → ambiguous → back to list | A | adapt |  |

### `react-router/test/base/tests/e2e/specs/transition-unmount-guard.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/transition-unmount-guard-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should handle unmount during non-animated tab switch without errors | E | done | needs real animation timing; file: `e2e/specs/transition-unmount-guard.spec.ts`; also fails on a `pageerror`, as Cypress fails on an uncaught exception |
| 2 | should recover cleanly after unmount during transition and re-navigate to tabs | A | done |  |
| 3 | should handle rapid repeated tab switches followed by unmount | A | done |  |

### `react-router/test/base/tests/e2e/specs/wildcard-no-heuristic.cy.js`

Target: `packages/ionic-ember-router/tests/acceptance/wildcard-no-heuristic-test.gts` · default tier A · default status adapt

React-specific; ported as wildcard scenarios.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should navigate to "page" specific route | A | adapt |  |
| 2 | should navigate to "ab" specific route | A | adapt |  |
| 3 | should navigate to "page2" via wildcard (not confused with "page" route) | A | adapt |  |
| 4 | should navigate to "abc" via wildcard (not confused with "ab" route) | A | adapt |  |
| 5 | should navigate to "pager" via wildcard (not confused with "page" route) | A | adapt |  |
| 6 | should navigate to "unknown" via wildcard | A | adapt |  |
| 7 | should load "page2" directly via wildcard on URL visit | A | adapt |  |
| 8 | should load "abc" directly via wildcard on URL visit | A | adapt |  |
| 9 | should load "page" directly as specific route on URL visit | A | adapt |  |
| 10 | should navigate to wildcard, go back, then navigate to specific route | A | adapt |  |

### `react-router/test/base/tests/e2e/playwright/browser-forward-ionpage-outlet.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/browser-forward-ionpage-outlet-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | modal-aria-hidden page should be visible after back then forward (no animations) | E | done | needs real animation timing; file: `e2e/specs/browser-forward-ionpage-outlet.spec.ts` |
| 2 | nested-outlet2 home should be visible after back then forward (no animations) | E | done | needs real animation timing; file: `e2e/specs/browser-forward-ionpage-outlet.spec.ts` |
| 3 | modal-aria-hidden page should be visible after back then forward (with animations) | E | done | needs real animation timing; file: `e2e/specs/browser-forward-ionpage-outlet.spec.ts` |

### `react-router/test/base/tests/e2e/playwright/content-change-navigation.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/content-change-navigation-test.gts` · default tier A · default status port

Merged into the same file as the Cypress port.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | clearing content then navigating away should preserve cleared state on revisit | A | done |  |
| 2 | browser back should preserve React state of the leaving view | A | done | Component state (tracked field) of the leaving view. |
| 3 | browser back on non-parameterized route with animations should show entering page | E | done | needs real animation timing; file: `e2e/specs/content-change-navigation.spec.ts` |
| 4 | browser forward should restore list view after back | A | done |  |

### `react-router/test/base/tests/e2e/playwright/direction-none-lifecycle.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/direction-none-lifecycle-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should fire enter and leave events on a routerDirection="none" navigation | A | done |  |
| 2 | should fire the same events for a forward navigation | A | done |  |

### `react-router/test/base/tests/e2e/playwright/disabled-button.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/disabled-button-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | disabled={false} should not render a disabled attribute | A | done |  |
| 2 | disabled={true} should render a disabled, non-interactive button | A | done |  |
| 3 | aria-expanded={false} should be preserved (meaningful, not a boolean attribute) | A | done |  |
| 4 | toggling disabled false -> true should disable the button | A | done |  |

### `react-router/test/base/tests/e2e/playwright/hidden-view-renders.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/hidden-view-renders-test.gts` · default tier A · default status adapt

Render counts → a `{{this.countRender}}` helper call in each page; assert hidden pages do not re-run it.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should not re-render pages that read useParams when switching tabs | A | adapt |  |
| 2 | should re-render a hidden page that reads useIonRouter once per navigation | A | adapt |  |
| 3 | should render the shown page once when its route match changes | A | adapt |  |

### `react-router/test/base/tests/e2e/playwright/index-sibling.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/index-sibling-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | keeps the home page mounted behind a pushed sibling | A | done |  |
| 2 | restores the same home page with its state on back | A | done |  |

### `react-router/test/base/tests/e2e/playwright/ionpage-swipe-back.spec.ts`

Target: `e2e/specs/ionpage-swipe-back.spec.ts` · default tier E · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | section-a content should be visible during swipe-back from section-b | E | done | pointer gesture |
| 2 | should abort swipe-back and stay on section-b | E | done | pointer gesture |

### `react-router/test/base/tests/e2e/playwright/navigate-root.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/navigate-root-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | clears navigation stack and unmounts previous views | A | done |  |

### `react-router/test/base/tests/e2e/playwright/nested-outlet-animation.spec.ts`

Target: `e2e/specs/nested-outlet-animation.spec.ts` · default tier E · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | MD mode: back with direction="back" from nested outlet to parent should animate | E | done | needs real animation timing |
| 2 | iOS mode: back with direction="back" from nested outlet to parent should animate | E | done | needs real animation timing |
| 3 | MD mode: IonBackButton within nested outlet should animate | E | done | needs real animation timing |
| 4 | iOS mode: IonBackButton within nested outlet should animate | E | done | needs real animation timing |

### `react-router/test/base/tests/e2e/playwright/nested-outlet2-revisit.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/nested-outlet2-revisit-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | back button should appear on second forward navigation (no animations) | E | done | needs real animation timing; file: `e2e/specs/nested-outlet2-revisit.spec.ts` |
| 2 | back button should appear on second forward navigation (with animations) | E | done | needs real animation timing; file: `e2e/specs/nested-outlet2-revisit.spec.ts` |
| 3 | should load list page on second forward navigation from welcome | A | done |  |

### `react-router/test/base/tests/e2e/playwright/nested-params.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/nested-params-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should not infinite loop when revisiting a parameterized route after visiting a different param | A | done |  |
| 2 | should not duplicate the details page while switching params | A | done |  |

### `react-router/test/base/tests/e2e/playwright/outlet-unmount-before-ready.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/outlet-unmount-before-ready-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should not throw when an ionPage outlet unmounts before it is ready | A | done |  |

### `react-router/test/base/tests/e2e/playwright/overlays.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/overlays-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should remove the overlay when going back to the previous route | A | done |  |
| 2 | should remove the overlay when pushing to a new route | A | done |  |
| 3 | should remove the overlay when replacing the route | A | done |  |
| 4 | should hide the page after a modal with an IonPage was dismissed | A | done |  |
| 5 | should navigate within ${name} inside a modal | A | done | Parameterized over modal and popover. |

### `react-router/test/base/tests/e2e/playwright/param-swipe-back.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/param-swipe-back-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | Repro A: browser back through param routes with non-param in between | A | done |  |
| 2 | Repro A: swipe back through param routes with non-param in between | E | done | pointer gesture; file: `e2e/specs/param-swipe-back.spec.ts` |
| 3 | Repro B: browser back after replace + parameterized details route | A | done |  |
| 4 | Repro B: swipe back after replace + parameterized details route | E | done | pointer gesture; file: `e2e/specs/param-swipe-back.spec.ts` |

### `react-router/test/base/tests/e2e/playwright/props-update.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/props-update-test.gts` · default tier A · default status adapt

`<Routes>` wrapping variants do not exist; one test: parent tracked state reaches a mounted child page.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | routes wrapped in <Routes> should update child props on parent state change | A | adapt |  |
| 2 | routes as direct children should update child props on parent state change | A | adapt |  |

### `react-router/test/base/tests/e2e/playwright/redirect-params.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/redirect-params-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should redirect to home when navigating to a non-existing route covered by catch-all | A | done |  |

### `react-router/test/base/tests/e2e/playwright/replace-history.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/replace-history-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | replace should not create duplicate history entries with browser back | A | done |  |
| 2 | ionic back button after replace should not create duplicate history entries | A | done |  |
| 3 | browser forward should work after going back from replaced page | A | done |  |
| 4 | ionRouter.push with replace should not create duplicate history entries | A | done |  |
| 5 | revisiting a navigate-replace redirect after back should keep target page mounted | A | done |  |
| 6 | replace should not create duplicate history entries with animations | E | done | needs real animation timing; file: `e2e/specs/replace-history.spec.ts` |

### `react-router/test/base/tests/e2e/playwright/replace-params.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/replace-params-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | replaced views with params should be unmounted and fresh on revisit | A | done |  |
| 2 | should keep the old view mounted and show a fresh one when the old params are still in history | A | done |  |
| 3 | simple replace chain should clean up replaced views | A | done |  |

### `react-router/test/base/tests/e2e/playwright/replace-sibling.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/replace-sibling-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should keep the page that pushed the replaced page mounted | A | done |  |
| 2 | should keep every sibling in the back history mounted, not just the previous page | A | done |  |
| 3 | should keep a parameterized sibling mounted while later params replace each other | A | done |  |
| 4 | should keep the page behind a redirect mounted while it is in the back history | A | done |  |
| 5 | should hide the page behind a two-hop redirect and keep it mounted | A | done |  |
| 6 | should unmount the page behind a redirect once it is out of the back history | A | done |  |
| 7 | should swipe back to the page behind a replaced page | E | done | pointer gesture; file: `e2e/specs/replace-sibling.spec.ts` |

### `react-router/test/base/tests/e2e/playwright/replace-to-existing.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/replace-to-existing-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | replace navigate to a page already in location history should succeed | A | done |  |

### `react-router/test/base/tests/e2e/playwright/root-splat-sibling.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/root-splat-sibling-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | keeps the root splat tabs mounted behind a pushed sibling | A | done |  |
| 2 | reveals the same tabs page with its state on back | A | done |  |
| 3 | reveals the tabs page while swiping back | E | done | pointer gesture; file: `e2e/specs/root-splat-sibling.spec.ts`; React's root `/*` route becomes a route at `/` with the tab routes nested; same URLs and outlets |
| 4 | keeps a bare "*" container mounted and restores it on back | A | done | Ember has one spelling of the container (a `path: ''` parent route); runs the same flow. |
| 5 | leaves the revealed container routable through its tab bar | A | done |  |

### `react-router/test/base/tests/e2e/playwright/router-link-modifier-click.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/router-link-modifier-click-test.gts` · default tier A · default status port

Synthetic `click` with `metaKey`/`ctrlKey`/`shiftKey`.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | normal click should trigger SPA navigation | A | done |  |
| 2 | meta+click should not trigger SPA navigation on the current page | A | done |  |
| 3 | ctrl+click should not trigger SPA navigation on the current page | A | done |  |
| 4 | shift+click should not trigger SPA navigation on the current page | A | done |  |

### `react-router/test/base/tests/e2e/playwright/routing.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/routing-test.gts` · default tier A · default status port

Same scenarios as the Cypress file; one Ember file covers both.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | / > Details 1, the details screen should appear | A | done |  |
| 2 | / > Details 1 > Back, should go back to home | A | done |  |
| 3 | / > Details 1 > Settings Tab > Home Tab, should go back to details 1 on home tab | A | done |  |
| 4 | / > Details 1 > Settings Tab > Home Tab > Home Tab, should go back to home | A | done |  |
| 5 | When going directly to /tabs, it should load home page | A | done |  |
| 6 | When going directly to /tabs/home, it should load home page | A | done |  |
| 7 | When going directly to /tabs/settings, it should load settings page | A | done |  |
| 8 | Home Details 1 > Settings Tab > Home Tab, details 1 page should still be active | A | done |  |
| 9 | / > Home Details 1+2+3 > Settings Tab > Setting Details 1+2+3 > Home Tab > Back * 3 > Settings Tab > Back * 3, should be at settings page | A | done |  |
| 10 | / > Details 1 with Query Param > Details 2 > Back, Query param should show on screen | A | done |  |
| 11 | / > Details 1 with Query Param > Settings Tab > Home Tab > Query param should show on screen | A | done |  |
| 12 | Home Details 1 > Home Tab > Details 1 > Home Tab, should be on home page | A | done |  |
| 13 | Home > Session Details Link > Session Details 2 > Back > Back, should be at home page | A | done |  |
| 14 | Tab 3 > Other Page > Back, should be back on Tab 3 | A | done |  |
| 15 | / > Menu > Favorites > Menu > Tabs, should be back on Home | A | done |  |
| 16 | / > Session Details > Details 2 > Details 3 > Browser Back * 3, should be back on home | A | done |  |
| 17 | / > Details 1 > Details 2 > Details 3 > Settings Tab > Home Tab > Browser Back, should be back on home | A | done |  |
| 18 | / > Details 1 > Details 2 > Details 3 > Browser Back > Back > Back, should be back on home | A | done |  |
| 19 | / > Details 1 > Details 2 > Details 3 > Browser Back > Browser Forward, should be back on Details 3 | A | done |  |
| 20 | / > Details 1 > Settings Details 1 > Browser Back > Browser Forward, should show Settings Details 1 | A | done |  |
| 21 | when props get passed into a route render, the component should update | A | done |  |
| 22 | /routing/asdf, when accessing a route not defined from root outlet, should show not found page | A | done |  |
| 23 | /tabs/home > Details 1 on settings > Home Tab, should be back on home page | A | done |  |
| 24 | / > Details 1 on settings > Back > Settings Tab, should be on setting home | A | done |  |
| 25 | /routing/tabs/redirect > Should be on settings page > Home Tab > Should be on home page | A | done |  |
| 26 | /routing/ > Details 1 > Details 2 > Details 3 > Back > Settings Tab > Home Tab > Should be at details 2 page | A | done |  |
| 27 | /routing/tabs/home Menu > Favorites > Menu > Home with redirect, Home page should be visible, and Favorites should be hidden | A | done |  |
| 28 | /routing/tabs/home Menu > Favorites > Menu > Home with router, Home page should be visible, and Favorites should be hidden | A | done |  |
| 29 | should remove pages that left the history when a menu link opens tabs | A | done |  |
| 30 | should show back button when going back to a pushed page | A | done |  |
| 31 | should mount new view item instances of parameterized routes | A | done |  |
| 32 | should complete chained Navigate redirects from root to /routing/tabs/home | A | done |  |

### `react-router/test/base/tests/e2e/playwright/splat-sibling.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/splat-sibling-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | keeps the splat page mounted behind a pushed sibling | A | done |  |
| 2 | restores the same splat page with its state on back | A | done |  |
| 3 | reveals the splat page while swiping back | E | done | pointer gesture; file: `e2e/specs/splat-sibling.spec.ts`; Ember's `*path` needs a segment, so the outlet's index renders the splat page too |

### `react-router/test/base/tests/e2e/playwright/stale-register.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/stale-register-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should show the join page after each logout | A | done |  |

### `react-router/test/base/tests/e2e/playwright/suspense-outlet.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/suspense-outlet-test.gts` · default tier A · default status adapt

React Suspense → Ember loading and error substates around a tab route.

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should not crash when navigating to Suspense-wrapped tab via in-app navigation | A | adapt |  |
| 2 | should render content index inside Suspense-wrapped outlet | A | adapt |  |
| 3 | should navigate to a known item inside Suspense-wrapped outlet | A | adapt |  |
| 4 | should navigate to an unknown item and show error page without crashing | A | adapt |  |
| 5 | should navigate back from error page to content index | A | adapt |  |
| 6 | should direct-link to not-found item page without crashing | A | adapt |  |

### `react-router/test/base/tests/e2e/playwright/swipe-to-go-back.spec.ts`

Target: `e2e/specs/swipe-to-go-back.spec.ts` · default tier E · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should swipe and abort | E | done | pointer gesture |
| 2 | should swipe and go back | E | done | pointer gesture |
| 3 | should render details page when navigating directly to nested route | E | done |  |
| 4 | should swipe and abort within a tab | E | done | pointer gesture |
| 5 | should swipe and go back within a tab | E | done | pointer gesture |
| 6 | should swipe and go back to correct tab after switching tabs | E | done | pointer gesture |
| 7 | should be able to swipe back from child tab page after visiting | E | done | pointer gesture |
| 8 | should not swipe to go back to the same view you are on | E | done | pointer gesture |
| 9 | should not hide a parameterized page when swiping and aborting | E | done | pointer gesture |
| 10 | should keep correct view visible after swipe-back completes then abort on previous page | E | done | pointer gesture |
| 11 | should handle multiple consecutive swipe aborts without hiding current page | E | done | pointer gesture |
| 12 | should not swipe back when swipeGesture is false | E | done | pointer gesture |
| 13 | should swipe and abort | E | done | pointer gesture |
| 14 | should swipe and go back | E | done | pointer gesture |

### `react-router/test/base/tests/e2e/playwright/tab-lifecycle.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/tab-lifecycle-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | ionViewDidLeave should fire on active tab child page when navigating away from tabs | A | done |  |
| 2 | ionViewDidLeave should fire on active tab child page when navigating from non-default tab | A | done |  |
| 3 | ionViewDidEnter should fire on tab child page when navigating back to tabs | A | done |  |
| 4 | should fire enter and leave events when switching tabs | A | done |  |
| 5 | should fire enter and leave events when switching back to a visited tab | A | done |  |
| 6 | should not duplicate the tab page in the DOM while returning to the tabs | A | done |  |

### `react-router/test/base/tests/e2e/playwright/tabs.spec.ts`

Target: `packages/ionic-ember-router/tests/acceptance/tabs-test.gts` · default tier A · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | should return to previous tab instance when using the ion-back-button | A | done |  |
| 2 | should hide /tabs views when navigating to /tabs-secondary (segment-aware scope) | A | done |  |
| 3 | browser back from preserved child page should sync URL and display | A | done |  |
| 4 | should show home page after cross-tab nav then immediate tab click | A | done |  |
| 5 | back button defaultHref should work on direct deep-link load of tab child page | A | done |  |
| 6 | should return to correct view and url when going back from child page after switching tabs | A | done |  |

### `react-router/test/base/tests/e2e/playwright/transition-flash.spec.ts`

Target: `e2e/specs/transition-flash.spec.ts` · default tier E · default status port

| # | Source test | Tier | Status | Note |
| --- | --- | --- | --- | --- |
| 1 | Tab 3 > Other Page: tab page should not flash blank during transition | E | done | needs real animation timing |
| 2 | Home > Other Page: tab page should not flash blank during transition | E | done | needs real animation timing |
| 3 | Forward transition should animate (ion-page-invisible lifecycle) | E | done | needs real animation timing |
| 4 | Swipe-to-go-back forward push should animate | E | done | needs real animation timing |


## Part 2 — `@ionic/vue` (secondary)

Vue's suite overlaps React's heavily. Port a Vue file when it covers something React's does not (controllers,
`v-model`, position-based history, hardware back button, the Vue-only router methods). Files marked
"covered by React port" need no separate tests; read them once for extra assertions. Test names are listed for
the files to port; use them verbatim, under `module('vue | <file>')`.

### `vue/test/base/tests/unit/deprecations.spec.ts` (2 tests)

Target: `—` · tier — · n/a · Vue deprecation warnings.

### `vue/test/base/tests/unit/hash-history.spec.ts` (4 tests)

Target: `e2e/specs/vue/hash-history.spec.ts` · tier E · port · Needs a demo-app build with `locationType: hash`.

- mounts an outlet and renders the initial route
- navigates between routes via push and back
- preserves percent-encoded query values without double decoding
- supports query objects on push

### `vue/test/base/tests/unit/hooks.spec.ts` (5 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/use-ion-router-test.gts` · tier A · port · `replace`, `forward`, `navigate`, `canGoBack(deep)`.

- should correctly navigate back
- should correctly navigate forward
- should correctly push a page
- should correctly replace a page
- should correctly navigate

### `vue/test/base/tests/unit/lifecycle.spec.ts` (2 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/lifecycle-test.gts` · tier A · port

- Triggers lifecycle events
- should fire lifecycle events on inner tab page

### `vue/test/base/tests/unit/memory.spec.ts` (5 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/memory-history-test.gts` · tier A · port · MemoryHistoryAdapter.

- should not error when going back with memory router
- round-trips multi-step go() across memory history
- tapping the active tab › should return to the tab root from a child page
- tapping the active tab › should return to the tab root when the app started on a child page
- tapping the active tab › should replace the child page entry rather than push over it

### `vue/test/base/tests/unit/page.spec.ts` (3 tests)

Target: `packages/ionic-ember/tests/integration/ion-page-test.gts` · tier Q · port

- should add ion-page class
- should preserve custom classes
- should not re-add ion-page-invisible when setting the class

### `vue/test/base/tests/unit/param-routes.spec.ts` (3 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/param-routes-test.gts` · tier A · port

- catch-all routes mount distinct view items per path
- parameterized routes do not reuse view items across params
- optional parameter routes resolve both with and without the param

### `vue/test/base/tests/unit/router-outlet.spec.ts` (2 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/router-outlet-test.gts` · tier A · port

- should have an animation duration of 0 if replacing without an explicit animation
- should have an animation duration of null if replacing with an explicit animation

### `vue/test/base/tests/unit/routing.spec.ts` (40 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/routing-test.gts` · tier A · port · Port only cases without a React twin; mark the twins `skip-duplicate` in the file header.

- should pass no props
- should pass route props as an object
- should pass route props as a function
- should pass route params as props
- should call vue router hooks properly
- should show correct view when replacing
- should show the latest props passed to a route
- should call the props function again when params change
- should update props on a parameterized url
- should fire guard written in a component
- should run beforeRouteEnter next() callback with the component instance
- canGoBack() should return the correct value
- canGoBack() should return the correct value when using router.go
- should not mount intermediary components when delta is 1
- should unmount intermediary components when using router.go
- should keep the previous page when pushing after a guard blocks going back
- should keep canGoBack accurate after a guard blocks a programmatic back
- should not apply a cancelled back navigation to the navigation that replaced it
- should not reuse the previous route after a guard blocks a back button navigation
- should keep the route params of a navigation that replaced a cancelled one
- should not apply the params of a blocked replace to the next navigation
- should not apply a cancelled navigation to a later one with the same target
- should discard the staged params when the blocked route redirects
- should discard the staged params when the blocked href has a spaced query
- should show the correct view after a guard rejects instead of returning false
- should show the redirect target when a guard redirects a browser back
- should show the redirect target when a guard redirects a back button navigation
- should go back normally after a guard redirects a browser back
- should show the redirect target when a leave guard redirects a browser back
- should show the redirect target when a leave guard redirects a back button navigation
- should not apply the params of a guard redirected navigation to the redirect target
- should keep the params of a navigation redirected by a route record
- should not apply the params when a guard redirects after a route record
- should not apply the params when a guard redirects to the current page
- should log a guard error when the app has no error handler of its own
- should not log a guard error when the app registers its own handler
- should log a guard error again once the app removes its handler
- should keep the tab params of a tab change that replaced a cancelled push
- should keep the delta of a back navigation that replaced a cancelled one
- should keep the delta of a back navigation that a cancelled push shares a path with

### `vue/test/base/tests/unit/tab-bar.spec.ts` (2 tests)

Target: `packages/ionic-ember/tests/integration/ion-tab-bar-test.gts` · tier Q · port

- should not fail on non tab button elements
- should set up tab state when used standalone, without ion-tabs

### `vue/test/base/tests/unit/tabs-single-outlet.spec.ts` (1 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/tabs-test.gts` · tier A · port

- does not throw when navigating across tabs and sub-pages

### `vue/test/base/tests/unit/tabs.spec.ts` (4 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/tabs-test.gts` · tier A · port

- should emit will change and did change events when changing tab
- should not emit will change and did change events when going to same tab again
- should not emit will change and did change events when going to a non tabs page
- should not emit will change and did change events when going to child tab page

### `vue/test/base/tests/e2e/specs/hbb.cy.js` (3 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/hardware-back-button-test.gts` · tier A · port · Dispatch `backbutton` on `document`; needs `hardwareBackButton: true` config.

- should correctly go back to Tab 1
- should correctly go back to the root tab from child pages
- should correctly go back to the root tab after switching pages _(skipped upstream)_

### `vue/test/base/tests/e2e/specs/icons.cy.js` (3 tests)

Target: `—` · tier — · covered by React port · Same as React icons.

### `vue/test/base/tests/e2e/specs/inputs.cy.js` (7 tests)

Target: `packages/ionic-ember/tests/integration/inputs-test.gts` · tier Q · port · `v-model` cases → `@onUpdate`.

- should have default value
- should set/reset values
- should reflect props when component has a default value
- updating text input refs › typing into input should update ref
- updating text input refs › typing into input-otp should update ref
- updating text input refs › typing into searchbar should update ref
- updating text input refs › typing into textarea should update ref

### `vue/test/base/tests/e2e/specs/lifecycle.cy.js` (4 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/lifecycle-test.gts` · tier A · port

- should fire lifecycle events when navigating to and from a page
- should fire lifecycle events when landed on directly
- should fire lifecycle events when navigating to and from a page - setup
- should fire lifecycle events when landed on directly - setup

### `vue/test/base/tests/e2e/specs/modal-multiple-children.cy.js` (1 tests)

Target: `—` · tier — · covered by React port · Same as React IonModal multiple children.

### `vue/test/base/tests/e2e/specs/navigation.cy.js` (2 tests)

Target: `packages/ionic-ember/tests/integration/ion-nav-test.gts` · tier Q · port

- should push a page with props
- nav should support kebab-case root-params

### `vue/test/base/tests/e2e/specs/nested.cy.js` (4 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/nested-test.gts` · tier A · port

- should go to second page
- should go back to first page
- should go navigate across nested outlet contexts
- Nested - Replace › should replace a route but still be able to go back to main outlet

### `vue/test/base/tests/e2e/specs/overlays-keep-contents-mounted.cy.js` (8 tests)

Target: `—` · tier — · covered by React port · Same as React KeepContentsMounted.

### `vue/test/base/tests/e2e/specs/overlays.cy.js` (23 tests)

Target: `packages/ionic-ember/tests/integration/overlays/controllers-test.gts` · tier Q · port · Controller API (`modalController.create({component})`), which React does not export.

- should open and close ion-alert via controller
- should open and close ion-action-sheet via controller
- should open and close ion-loading via controller
- should open and close ion-modal via controller
- should open and close ion-popover via controller
- should open and close ion-toast via controller
- should open and close ion-alert via component
- should open and close ion-action-sheet via component
- should open and close ion-loading via component
- should open and close ion-modal via component
- should open and close ion-popover via component
- should open and close ion-toast via component
- should pass props to modal via controller
- should pass props to modal via component
- should pass props to popover via controller
- should pass props to popover via component
- should only open one instance at a time when props change quickly on component
- should fire lifecycle events on overlays
- should fire long-form lifecycle events on overlays
- should fire lifecycle events on controller overlays
- should fire long-form lifecycle events on controller overlays
- should unmount modal via component
- should unmount modal via controller

### `vue/test/base/tests/e2e/specs/routing.cy.js` (29 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/routing-test.gts` · tier A · port · Guards → `routeWillChange` abort/redirect.

- should go to sibling page
- should set query params and keep view in stack
- should go back home
- should go back home with default href
- should show back button
- should navigate to multiple pages that match the same parameterized route
- should handle parameterized urls properly
- should show correct view when navigating back from parameterized page to query string page
- should work properly with async navigation guards
- should correctly replace route in a component
- should show correct view when navigating between parameter urls
- should select correct leaving view when navigating between parameter urls
- should not show ion-back-button when replacing to root page
- should push a new instance of a parameterized page so there is a transition
- should select correct view when using router.go()
- should select correct view when traversing backward and forward through history
- should create new stack items when going back then pushing pages
- should properly go back using ion-back-button after using router.go()
- should unmount views skipped over by using router.go with a negative value
- should choose correct view when navigating back
- should correctly replace a route after popping
- should correctly show pages after going back to defaultHref page
- should correctly update location history after rewriting past state
- should correctly update location history after setting root state
- Routing - Swipe to Go Back › should swipe and abort
- Routing - Swipe to Go Back › should swipe and complete
- Routing - Swipe to Go Back › should not swipe back when swipeGesture is false
- Routing - Swipe to Go Back › swipe to go back should work when using router.go() _(skipped upstream)_
- Routing - Swipe to Go Back › should be activatable when router-link is used on an item without the button property

### `vue/test/base/tests/e2e/specs/select.cy.js` (1 tests)

Target: `packages/ionic-ember/tests/integration/inputs-test.gts` · tier Q · port

- should open a popover overlay interface

### `vue/test/base/tests/e2e/specs/tabs-search-params.cy.js` (6 tests)

Target: `—` · tier — · covered by React port · Same as React tab-search-params.

### `vue/test/base/tests/e2e/specs/tabs.cy.js` (38 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/tabs-test.gts` · tier A · port · Port cases without a React twin.

- Similar Route Prefixes › should select the correct tab when routes have similar prefixes
- Similar Route Prefixes › should select the correct tab when navigating via tab buttons
- Similar Route Prefixes › should select the correct tab when directly navigating to home3
- Similar Route Prefixes › With IonRouterOutlet › should go back from child pages
- Similar Route Prefixes › With IonRouterOutlet › should go back to child page when switching tabs
- Similar Route Prefixes › With IonRouterOutlet › should go to correct tab when going back via browser
- Similar Route Prefixes › With IonRouterOutlet › should return to tab root when clicking tab button after going back
- Similar Route Prefixes › With IonRouterOutlet › should return to tab root when clicking tab button
- Similar Route Prefixes › With IonRouterOutlet › should return to tab root after replacing history
- Similar Route Prefixes › With IonRouterOutlet › should be able to create and destroy tabs
- Similar Route Prefixes › With IonRouterOutlet › should go back from a tabs page to a non-tabs page using ion-back-button
- Similar Route Prefixes › With IonRouterOutlet › should properly clear stack when leaving tabs
- Similar Route Prefixes › With IonRouterOutlet › should show tab 1 when redirecting from tab 3
- Similar Route Prefixes › With IonRouterOutlet › should select correct tab after going back
- Similar Route Prefixes › With IonRouterOutlet › should show correct tab when switching between tabbed and non-tabbed contexts
- Similar Route Prefixes › With IonRouterOutlet › should not create a new tabs instance when switching between tabbed and non-tabbed contexts
- Similar Route Prefixes › With IonRouterOutlet › should deselect old tab button when going to a tab that does not have a tab button
- Similar Route Prefixes › With IonRouterOutlet › should return to previous tab instance when using the ion-back-button
- Similar Route Prefixes › With IonRouterOutlet › should return to correct view and url when going back from child page after switching tabs
- Similar Route Prefixes › With IonRouterOutlet › should support dynamic tabs
- Similar Route Prefixes › With IonRouterOutlet › should preserve query string when switching tabs
- Similar Route Prefixes › With IonRouterOutlet › should handle clicking tab multiple times without query string
- Similar Route Prefixes › With IonRouterOutlet › should not unmount tab 1 when leaving tabs context
- Similar Route Prefixes › With IonRouterOutlet › should not error when going back to a tabs view from a non tabs view
- Similar Route Prefixes › With IonRouterOutlet › should properly reset location history when switching tabs after going back
- Similar Route Prefixes › With IonRouterOutlet › should correctly replace a route in a child tab route
- Similar Route Prefixes › With IonRouterOutlet › should go back to the root page after navigating between tab and non tab outlets
- Similar Route Prefixes › With IonRouterOutlet › should correctly go back after changing tabs
- Similar Route Prefixes › With IonRouterOutlet › should correctly perform router.go without errors after navigating into tabs
- Similar Route Prefixes › With IonRouterOutlet › should not error when going back to root tab multiple times
- Similar Route Prefixes › Without IonRouterOutlet › should show correct tab when clicking the tab button
- Similar Route Prefixes › Without IonRouterOutlet › should not change the URL when clicking the tab button
- Similar Route Prefixes › Without IonRouterOutlet › should not navigate away when clicking the selected tab after visiting tabs with a router outlet
- Similar Route Prefixes › Swipe to Go Back › should swipe and go back to home _(skipped upstream)_
- Similar Route Prefixes › Swipe to Go Back › should swipe and abort within a tab
- Similar Route Prefixes › Swipe to Go Back › should swipe and go back within a tab _(skipped upstream)_
- Similar Route Prefixes › Swipe to Go Back › should swipe and go back to correct tab after switching tabs _(skipped upstream)_
- Similar Route Prefixes › Multi Tabs › should navigate to multiple tabs instances

### `vue/test/base/tests/e2e/playwright/animations.spec.ts` (4 tests)

Target: `e2e/specs/vue/animations.spec.ts` · tier E · port

- forward push: leaving page never receives ion-page-hidden mid-transition
- forward push: entering page goes through ion-page-invisible
- back nav triggers a real animation
- swipe-to-go-back: gesture does not corrupt the view stack on partial swipe

### `vue/test/base/tests/e2e/playwright/back-button.spec.ts` (1 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/back-button-test.gts` · tier A · port

- back button inside ion-nav does not affect outer router

### `vue/test/base/tests/e2e/playwright/direction-none-back.spec.ts` (2 tests)

Target: `—` · tier — · covered by React port

### `vue/test/base/tests/e2e/playwright/location-history.spec.ts` (10 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/location-history-test.gts` · tier A · port · Position-based history: back N, forward N, reload.

- first navigation has no back button
- replace removes the previous entry from history
- pop restores the previous page and removes the popped one
- routerDirection=root wipes prior history
- tab info updates when revisiting a tab entry
- clicking active tab returns to that tab root
- switching tabs and back restores deepest page in source tab
- latest navigation is the visible page
- back button visibility tracks canGoBack
- back through deep stack restores intermediate pages in order

### `vue/test/base/tests/e2e/playwright/nested-outlets.spec.ts` (4 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/nested-test.gts` · tier A · port

- navigates within the inner outlet without affecting the outer
- back button in inner outlet returns to the previous inner page
- navigating across nested outlet contexts and back restores the outer
- replacing an inner-outlet route preserves the outer back path

### `vue/test/base/tests/e2e/playwright/replace-direction.spec.ts` (3 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/replace-test.gts` · tier A · port

- forward+replace from initial route preserves forward direction
- forward+replace after a back nav preserves forward direction
- default useIonRouter.replace() should use direction "none"

### `vue/test/base/tests/e2e/playwright/replace-flag.spec.ts` (3 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/replace-test.gts` · tier A · port

- replaced flag tracks router.replace and clears on push
- successive replaces do not accumulate history entries
- push after replace truncates the location history

### `vue/test/base/tests/e2e/playwright/swipe-back.spec.ts` (2 tests)

Target: `e2e/specs/vue/swipe-back.spec.ts` · tier E · port

- should go back when the swipe completes
- should stay on the current page when the swipe is abandoned

### `vue/test/base/tests/e2e/playwright/tab-bar-standalone.spec.ts` (2 tests)

Target: `packages/ionic-ember/tests/integration/ion-tab-bar-test.gts` · tier Q · port

- should switch tabs on click without errors
- should navigate by method from a tab button

### `vue/test/base/tests/e2e/playwright/tab-lifecycle.spec.ts` (11 tests)

Target: `—` · tier — · covered by React port · React tab-lifecycle covers the same events; port extra cases only.

### `vue/test/base/tests/e2e/playwright/tabs-back-button.spec.ts` (2 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/tabs-test.gts` · tier A · port

- back button on tab2 child still returns to tab2 root after multiple tab switches
- back button on tab2 child works after going back in tab1 then re-entering tab2 (FW-6472 scenario B)

### `vue/test/base/tests/e2e/playwright/tabs-deep-load.spec.ts` (3 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/tabs-test.gts` · tier A · port

- child-to-child push from deep-loaded tab child renders the next page
- clicking tab button on deep-loaded tab child returns to tab root
- deep-load works on tabs other than tab1

### `vue/test/base/tests/e2e/playwright/tabs-replace.spec.ts` (3 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/tabs-test.gts` · tier A · port

- should return to the tab root on back after a tab switch and a forward replace
- should return to the tab root on back after useIonRouter.replace
- should not show a back button after a root replace

### `vue/test/base/tests/e2e/playwright/tabs.spec.ts` (4 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/tabs-test.gts` · tier A · port

- browser back from preserved child page should sync URL and display
- should fire tab change events for the first tab on load
- should fire tab change events once after the tab switches
- should fire tab change events when a tab is selected from code

### `vue/test/base/tests/e2e/playwright/view-stacks.spec.ts` (7 tests)

Target: `packages/ionic-ember-router/tests/acceptance/vue/view-stacks-test.gts` · tier A · port · Mount/unmount of intermediary views on multi-step back and forward.

- navigated page is mounted, registered, and visible
- correct view item is selected per route
- leaving view is hidden, not destroyed, on forward push
- only mounted view items are present in the DOM
- leaving a tabs context clears its view stack
- router.go(-N) unmounts skipped views
- router.go(+N) remounts intermediary views

