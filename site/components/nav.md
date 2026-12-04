# IonNav

<DemoFrame path="/components/nav" class="float" />

`IonNav` is a page stack that does not touch the URL or the Ember router: push a component, pop it, swipe back on iOS.
Use it for flows that live inside one screen, most often a modal with its own steps (the classic "nav in a modal"),
and in [standalone mode](../guide/standalone), where there is no router. Its pages are Glimmer components, rendered
with your app's owner, so they can inject services.

## Nav in a modal

```gts
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { hash } from '@ember/helper';
import { IonButton, IonModal, IonNav } from 'ionic-ember';
import Planets from './planets.gts';

export default class Explorer extends Component {
  @tracked isOpen = false;

  open = () => (this.isOpen = true);
  close = () => (this.isOpen = false);

  <template>
    <IonButton @onClick={{this.open}}>Explore</IonButton>
    <IonModal @isOpen={{this.isOpen}} @onDidDismiss={{this.close}}>
      <IonNav @root={{Planets}} @rootParams={{hash close=this.close}} />
    </IonModal>
  </template>
}
```

`@root` is the first page and `@rootParams` its args. Each page brings its own `IonHeader` and `IonContent`; the nav
wraps it in an `.ion-page` element, so pages do not use `IonPage`.

## IonNavLink

Pushes (or pops, or sets as root, with `@routerDirection` `forward`, `back` or `root`) when its content is clicked.
`@componentProps` are the pushed page's args:

```gts
// planets.gts
import type { TOC } from '@ember/component/template-only';
import { hash } from '@ember/helper';
import { IonHeader, IonToolbar, IonTitle, IonButtons, IonButton, IonContent, IonList, IonItem, IonLabel, IonNavLink } from 'ionic-ember';
import Planet from './planet.gts';
import { PLANETS } from './data.ts';

const Planets: TOC<{ Args: { close: () => void } }> = <template>
  <IonHeader>
    <IonToolbar>
      <IonTitle>Planets</IonTitle>
      <IonButtons slot="end"><IonButton @onClick={{@close}}>Close</IonButton></IonButtons>
    </IonToolbar>
  </IonHeader>
  <IonContent>
    <IonList>
      {{#each PLANETS as |planet|}}
        <IonNavLink @routerDirection="forward" @component={{Planet}} @componentProps={{hash planet=planet}}>
          <IonItem @button={{true}} @detail={{true}}><IonLabel>{{planet.name}}</IonLabel></IonItem>
        </IonNavLink>
      {{/each}}
    </IonList>
  </IonContent>
</template>;

export default Planets;
```

The page receives the props as its args when it is pushed. Pass an object with getters
(`{ get planet() { return state.planet } }`) for args that should follow tracked state afterwards.

## Pushing and popping from code

The nav is the `ion-nav` element: `push(component, props)`, `pop()`, `popToRoot()`, `setRoot(component, props)`,
`insert`, `removeIndex`, `canGoBack()`, `getActive()`. From a page, reach it with `closest('ion-nav')`; from the
component that renders `IonNav`, with a modifier on it.

```gts
// planet.gts
import Component from '@glimmer/component';
import { IonHeader, IonToolbar, IonButtons, IonBackButton, IonTitle, IonContent, IonButton } from 'ionic-ember';
import { PLANETS, type Planet as PlanetData } from './data.ts';

export default class Planet extends Component<{ Args: { planet: PlanetData } }> {
  get next() {
    return PLANETS.find((p) => p.id === this.args.planet.id + 1);
  }

  nav(event: Event): HTMLIonNavElement {
    return (event.target as HTMLElement).closest('ion-nav')!;
  }

  pushNext = (event: Event) => {
    if (this.next) void this.nav(event).push(Planet, { planet: this.next });
  };

  popToRoot = (event: Event) => void this.nav(event).popToRoot();

  <template>
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
        <IonTitle>{{@planet.name}}</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent class="ion-padding">
      {{#if this.next}}
        <IonButton expand="block" @onClick={{this.pushNext}}>Next: {{this.next.name}}</IonButton>
      {{/if}}
      <IonButton expand="block" fill="outline" @onClick={{this.popToRoot}}>Back to the list</IonButton>
    </IonContent>
  </template>
}
```

`IonBackButton` inside a nav pops the nav (it needs no `@defaultHref`, and it only shows on pages that can go back).
A page's component is destroyed when it is popped, or when the nav itself goes away (the modal closes).

## Lifecycle

Nav pages fire `ionViewWillEnter`, `ionViewDidEnter`, `ionViewWillLeave` and `ionViewDidLeave` like routed pages. Put
the `onIonView*` modifiers on any element in the page:

```gts
import { onIonViewDidEnter, onIonViewWillLeave } from 'ionic-ember';

<template>
  <IonContent {{onIonViewDidEnter this.startPolling}} {{onIonViewWillLeave this.stopPolling}}>...</IonContent>
</template>
```

They listen on the closest `.ion-page`, which is the nav's wrapper of this page, and only to that page's own events.
`popToRoot` also fires the leave events of the pages it removes.

## Args

`@root`, `@rootParams`, `@animated` (default `true`), `@animation` (a custom `AnimationBuilder`), `@swipeGesture`
(swipe back, iOS by default), and `@onIonNavWillChange` / `@onIonNavDidChange`. A page may also be a tag name
(`@root="my-element"`), rendered as core does.
