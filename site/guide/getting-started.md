# Getting started

ionic-ember is two packages:

| Package              | What it is                                                                                                             | React / Vue counterpart                    |
| -------------------- | ---------------------------------------------------------------------------------------------------------------------- | ------------------------------------------ |
| `ionic-ember`        | 72 components, overlays (inline and `use*`), `IonNav`, tabs, page lifecycle, `setupIonicEmber`, standalone mode        | `@ionic/react`, `@ionic/vue`               |
| `ionic-ember-router` | Stack navigation on Ember's router: `IonRouterOutlet`, `service:ion-router`, page transitions, swipe back, routed tabs | `@ionic/react-router`, `@ionic/vue-router` |

Requirements: Ember 7.4+ with Embroider and Vite, route templates as components (`.gts`/`.gjs`), `@ionic/core` 9,
`ionicons` 8.

The examples use Ember's template keywords without importing them: `on`, `fn`, `hash`, `array`, `eq`, `not` and the
rest of the built-ins added in Ember 7.1.

## Install

::: warning Not on npm yet
The packages are pre-release. Until they are published, build them from the repository and install them from the
folder.
:::

```bash
git clone https://github.com/betocantu93/ionic-ember && cd ionic-ember && pnpm install && pnpm build
```

```bash
pnpm add ../ionic-ember/packages/ionic-ember ../ionic-ember/packages/ionic-ember-router @ionic/core@9 ionicons@8
```

## Set up

Call `setupIonicEmber` once, before the app renders, and load Ionic's CSS:

```ts
// app/app.ts
import { setupIonicEmber } from "ionic-ember";
import "@ionic/core/css/ionic.bundle.css";

setupIonicEmber({ mode: "ios" }); // any IonicConfig; without `mode`, the platform decides
```

The application template is an `IonApp` with the router's `IonRouterOutlet`:

```gts
// app/templates/application.gts
import { IonApp } from 'ionic-ember';
import { IonRouterOutlet } from 'ionic-ember-router';

<template>
  <IonApp><IonRouterOutlet /></IonApp>
</template>
```

Routes stay in `Router.map`. Each route template rendered in an outlet is a page: a component whose root element is
`IonPage`.

```ts
// app/router.ts
Router.map(function () {
  this.route("item", { path: "/item/:id" });
});
```

```gts
// app/templates/item.gts
import {
  IonPage, IonHeader, IonToolbar, IonButtons, IonBackButton, IonTitle, IonContent, IonButton,
} from 'ionic-ember';

<template>
  <IonPage>
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton @defaultHref="/" /></IonButtons>
        <IonTitle>{{@model.title}}</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent class="ion-padding">
      <IonButton @route="item" @model={{@model.nextId}}>Next</IonButton>
    </IonContent>
  </IonPage>
</template>
```

Pushing `/item/2` keeps `/item/1` mounted behind it with its own `@model`. Back pops it with the platform animation,
and on iOS you can swipe back from the left edge.

<DemoFrame path="/navigation" />

## Next

- [Components and binding](./components): args, attributes, events, two-way binding.
- [Navigation](./navigation): links, the `ion-router` service, loading templates.
- [Overlays](./overlays): modals, popovers, alerts, toasts.
