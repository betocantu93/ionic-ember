# Filing plan

What to post where, in order, with the text ready to paste. Thread state checked 2026-12-04. Nothing here has been
posted. Each post goes out under the author's own account: read the thread first, then edit the text to your voice.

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
| 1 | ember-strict-application-resolver#19 | comment + offer the test-app fix | R13 | — |
| 1b | ember-strict-application-resolver | PR: move the test apps off the AMD bundles | R13 | yes to 1 |
| 2 | emberjs/rfcs#1230 | comment: decorating the classic manager | R9, R15 | — |
| 3 | emberjs/rfcs#1183 | comment: `transition.rendered`, as router-rework input | R6 | — |
| 4 | emberjs/rfcs#1200 | comment: the router as a context provider | R10 | read the thread |
| 5 | Discord `#dev-rfc` | share RFC 02, ask for a champion and where the router rework is discussed | R3, R14, R4 | — |
| 6 | emberjs/rfcs | PR: RFC history-aware navigation | R3, R14, R4 | a champion from 5 |
| 7 | emberjs/rfcs | issue: pre-RFC, retained route instances | R1, R2, R7 | answer from 5 |
| 8 | emberjs/rfcs#1267 | comment: retention as a router-manager use case | R1, R2 | 7 open |
| — | emberjs/ember.js | implementation PR for 6 (the prototype, behind a feature flag) | | 6 accepted |

Not filed: the error-substate events (documentation only; ask in `#dev-rfc` or discuss.emberjs.com if 5 goes well),
and R5, R8, R11, R12 (see [README](README.md#not-asked-for)).

## 1. ember-strict-application-resolver#19

<https://github.com/ember-cli/ember-strict-application-resolver/pull/19>. The cause and the workaround are already in
#18; what blocks the PR is its CI (test apps on the deprecated AMD bundles, maintainer's comment 2026-07-15). So the
useful post is the repro plus an offer to unblock.

> A repro for this, in case it helps: one app, four resolvers, a Playwright test
> (https://github.com/betocantu93/ionic-ember/tree/main/repros/substates-strict-resolver). Loading and error
> substates are missing with this addon and present with ember-resolver, with this addon plus
> `moduleBasedResolver = true`, and with ember-source's built-in `StrictResolver` (the default since 7.2, which sets
> the flag: emberjs/ember.js#21322). Same on 7.4.2, 7.5.0-beta.4 and canary.
>
> If moving the test apps off the AMD bundles is what blocks this, I can open a PR for that. Is anyone on it already?
>
> Separately: since ember-source now ships its own strict resolver, would a README note pointing apps on 7.2+ to
> `Application` with `modules` be welcome?

## 2. emberjs/rfcs#1230

<https://github.com/emberjs/rfcs/pull/1230>. Ready for review since 2026-09-09, no comments, review requested from
ef4. It is about matching the RFC to the implementation, which is what this feedback comes from.

> Feedback from building against the implementation (7.5.0-beta.4): a route manager that wraps the classic one to
> learn, per level, what it renders (invokable, context, controller, owner) without changing classic behavior. We
> expect "decorate, don't replace" to be the common case for addons: instrumentation, transitions, dev tools, auth
> wrappers. It works today only through private imports. What gets in the way:
>
> 1. `getRouteManager` is not exported from `@ember/routing` (which exports `setRouteManager` and
>    `routeCapabilities`); a decorator imports it from `@ember/-internals/routing/route-managers/registry`.
> 2. The router asserts the bucket is a `ClassicRouteBucket` (`query-params.js`, and `substates.js` and
>    `triggerErrorEvent` test it), so a decorator must hand back the classic bucket unwrapped and cannot keep its own
>    per-route state on it.
> 3. `ClassicRouteManager#createRoute` records itself on the route (`associateRouteManagement`), and `Route#refresh`
>    and the query-param actions dispatch through that record, bypassing the decorator.
> 4. The classic methods read private fields, so they need the classic instance as receiver; an ES `Proxy` does not
>    work.
> 5. A route with no template gets an implicit `<@outlet />` from `getInvokable`; telling it from a real template
>    takes a `template:` lookup.
>
> Would the amendment consider: exporting `getRouteManager`; passing the outer manager to `createRoute` so it is the
> one recorded on the route; classic code finding its bucket through the route's management record instead of
> `instanceof`; and an optional `hasTemplate(bucket)`? Details and the decorator we built:
> https://github.com/betocantu93/ionic-ember/blob/main/docs/rfcs/03-route-manager-feedback.md

## 3. emberjs/rfcs#1183

<https://github.com/emberjs/rfcs/pull/1183>. S-Exploring; the RFC meeting wants the use case solved as part of the
router rework, and the case for shipping `waitFor` now has been made. So: add the other half, briefly.

> One more use case for the rework, the other half of this one: integrations also need to know when the
> destination's DOM is in place. A `transition.rendered` promise (resolves after the render that follows
> `routeDidChange`) covers focus management, scroll restoration and `document.startViewTransition` with a snapshot
> taken in `routeWillChange`. For integrations that must hold the old view during an animation, an optional,
> awaited hook after the new level renders and before the old one is released, with an `AbortSignal` for a newer
> navigation. We hit both building a native-style stack navigator on Ember
> (https://github.com/betocantu93/ionic-ember/blob/main/docs/rfcs/03-route-manager-feedback.md#2-view-aware-transitions-r6-comment-on-rfc-1183).
> Where is the router rework being discussed? Happy to bring these there.

## 4. emberjs/rfcs#1200

<https://github.com/emberjs/rfcs/pull/1200>. Read the whole thread first, and check the current API (`<ctx.Provide>`
and `ctx.value` at the last sync; the snippet below assumes it).

> A use case for after this lands, not a request for this RFC: the router as a first provider. A component often
> needs to know which route level it is rendered in (a back button that needs its level's parent, breadcrumbs, a
> per-level error boundary, reading the level's params without prop drilling). In 7.5 route templates get `@outlet`
> and `{{outlet}}` inside a component asserts under a non-classic level, so there is no public way today. With this
> RFC, Ember could provide one context per outlet level:
>
> ```gts
> import { RouteLevel } from '@ember/routing'; // a context the router provides around each level
>
> <template>{{RouteLevel.value.name}} {{RouteLevel.value.params.id}}</template>
> ```
>
> We work around it by walking the DOM, which breaks as soon as content is moved elsewhere (a modal presented in a
> portal). A context follows the render tree instead. Does that fit the design, for example the router providing
> from inside `{{outlet}}`?

## 5. Discord `#dev-rfc`

> Draft RFC for feedback before a PR: history-aware navigation. Transitions say how they move through history
> (push, replace, traverse by N, initial), the router service gets `back`/`forward`/`go`/`canGoBack`, locations get
> `go(delta)` and entry state, and transitions can carry metadata that survives redirects.
> https://github.com/betocantu93/ionic-ember/blob/main/docs/rfcs/02-history-aware-navigation.md
>
> There is a working prototype (a runtime patch of 7.4/7.5) under a real app's test suites; it found that
> push-vs-replace has to follow router.js's `_updateURL` rules, and that an aborted back leaves the URL behind. Two
> questions: is anyone willing to champion it, and should it go to the router rework instead of a standalone RFC?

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
