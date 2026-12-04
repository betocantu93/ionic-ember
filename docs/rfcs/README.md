# Drafts for Ember

Drafts of what could go upstream to Ember, from [ROUTER-REQUIREMENTS.md](../ROUTER-REQUIREMENTS.md). Each one is
written to stand without Ionic: it asks for a hook any router integration, animation library or app would use, not
for a native stack router. Nothing here has been filed.

| Order | Draft | Kind | Requirements |
| --- | --- | --- | --- |
| 1 | [Substates need a module-based resolver](01-substates-resolver-issue.md) | issue, with a [repro](../../repros/substates-strict-resolver/) | R13 |
| 2 | [History-aware navigation](02-history-aware-navigation.md) | RFC | R3, R14, R4 |
| 3 | [Route Manager: composition, view-aware transitions, route info for components](03-route-manager-feedback.md) | comments on RFC 1169 | R9, R15, R6, R10 |
| 4 | [Retained route instances](04-retained-route-instances.md) | RFC, exploratory | R1, R2, R7 |

The order goes from cheapest and least arguable to largest. 1 is a bug with a one-line fix. 2 is additive and has
direct precedent (Vue Router's `delta`, React Router's `navigationType`, the Navigation API). 3 is feedback while
RFC 1169 is still open, which is the cheap moment for it. 4 is a design discussion, best opened once 2 and 3 have
landed or been refused.

## Not asked for

- **R5, swipe-back preview and cancel.** Needs 4 first, and the interaction is Ionic's business; with 3 (an awaitable
  transition hook with an `AbortSignal`) an integration can build it.
- **R8, per-instance query params.** Follows from 4 if it lands; asking for it alone means reopening the controller
  design.
- **R11, parallel history stacks for tabs.** An app-level concern; with 2 the integration keeps doing it.
- **R12, routes defined at runtime.** Ionic Vue does not need it and Ember's map-once model is a feature.

## Before filing

- Re-run the repro on the canary of the day you file (last run: 7.4.2, 7.5.0-beta.4, canary 34efea21, 2026-12-04).
- Search the issue tracker and the RFCs repo for each topic; link any prior discussion.
- Read the current text of RFC 1169 again; the comments in 3 refer to 7.5.0-beta.4's implementation.
