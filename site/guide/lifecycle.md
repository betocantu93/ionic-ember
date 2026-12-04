# Page lifecycle

Pages in a stack stay mounted, so `constructor` and `willDestroy` do not tell you when a page is shown. Ionic fires
four events on the page element instead:

| Event              | When                                                            |
| ------------------ | --------------------------------------------------------------- |
| `ionViewWillEnter` | the page is about to animate in (also when you come back to it) |
| `ionViewDidEnter`  | the animation in finished                                       |
| `ionViewWillLeave` | the page is about to animate out                                |
| `ionViewDidLeave`  | the animation out finished                                      |

<DemoFrame path="/navigation/item/1" class="float" />

Three ways to listen, all equivalent:

```gts
{{! Args on IonPage }}
<IonPage @onIonViewWillEnter={{this.refresh}} @onIonViewDidLeave={{this.pause}}>...</IonPage>

{{! Ember's on modifier on the page }}
<IonPage {{on "ionViewWillEnter" this.refresh}}>...</IonPage>
```

```gts
{{! A modifier on any element inside the page, for components that are not the page itself }}
import { onIonViewWillEnter, onIonViewDidLeave } from 'ionic-ember';

<template>
  <div {{onIonViewWillEnter this.startPlayer}} {{onIonViewDidLeave this.stopPlayer}}>...</div>
</template>
```

They fire for pages in an `IonRouterOutlet`, in an `IonNav` and in routed tabs. The item pages of the demo's
Navigation tab log each one: push a page, go back, and watch the log of the page that stayed behind.

React's `withIonLifeCycle` higher-order component and the `useIonView*` hooks have no Ember counterpart; the args and
modifiers above cover the same cases.

## Hardware back button and keyboard

```ts
import { useBackButton, useKeyboard } from "ionic-ember";

// In a component or service: unregistered when it is destroyed
useBackButton(this, 10, (processNextHandler) => {
  if (this.dirty) this.confirmLeave();
  else processNextHandler();
});

const keyboard = useKeyboard(this); // tracked: keyboard.isOpen, keyboard.keyboardHeight
```
