# Substates with `ember-strict-application-resolver`: comment on its PR #19

**Repro:** [`repros/substates-strict-resolver`](../../repros/substates-strict-resolver/) (one app, four resolvers,
Playwright test).

## Prior art (searched 2026-12-04)

- **Ember already fixed it in core.** ember-source ships its own `StrictResolver` (`@ember/engine/lib/strict-resolver`)
  since 7.2.0, and it is the default `Resolver` of `Engine`/`Application`. It sets `moduleBasedResolver = true` with a
  comment saying why. The flag and a scenario test landed in
  [emberjs/ember.js#21322](https://github.com/emberjs/ember.js/pull/21322) (merged 2026-04-19). So
  `class App extends Application { modules = { ... } }`, with no resolver package, has substates.
- **The addon still lacks it.** [ember-cli/ember-strict-application-resolver#18](https://github.com/ember-cli/ember-strict-application-resolver/issues/18)
  (open since 2026-04-12) reports it; [#19](https://github.com/ember-cli/ember-strict-application-resolver/pull/19)
  (open, label `enhancement`, no reviews) adds the flag and tests. Its CI fails on the test apps' AMD bundles; the
  maintainer's last word (2026-07-15) is that "the test-apps need updated". Another user posted the same workaround
  as our `strict-flagged` variant and asked what blocks the fix; no answer.
- **Router events for substates were discussed.** In [emberjs/ember.js#19449](https://github.com/emberjs/ember.js/issues/19449)
  (2021, closed) rwjblue said intermediate transitions should not emit `routeDidChange`, which is "only for 'final'
  route destinations", and the fix there made `currentRoute` follow intermediate transitions instead.

So there is nothing to file against ember.js for the resolver gate, and asking for `routeDidChange` on substates would
go against a stated design decision.

## What to post

On [ember-strict-application-resolver#19](https://github.com/ember-cli/ember-strict-application-resolver/pull/19):

> +1, with a repro: one app, four resolvers, Playwright: <link to the repro once it is a standalone repo>.
> Substates are missing with this addon and present with ember-resolver, with this addon plus
> `moduleBasedResolver = true`, and with ember-source's built-in `StrictResolver` (default since 7.2, which sets the
> flag, emberjs/ember.js#21322). Same on 7.4.2, 7.5.0-beta.4 and canary (2026-12-03).
>
> Happy to help get the test apps off the AMD bundles if that's what blocks this. And since ember-source now has
> its own strict resolver, should the README point apps on 7.2+ to `Application` + `modules` directly?

Offer the test-app fix only if we are ready to send that PR.

## Optional, for ember.js: the error-substate event

Still true with the built-in resolver (the repro's `builtin` variant): when `broken`'s model rejects and `broken_error`
renders, `routeDidChange` fires with `transition.to.name === 'broken'`, the route that failed, while
`router.currentRouteName` is `broken_error` (`transitionDidError`: rollback, then `routeDidChange`). Entering a
loading substate fires `routeWillChange` with `isIntermediate === true`, after the substate is set up, and nothing
else. Both match #19449's design, but neither is documented.

If filed, ask for documentation, not new events: "how to tell which substate is on screen" (`currentRouteName` /
`currentRoute`, and `routeWillChange` + `isIntermediate`), and whether `transition.to` on the error path should
describe the error substate.
