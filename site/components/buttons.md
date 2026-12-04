# Buttons

<DemoFrame path="/components/buttons" class="float" />

`IonButton`, `IonButtons`, `IonFab`, `IonFabButton`, `IonFabList` and `IonRippleEffect` wrap Ionic's `ion-button`,
`ion-buttons`, `ion-fab`... web components. Plain string values can be HTML attributes (`fill="outline"`,
`color="danger"`), as on the web component. Anything else is an arg: `@disabled={{true}}`, `@onClick={{this.save}}`.

## IonButton

```gts
import { IonButton, IonIcon } from 'ionic-ember';
import { star } from 'ionicons/icons';

<template>
  <IonButton>Solid</IonButton>
  <IonButton fill="outline" color="secondary">Outline</IonButton>
  <IonButton expand="block" size="large" @disabled={{this.saving}}>Save</IonButton>
  <IonButton><IonIcon slot="start" @icon={{star}} />Star</IonButton>
</template>
```

Events: `@onClick`, or `{{on "click" ...}}`. Like `IonItem`, `IonCard` and `IonFabButton`, a button navigates through
the Ionic router when it has `@routerLink` (a URL) or `@route` (an Ember route name, with `@model`, `@models` and
`@query`):

```gts
<IonButton @routerLink="/items/2">Push</IonButton>
<IonButton @route="item" @model={{@model.nextId}} @routerDirection="forward">Next</IonButton>
<IonButton @href="https://ionicframework.com" @target="_blank">External</IonButton>
```

See [Navigation](../guide/navigation) for `@routerDirection`, `@routerAnimation` and relative links.

## IonButtons

Groups buttons inside a toolbar, in a slot:

```gts
<IonToolbar>
  <IonButtons slot="start"><IonButton>Cancel</IonButton></IonButtons>
  <IonTitle>Edit</IonTitle>
  <IonButtons slot="end"><IonButton @strong={{true}}>Done</IonButton></IonButtons>
</IonToolbar>
```

## IonFab

```gts
<IonFab slot="fixed" @vertical="bottom" @horizontal="end">
  <IonFabButton aria-label="Add" @onClick={{this.add}}><IonIcon @icon={{add}} /></IonFabButton>
  <IonFabList @side="top">
    <IonFabButton aria-label="Share"><IonIcon @icon={{share}} /></IonFabButton>
  </IonFabList>
</IonFab>
```

Inside an `IonContent`, `slot="fixed"` keeps the button in place while the content scrolls.

## IonRippleEffect

Put it inside any element with the `ion-activatable` class (and `position: relative; overflow: hidden`):

```gts
<div class="ion-activatable" style="position: relative; overflow: hidden">
  Tap me
  <IonRippleEffect />
</div>
```
