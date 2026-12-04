# Issue: loading and error substates are disabled unless the resolver is module-based

**Repro:** [`repros/substates-strict-resolver`](../../repros/substates-strict-resolver/) (one app, three resolvers,
Playwright test).

## Title

Loading/error substates never run with `ember-strict-application-resolver` (gated on `moduleBasedResolver`)

## Body

With `ember-strict-application-resolver`, the resolver RFC 1132 apps use, `foo-loading` and `foo-error` templates are
ignored: nothing renders while `foo`'s model is pending, and a rejected model becomes an uncaught error instead of
rendering `foo-error`. With `ember-resolver` and the same modules both render.

**Cause.** `EmberRouter#_buildDSL` passes `enableLoadingSubstates: this._hasModuleBasedResolver()`, which reads
`application.__registry__.resolver.moduleBasedResolver`. `ember-resolver` sets that flag; the strict resolver does
not. Without it the DSL never creates `foo_loading` / `foo_error` (nor `loading` / `error`, nor the ones `mount`
adds), so the templates exist but their routes do not. Same code in 7.4.2 and 7.5.0-beta.4.

**Proof that the flag is the cause.** The repro's third variant is the strict resolver with
`moduleBasedResolver = true` added and nothing else; substates work.

**Expected.** Substates work with any resolver. Entering one already checks that a template or route of that name
exists (`routeHasBeenDefined`), and every resolver can answer that.

**Suggested fix.** Remove the gate (always `enableLoadingSubstates: true`). If that is too broad for a patch release,
`ember-strict-application-resolver` can set `moduleBasedResolver = true` today, and the gate can go in a minor with a
note.

**Versions.** Same result on ember-source 7.4.2, 7.5.0-beta.4 and canary `7.6.0-alpha.1.canary+34efea21` (build of
2026-12-03), with ember-strict-application-resolver 0.1.1, ember-resolver 13.2.0, @embroider/vite 1.8, Vite 8.

## Second part, optional: what the router service shows of a substate

Recorded by the same test, with substates enabled (same on all three versions):

1. Entering `slow_loading` fires `routeWillChange` with `transition.isIntermediate === true`, after the substate's
   `setupContexts` (router_js `getTransitionByIntent`). No `routeDidChange` follows for it.
2. When a model rejects into `broken_error`, `routeDidChange` fires with `transition.to.name === 'broken'`, the route
   that failed, while `router.currentRouteName` is `broken_error` (`transitionDidError`: rollback, then
   `routeDidChange`).

Code that tracks "what is on screen" (analytics, focus management, page titles, view transitions, a stack outlet)
has to know these two rules, and neither is documented. A small, additive improvement:

- document `routeWillChange` + `isIntermediate` as "a substate was entered", or fire `routeDidChange` for it too, with
  `isIntermediate === true`;
- on the error path, expose the substate that landed (`transition.to` describing `broken_error`, or a separate
  `transition.landedOn`), or document that `currentRouteName` is the source of truth there.

File the first part alone if maintainers prefer; the second can be a follow-up.
