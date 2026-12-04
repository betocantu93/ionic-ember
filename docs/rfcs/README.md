# Drafts for Ember

Drafts of what could go upstream to Ember, from [ROUTER-REQUIREMENTS.md](../ROUTER-REQUIREMENTS.md). Each one is
written to stand without Ionic: it asks for a hook any router integration, animation library or app would use, not
for a native stack router. Nothing here has been filed.

| Order | Draft | Where it goes | Requirements |
| --- | --- | --- | --- |
| 1 | [Substates with the strict resolver addon](01-substates-resolver-issue.md) | comment on ember-strict-application-resolver#19, with the [repro](../../repros/substates-strict-resolver/) | R13 |
| 2 | [History-aware navigation](02-history-aware-navigation.md) | new RFC | R3, R14, R4 |
| 3 | [Route Manager composition, view-aware transitions, route info for components](03-route-manager-feedback.md) | comments on RFCs #1230, #1183, #1200 | R9, R15, R6, R10 |
| 4 | [Retained route instances](04-retained-route-instances.md) | RFC, exploratory | R1, R2, R7 |

Each draft opens with what already exists upstream (searched 2026-12-04 in emberjs/ember.js, emberjs/rfcs and
ember-cli/ember-strict-application-resolver). What changed after that search:

- 1 is already fixed in ember-source: its built-in `StrictResolver` (default since 7.2) enables substates. Only the
  addon lacks the flag, and its PR is stuck on CI. And asking for `routeDidChange` on substates would contradict a
  stated design decision (#19449), so that part became a documentation question.
- 3 lands on open RFCs instead of a new thread: RFC 1169 merged in May; `Transition.waitFor` (RFC 1183) covers half
  of R6; `createContext` (RFC 1200) is the natural home for R10.
- 2 and 4 have no prior art.

## Not asked for

- **R5, swipe-back preview and cancel.** Needs 4 first, and the interaction is Ionic's business; with 3 (an awaitable
  transition hook with an `AbortSignal`) an integration can build it.
- **R8, per-instance query params.** Follows from 4 if it lands; asking for it alone means reopening the controller
  design.
- **R11, parallel history stacks for tabs.** An app-level concern; with 2 the integration keeps doing it.
- **R12, routes defined at runtime.** Ionic Vue does not need it and Ember's map-once model is a feature.

## Before filing

What to post where, in order, with the text: [FILING.md](FILING.md).


- Re-run the repro on the canary of the day you post (last run: 7.4.2, 7.5.0-beta.4, canary 34efea21, 2026-12-04).
- Re-check the threads linked in each draft; they move.
- Read the current text of #1230, #1183 and #1200 again; the comments in 3 refer to 7.5.0-beta.4's implementation.
