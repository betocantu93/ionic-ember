# Navigation

`ionic-ember-router` turns Ember's router into Ionic's page stacks. Routes stay in `Router.map`. Each
`IonRouterOutlet` renders one level of the route hierarchy as a stack of pages:

- a push keeps the previous page mounted behind the new one (with its scroll, its state and its own `@model`);
- back pops it with the platform animation (iOS slide, Material fade-up);
- on iOS you can swipe back from the left edge, with the animation following your finger;
- the same route can be in the stack several times (`/item/1` → `/item/2` → `/item/3`).

<DemoFrame path="/navigation" class="float" />

```gts
// app/templates/application.gts
import { IonApp } from 'ionic-ember';
import { IonRouterOutlet } from 'ionic-ember-router';

<template><IonApp><IonRouterOutlet /></IonApp></template>
```

A route template rendered in an outlet must be a component (`.gts`/`.gjs`) whose root element is `IonPage`.

## Links

`IonButton`, `IonItem`, `IonCard`, `IonFabButton`, `IonItemOption`, `IonBreadcrumb` and `IonRouterLink` navigate
through the stack when they have a target:

```gts
{{! A URL, as in @ionic/react }}
<IonItem @routerLink="/item/2" @detail={{true}}>Item 2</IonItem>

{{! An Ember route, with @model, @models and @query }}
<IonButton @route="item" @model={{@model.nextId}}>Next</IonButton>

{{! Direction and animation }}
<IonButton @routerLink="/" @routerDirection="root">Home, no back button</IonButton>
<IonButton @routerLink="/item/1" @routerDirection="back">Back to item 1</IonButton>
```

`@routerDirection` is `forward` (default), `back`, `root` or `none`. `@routerAnimation` takes an animation builder.
A plain click navigates; a click with ⌘, Ctrl or Shift, or one whose default was prevented, is left to the browser.

### Relative links

A `@routerLink` that does not start with `/` resolves the way React Router 6's `<Link>` does: against the route it is
rendered in, and each leading `..` goes up one route level, not one URL segment.

```gts
{{! In the route `settings` (/settings): }}
<IonItem @routerLink="profile">/settings/profile</IonItem>
{{! In `settings.profile` (/settings/profile): }}
<IonItem @routerLink="..">/settings</IonItem>
```

## From code: `service:ion-router`

```ts
import Component from "@glimmer/component";
import { service } from "@ember/service";
import type { IonRouterService } from "ionic-ember-router";

export default class Checkout extends Component {
  @service declare ionRouter: IonRouterService;

  done = () => this.ionRouter.navigateRoot("/orders");
}
```

| Method                                                | What it does                                                                             |
| ----------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| `push(to, direction?, action?, options?, animation?)` | Navigate forward (or as `direction` says). `to` is a URL or `{ route, models?, query? }` |
| `replace(to, animation?)`                             | Replace the current page                                                                 |
| `navigate(to, direction?, action?, animation?)`       | Vue's `navigate`                                                                         |
| `navigateRoot(to, animation?)`                        | Clear the stack and show `to`                                                            |
| `goBack(animation?)` / `back()`                       | Pop to the previous page                                                                 |
| `forward(animation?)`                                 | History forward                                                                          |
| `canGoBack(deep?)`                                    | Whether there is a page to go back to                                                    |
| `routeInfo`                                           | Tracked: pathname, direction, action, `pushedByRoute`...                                 |

`useIonRouter(this)` from `ionic-ember` returns the same object, for code shared with React-style examples.

## Back button

`IonBackButton` pops the stack. On a page opened directly (a deep link, a reload) there is nothing to pop, so it goes
to `@defaultHref` with a back animation:

```gts
<IonButtons slot="start"><IonBackButton @defaultHref="/items" /></IonButtons>
```

Without `@defaultHref` it is hidden when there is nothing to go back to (Ionic adds `can-go-back` to the page when
there is).

## Slow model hooks: loading templates

Ember runs a route's model hooks before rendering it. ionic-ember-router does not make the transition wait:

- **Push to a new page**: if the route has a loading template, it animates in at once as the entering page; when the
  model resolves, the real page takes its place without a second animation.
- **Back to a mounted page**: it animates at once, still showing its last `@model`; `@model` updates when the hook
  resolves.

The loading template is looked up like Ember's loading substates: `item-loading.gts` (or `item_loading.gts`) next to
`item.gts`, then the parent route's `loading` template (`settings/loading.gts` for `settings.profile`, the top-level
`loading.gts` for a top-level route). It must be a page:

```gts
// app/templates/item-loading.gts
import { IonPage, IonHeader, IonToolbar, IonButtons, IonBackButton, IonTitle, IonContent, IonSpinner } from 'ionic-ember';

<template>
  <IonPage>
    <IonHeader><IonToolbar>
      <IonButtons slot="start"><IonBackButton @defaultHref="/items" /></IonButtons>
      <IonTitle>Loading…</IonTitle>
    </IonToolbar></IonHeader>
    <IonContent class="ion-padding ion-text-center"><IonSpinner /></IonContent>
  </IonPage>
</template>
```

Back on the loading page cancels the navigation. Without a loading template, a push waits for the model, as in plain
Ember. Try "Push before the data is there" in the demo.

## Nested outlets

An `IonRouterOutlet` inside a page renders that route's children, as its own stack:

```ts
Router.map(function () {
  this.route("settings", function () {
    this.route("profile");
  });
});
```

```gts
// app/templates/settings.gts: the outlet is the page (React's `ionPage` prop)
<template><IonRouterOutlet @ionPage={{true}} /></template>
```

Tabs are the common case: see [Tabs](./tabs).

## Things to know

- **One controller per route name.** Two stacked pages of `item` share `@controller` and its query params. Read
  per-page data from `@model`.
- **Ember's hooks still run.** `deactivate`/`resetController` run when a route leaves the active hierarchy, even if
  its page stays in the stack, and `model()` runs again on back. The page keeps its component state; `@model`
  updates.
- **Static routes.** There is no `IonRoute` or `<Route>` component: routes are `Router.map`'s.

The full list is in [Differences from React and Vue](./differences).
