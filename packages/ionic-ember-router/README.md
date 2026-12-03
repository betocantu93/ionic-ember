# ionic-ember-router

Ionic stack navigation on Ember's router (community, not affiliated with Ionic): the counterpart of
`@ionic/react-router` / `@ionic/vue-router`. See the [repository README](../../README.md),
[docs/DESIGN.md §9](../../docs/DESIGN.md) and [docs/ROUTER-REQUIREMENTS.md](../../docs/ROUTER-REQUIREMENTS.md).

- `IonRouterOutlet`: renders the route templates of its level of the route hierarchy as a stack of pages, with
  platform transitions and swipe back. `IonRouterOutlet` from `ionic-ember` renders this one once the router is set up.
- `service:ion-router` (`IonRouterService`): `push`, `replace`, `navigate`, `goBack`, `back`, `forward`,
  `navigateRoot`, `canGoBack`, `nativeBack`, tracked `routeInfo`. `setupIonicRouter(owner)` registers and starts it
  (the first `IonRouterOutlet` does it too).
- Route templates must be components (`.gts`/`.gjs`) with an `IonPage` as root element.
- `pnpm start` serves the demo app used by the e2e suite.
