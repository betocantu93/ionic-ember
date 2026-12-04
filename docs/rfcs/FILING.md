# Filing plan

What to post where, in order, with the text ready to paste. Thread state checked 2026-12-04; items marked **done** or
**posted** have gone out, the rest have not. Each post goes out under the author's own account: read the thread first,
then edit the text to your voice.

Ember's process, as its READMEs say: feature requests go to emberjs/rfcs, not ember.js issues. A new RFC is a PR adding
`text/0000-<slug>.md` from the repo's `0000-template.md`, renamed to the PR number once opened. It needs a
**champion** from a core team; the place to find one is `#dev-rfc` on the Ember Discord, where drafts are welcome
before the PR. An optional issue on emberjs/rfcs is the place for high-level pre-RFC discussion. Note: the router is
being reworked (RFC meeting, per the comment on #1183, 2026-06-29), so every router ask should be framed as input to
that work.

RFC 1200's description asks that no one "have AI review this RFC and post a comment unless you have it read all the
other discussions". Read the whole thread before posting there; the comment below is a use case, not a review.

| # | Where | What | Requirements | Depends on |
| --- | --- | --- | --- | --- |
| 1 | ember-strict-application-resolver | **done**: PR [#20](https://github.com/ember-cli/ember-strict-application-resolver/pull/20) fixes CI on Ember 7; comment on #19 | R13 | — |
| 2 | emberjs/rfcs#1230 | **posted**: decorating the classic manager; reply to NullVoxPopuli ready | R9, R15 | — |
| 3 | emberjs/rfcs#1183 | comment: `transition.rendered`, as router-rework input | R6 | — |
| 4 | emberjs/rfcs#1200 | comment: the router as a context provider (thread read) | R10 | — |
| 5 | Discord `#dev-rfc` | share RFC 02, ask for a champion and where the router rework is discussed | R3, R14, R4 | — |
| 6 | emberjs/rfcs | PR: RFC history-aware navigation | R3, R14, R4 | a champion from 5 |
| 7 | emberjs/rfcs | issue: pre-RFC, retained route instances | R1, R2, R7 | answer from 5 |
| 8 | emberjs/rfcs#1267 | comment: retention as a router-manager use case | R1, R2 | 7 open |
| — | emberjs/ember.js | implementation PR for 6 (the prototype, behind a feature flag) | | 6 accepted |

Not filed: the error-substate events (documentation only; ask in `#dev-rfc` or discuss.emberjs.com if 5 goes well),
and R5, R8, R11, R12 (see [README](README.md#not-asked-for)).

## 1. ember-strict-application-resolver#19 (done)

#19's CI failure was not the PR: `babel-plugin-ember-template-compilation` v2 loads the compiler from a path
ember-source 7 no longer ships, so every Ember 7 scenario failed, `main` included.
[#20](https://github.com/ember-cli/ember-strict-application-resolver/pull/20) bumps it to v4: every try scenario
passes (3.28 to 7.6.0-alpha.3), and #19 rebased on it passes too. #19 got a comment linking #20 and the repro.

## 2. emberjs/rfcs#1230 (posted)

<https://github.com/emberjs/rfcs/pull/1230>. Ready for review since 2026-09-09, no comments, review requested from
ef4. The amendment adds `getRouteWrapper` and a `classicInterop` capability that it says no other manager should
implement; a manager that wraps the classic one has to. Every claim below checked on 7.5.0-beta.4 and 7.6.0-alpha.3.

The question first, a sketch of the decorator, and three blockers each with its ask. The Proxy receiver and the
implicit-outlet points stay in [03](03-route-manager-feedback.md) in case they ask.

> Question on the amendment: **is wrapping the classic route manager a supported pattern?**
>
> The text says `classicInterop` "is not intended to be implemented by any other future Route Manager". A manager that decorates classic routes has to implement it anyway, by forwarding:
>
>     class ObservingManager {
>       capabilities = routeCapabilities('1.0', { classicInterop: true });
>       classic = getRouteManager(Route)(owner); // private today
>
>       createRoute(factory, args) {
>         const bucket = this.classic.createRoute(factory, args);
>         // record what this level renders...
>         return bucket; // has to be the classic bucket, unchanged
>       }
>       willEnter(bucket, state) {
>         return this.classic.willEnter(bucket, state);
>       }
>       // ...and every other classic method
>     }
>
> We built one (it records what each route level renders, for a native-style stack navigator), and we expect addons to want the same shape for performance marks, dev tools or auth wrappers. On 7.6.0-alpha.3, three things get in the way:
>
> 1. **`getRouteManager` is private.** A decorator imports it from `@ember/-internals/routing/route-managers/registry`. Ask: export it from `@ember/routing`, next to `setRouteManager`.
> 2. **The bucket can't be the decorator's own.** `query-params.js` asserts `bucket instanceof ClassicRouteBucket`, and `substates.js` and `triggerErrorEvent` check it too. Ask: find the classic bucket through the route's management record instead of `instanceof`.
> 3. **Some calls skip the decorator.** `ClassicRouteManager#createRoute` calls `associateRouteManagement(route, this, bucket)`, so `Route#refresh` and the query-param hooks dispatch to the classic manager directly. Ask: record the manager the router called, not the classic one.
>
> If decorating is not meant to be supported, saying so in the amendment would help too.
>
> Details of what we built: https://github.com/betocantu93/ionic-ember/blob/main/docs/rfcs/03-route-manager-feedback.md

### Reply to NullVoxPopuli

NullVoxPopuli asked why we extend the classic route manager rather than write a custom one, which "usually gives
better performance", pointing to [mainmatter/route-manager-app](https://github.com/mainmatter/route-manager-app). In
that demo, routes opt into the custom manager through a base class (`BaseRoute` calls `setRouteManager`), rewrite
`model` as `model({ parent, signal })` and reimplement the loading substate in the manager; its
`manager-interop-test.ts` interleaves classic and custom levels in one tree. A custom manager still gets one bucket per
route name, so it does not give keyed instances either. What the decorator needs is to observe, not to manage, so the
reply asks for that:

> Thanks! Custom managers make sense for new routes, and we'd like to support them too. The reason we wrap the classic one: ionic-ember is a navigation layer (native-style stacks and tabs) that sits on top of whatever routes an app already has. Existing apps have classic routes with controllers, query params and loading/error substates, and we can't ask them to rewrite those or change base classes to adopt the navigator.
>
> Your demo actually shows why we need to work with both: routes opt into a manager through their base class, and classic and custom levels interleave in the same tree.
>
> What we need isn't to manage routes, only to observe them: what each level renders (its invokable and context) and when it enters and exits, whatever manager it uses. Wrapping the manager is just the only way to see that today. If the amendment (or a follow-up) gave a public way to observe that, for example a router-level hook, we'd drop the wrapper and work with custom managers for free.
>
> Would that be a better direction than supporting decorators?

## 3. emberjs/rfcs#1183

<https://github.com/emberjs/rfcs/pull/1183>. S-Exploring; the RFC meeting wants the use case solved as part of the
router rework (2026-06-29), and the case for shipping `waitFor` now has been made, so this brings data instead of
arguments: the substates repro's `tests/transition-promise.spec.js` shows the RFC's own example failing for routes
with an async model, on 7.4.2 and 7.5.0-beta.4.

> A data point for the router rework: **this RFC's example misses the new page when the destination route has an async model.**
>
> The example ends the view transition's update callback on `await transition.promise`. But when that promise settles, the destination is not in the DOM yet (it is by the next frame), so the browser captures the new state too early. Measured with a real view transition, each page with its own `view-transition-name`, 10 runs per row, on 7.4.2 and 7.5.0-beta.4:
>
> | Destination route | Callback ends on | New page captured |
> | --- | --- | --- |
> | async model | `await transition.promise` | 0/10 |
> | no model | `await transition.promise` | 10/10 |
> | async model | `await transition.promise`, then wait for its element | 10/10 |
>
> Repro (Playwright): https://github.com/betocantu93/ionic-ember/blob/main/repros/substates-strict-resolver/tests/transition-promise.spec.js
>
> So besides pausing *before* the change, integrations need a signal for *after* it: the destination's DOM is in place. For example:
>
>     interface Transition {
>       /** Resolves after the render that follows routeDidChange. */
>       readonly rendered: Promise<void>;
>     }
>
> That would fix the example, and also cover focus management and scroll restoration. We hit both halves building a native-style stack navigator on Ember (ionic-ember).
>
> Where is the router rework being discussed? Happy to bring this there.
>
> Note: `waitFor` is not in Ember, so the test starts the transition inside the callback; the callback ends exactly as in the example. Same results with and without a loading substate.

## 4. emberjs/rfcs#1200

<https://github.com/emberjs/rfcs/pull/1200>. Thread read whole on 2026-12-04: S-Proposed, open, 21 comments and 18
review comments, last activity 2026-11-09 (NullVoxPopuli weighing `@theme.consume theme` as later decorator sugar).
The API is `createContext()` returning `<ctx.Provide @value>` and a `ctx.value` getter, read only during render
(`consume` became `value` in July); the module (`@ember/helper` or `@ember/context`) is still open. Already settled in
the thread, so not repeated here: `{{#in-element}}` keeps context, no string keys, no decorators in this RFC, reads in
event handlers capture during render. Nobody has raised the router or route levels.

The implementation moved to Glimmer's dynamic scope in draft emberjs/ember.js#21789 (on top of #21786): `Provide`
gets the `dynamicScope` capability, like the outlet provider. In 7.6.0-alpha.3,
`@ember/-internals/routing/route-managers/root-outlet.js` has `OutletArgProvider` per level with `dynamicScope: true`,
calling `dynamicScope.set('outletState', definition.scopeOutletRef)` in `create`, and `{{outlet}}` in a component
asserting under a non-classic level. So the ask is one more `set` in that `create`.

> A use case for after this lands, not a change request for this RFC: **the router providing a context per route level.** I read the whole thread first.
>
> **The problem.** At `/products/5/reviews`, a back button rendered inside the `products.show` page needs to know which route level it belongs to. Today it can't find out:
>
> - `router.currentRoute` is the deepest active route, the same for every component. It doesn't say which level a component is rendered in.
> - The route template could pass its level down by hand, but that means prop drilling through every component in between.
>
> It gets worse when several pages are rendered at once. In a native-style stack navigator (we're building one: ionic-ember), the previous page stays mounted under the current one, a leaving page is still on screen while it animates out, and each tab keeps its own stack. `currentRoute` is wrong for all of them. Today we walk the DOM instead, which breaks once content renders elsewhere, like a modal.
>
> **The idea.** Each outlet provides a context with its own level's route info:
>
> ```gts
> import { RouteLevel } from '@ember/routing'; // a Context<RouteInfo>
>
> <template>{{RouteLevel.value.name}} {{RouteLevel.value.params.id}}</template>
> ```
>
> **Why it looks cheap.** In emberjs/ember.js#21789, `Provide` is built on Glimmer's dynamic scope. Each outlet level already stores its `outletState` there (`OutletArgProvider` in 7.6.0-alpha.3), so the router would set one more value in the same place.
>
> **Question:** does that fit the design? If so, should it be a small RFC on top of this one, or part of the router rework?

## 5. Discord `#dev-rfc`

One message, under Discord's 2000 characters. Links in `<>` so Discord does not unfurl them. It asks the router-rework
question for both drafts, so 7 can follow whatever the answer is.

> Hi! Looking for feedback, and maybe a champion, on a draft RFC before opening a PR: **history-aware navigation**.
>
> Today a transition doesn't know how it moved through history. The browser's back button looks the same as `transitionTo`, and the router service can't go back. The draft adds:
> - `transition.navigation`: `{ type, delta, index }`, where type is push, replace, traverse, reload or initial
> - `router.back()`, `forward()`, `go(n)` and `canGoBack`
> - `go(delta)` and entry state on `Location`, so it also works with `location: 'none'`
> - `meta` on a transition that survives redirects (`<LinkTo @meta>` too)
>
> What it's for: slide direction for page animations and View Transitions, restoring scroll and focus on back, back buttons that know whether there is a back.
>
> Draft: <https://github.com/betocantu93/ionic-ember/blob/main/docs/rfcs/02-history-aware-navigation.md>
> Prototype: a runtime patch of 7.4 and 7.5 with the first three parts, passing ionic-ember's router, e2e and demo suites: <https://github.com/betocantu93/ionic-ember/tree/exp/upstream-history-api>
>
> Two questions:
> 1. Would anyone be willing to champion it?
> 2. emberjs/rfcs#1183 mentions a router rework. Where is it being discussed, and should this go there instead of a standalone RFC? Same question for a second draft: keeping route instances alive (stack navigation, tabs that keep their state).

## 6. RFC PR: history-aware navigation

After 5. Copy `0000-template.md` from emberjs/rfcs, fill it from
[02-history-aware-navigation.md](02-history-aware-navigation.md) (its sections already match: Summary, Motivation,
Detailed design, How we teach this, Drawbacks, Alternatives, Unresolved questions), keep Prior art and Prototype as
subsections of Motivation and Detailed design, list the Framework team, and drop the requirement numbers. Rename to
the PR number once open.

## 7. Pre-RFC issue: retained route instances

After 5, especially if the answer is "the router rework". Title: *Pre-RFC: retained and keyed route instances (stack
navigation, keep-alive tabs)*. Body: Summary and Motivation of
[04-retained-route-instances.md](04-retained-route-instances.md), then its unresolved questions, and a link to the
full draft. Ask whether this belongs to a router manager (#1267's open question) or to the rework.

## 8. emberjs/rfcs#1267

<https://github.com/emberjs/rfcs/pull/1267>. Brand new, no comments. Only once 7 exists, and short:

> On the open question of a router-level manager: one use case for it is retention, keeping a route level rendered
> after the router has left it, or several instances of one route at once (stack navigation, tabs that keep state,
> keep-alive). That decision is the router's, not a route's, so it would not fit a route-manager hook. Pre-RFC: <link
> to 7>.
