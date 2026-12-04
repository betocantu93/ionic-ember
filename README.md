# ionic-ember

[Ionic Framework](https://ionicframework.com) for [Ember](https://emberjs.com): the counterpart of `@ionic/react` /
`@ionic/vue` and their routers, built on `@ionic/core` 9 web components and Glimmer.

> Community project, not affiliated with or endorsed by Ionic. Status: pre-release (0.0.0), not published to npm.

**Docs and live demo: <https://betocantu93.github.io/ionic-ember/>** (built from [`site/`](site) and [`demo/`](demo)).

| Package | What it is | React / Vue counterpart |
| --- | --- | --- |
| [`ionic-ember`](packages/ionic-ember) | 72 components, overlays (inline and `use*`), `IonNav`, tabs, lifecycle, `setupIonicEmber`, standalone mode | `@ionic/react`, `@ionic/vue` |
| [`ionic-ember-router`](packages/ionic-ember-router) | Stack navigation on Ember's router: `IonRouterOutlet`, `service:ion-router`, page transitions, swipe back, routed tabs | `@ionic/react-router`, `@ionic/vue-router` |

Requires Ember 7.4+ (strict mode, `.gts` route templates), `@ionic/core` ^9, `ionicons` ^8.

## Quick start (Ember app)

```ts
// app/app.ts
import { setupIonicEmber } from 'ionic-ember';
import '@ionic/core/css/ionic.bundle.css';

setupIonicEmber({ mode: 'ios' });
```

```gts
// app/templates/application.gts
import { IonApp } from 'ionic-ember';
import { IonRouterOutlet } from 'ionic-ember-router';

<template><IonApp><IonRouterOutlet /></IonApp></template>
```

```gts
// app/templates/item.gts      Router.map: this.route('item', { path: '/item/:id' })
import { IonPage, IonHeader, IonToolbar, IonButtons, IonBackButton, IonTitle, IonContent, IonButton } from 'ionic-ember';

<template>
  <IonPage>
    <IonHeader><IonToolbar>
      <IonButtons slot="start"><IonBackButton @defaultHref="/" /></IonButtons>
      <IonTitle>{{@model.title}}</IonTitle>
    </IonToolbar></IonHeader>
    <IonContent>
      <IonButton @route="item" @model={{@model.nextId}}>Next</IonButton>
    </IonContent>
  </IonPage>
</template>
```

Routes stay in `Router.map`. Each route template rendered in an `IonRouterOutlet` is kept in a stack: pushing
`/item/2` keeps `/item/1` mounted (with its own `@model`) behind it, back pops it with the platform animation, and on
iOS you can swipe back. Links take a URL (`@routerLink="/item/2"`) or an Ember route (`@route` + `@model`/`@models` +
`@query`). Programmatic navigation: `@service ionRouter` (or `useIonRouter(this)`), with React's `push`, `goBack`,
`navigateRoot`, `canGoBack` and Vue's `replace`, `navigate`, `back`, `forward`.

Page lifecycle: `@onIonViewWillEnter` (and `DidEnter`, `WillLeave`, `DidLeave`) on `IonPage`, `{{on "ionViewWillEnter"}}`,
or the `onIonViewWillEnter` modifier on any element inside a page.

Args are set as element properties (`@value`, `@checked`, `@buttons`...), events are `{{on "ionChange" ...}}` or
`@onIonChange`, and form components take `@onUpdate` for two-way binding:

```gts
<IonInput @label="Name" @value={{this.name}} @onUpdate={{this.setName}} />
<IonToggle @checked={{this.on}} @onUpdate={{this.setOn}}>Notifications</IonToggle>
```

Overlays: inline (`<IonModal @isOpen={{this.open}} @onDidDismiss={{this.close}}>...</IonModal>`, `@trigger`,
`@keepContentsMounted`) or from code (`useIonModal(this, Details, () => ({ item: this.item }))`,
`useIonAlert(this)`, `modalController.create({ component: Details, componentProps })`). Modal and popover contents are
Glimmer components rendered with your app's owner, so they can inject services.

## Without an Ember app

`ionic-ember/standalone` renders Glimmer + Ionic into any page with Ember's `renderComponent`: a plain Vite page, an
island, a micro-frontend. No resolver, no router; a minimal owner holds services shared between mounts.

```ts
import '@ionic/core/css/ionic.bundle.css';
import { setupIonicEmber } from 'ionic-ember';
import { mountIonic, createIonicOwner } from 'ionic-ember/standalone';
import App from './app.gts'; // your root component: a Glimmer component with `@service session`
import Session from './session.ts'; // your service: a plain class with @tracked state

setupIonicEmber({ mode: 'ios' });

// `@service` looks services up here: App, its modals and its IonNav pages share one Session.
const owner = createIonicOwner({ services: { session: Session } });

const app = mountIonic(App, {
  into: document.querySelector('#app')!,
  owner,
  args: { title: 'Hello' }, // App's @title; use getters over @tracked state for values that change
});

// later, when the island goes away
app.destroy();
```

Components, overlays (`useIonModal` contents inject the mount's services), `IonNav` and unrouted tabs work there.
URL-based stack navigation needs the Ember router. See [`standalone-harness`](standalone-harness).

## What is not 1:1

Everything is listed in [docs/PARITY.md](docs/PARITY.md). The main differences:

- Routes are Ember's (`Router.map`), not components: no `IonRoute`, no `IonReactRouter` wrapper, no dynamic route
  tables. A relative `routerLink` (`page-a`, `../list`) resolves like React Router's `<Link>`, against the route it
  is rendered in.
- One route object and one controller per route name: two stacked views of the same route share `@controller`
  (read per-view data from `@model`). Ember runs model hooks before rendering a new page: give the route a loading
  template (`item-loading.gts`, or an app-wide `loading.gts`, with an `IonPage`) and a push shows it at once, then
  swaps in the real page. Back to a mounted page never waits for its model hook.
- What Ember's router would need for the rest (view keep-alive, history direction, keyed route instances...) is in
  [docs/ROUTER-REQUIREMENTS.md](docs/ROUTER-REQUIREMENTS.md).

Design and test mapping: [docs/DESIGN.md](docs/DESIGN.md), [docs/TEST-PLAN.md](docs/TEST-PLAN.md) (every
`@ionic/react`, `@ionic/react-router` and `@ionic/vue` test mapped to its Ember port).

## Development

```bash
pnpm install
```

```bash
pnpm --filter ionic-ember build
```

```bash
cd packages/ionic-ember && pnpm test
```

```bash
cd packages/ionic-ember-router && pnpm test
```

```bash
pnpm --filter standalone-harness test
```

```bash
pnpm --filter e2e test
```

Docs site and demo app (the demo is an Ember app on the hash location; the site embeds it in a phone frame):

```bash
pnpm build && pnpm --filter site build
```

```bash
cd demo && pnpm start
```

```bash
cd site && pnpm demo && pnpm dev
```

```bash
pnpm --filter demo test
```

`pnpm generate` regenerates the component wrappers from `@ionic/docs` (`scripts/generate-proxies.mjs`). The router
package builds after `ionic-ember` (it imports its declarations).

Test suites: QUnit rendering and unit tests (`packages/ionic-ember/tests`), QUnit acceptance tests on Ember's `none`
location (`packages/ionic-ember-router/tests`), Playwright against the router demo app with real history, iOS
animations and swipe gestures (`e2e/`), Playwright against the standalone page (`standalone-harness/`), and smoke
tests of the docs demo on a phone and a desktop viewport (`demo/tests`).

## License

MIT
