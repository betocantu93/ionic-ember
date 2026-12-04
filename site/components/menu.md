# Menu

<DemoFrame path="/components/menu" class="float" />

`IonMenu` is a side drawer, `IonMenuButton` and `IonMenuToggle` open and close it, `IonSplitPane` turns it into a
fixed side pane on wide screens, and `menuController` (re-exported from `@ionic/core`) drives menus from code.

## IonMenu

A menu sits next to the element it slides over and names it with `@contentId`. In a routed app that is usually the
app's `IonRouterOutlet`, so every page shares the menu:

```gts
// app/templates/application.gts
import { IonApp, IonMenu, IonHeader, IonToolbar, IonTitle, IonContent, IonList, IonItem, IonLabel, IonMenuToggle } from 'ionic-ember';
import { IonRouterOutlet } from 'ionic-ember-router';

<template>
  <IonApp>
    <IonMenu @contentId="main-content">
      <IonHeader><IonToolbar><IonTitle>Menu</IonTitle></IonToolbar></IonHeader>
      <IonContent>
        <IonList>
          <IonMenuToggle>
            <IonItem @routerLink="/inbox" @routerDirection="root"><IonLabel>Inbox</IonLabel></IonItem>
          </IonMenuToggle>
          <IonMenuToggle>
            <IonItem @routerLink="/archive" @routerDirection="root"><IonLabel>Archive</IonLabel></IonItem>
          </IonMenuToggle>
        </IonList>
      </IonContent>
    </IonMenu>
    <IonRouterOutlet id="main-content" />
  </IonApp>
</template>
```

Then any page opens it with an `IonMenuButton` in its toolbar:

```gts
<IonHeader>
  <IonToolbar>
    <IonButtons slot="start"><IonMenuButton /></IonButtons>
    <IonTitle>Inbox</IonTitle>
  </IonToolbar>
</IonHeader>
```

Args: `side` (`start`, the default, or `end`), `type` (`overlay`, `reveal` or `push`; the default is `overlay`),
`@menuId`, `@disabled`, `@swipeGesture` (default `true`), `@maxEdgeStart` (how far from the edge a swipe may start,
50 px). Events: `@onIonWillOpen`, `@onIonDidOpen`, `@onIonWillClose`, `@onIonDidClose`.

A menu does not need to be app-wide: the demo puts its menus and their content in a positioned box (`position:
relative; overflow: hidden`), with a plain `<div class="ion-page" id=...>` as the content. Not an `IonPage` there:
inside a routed outlet, `IonPage` registers itself as a routed page.

Gotchas:

- `@contentId` is looked up with `document.getElementById` when the menu connects, so the id must be unique in the
  document. The router keeps pages mounted in its stack, so a page that renders a menu can be in the DOM twice:
  build ids per component instance (`generateId` from `ionic-ember` helps).
- The swipe gesture listens on the whole document and starts at the screen's edge, wherever the menu is. A menu in
  a box scrolled out of view still opens on a swipe; the demo turns `@swipeGesture` off while its box is off screen.
- On iOS, the router's swipe back (from the left edge) wins over a start menu's swipe on a page that can go back.
  Root pages, Material mode and end-side menus are not affected.

## IonMenuButton, IonMenuToggle

`IonMenuButton` is a ready-made toolbar button that toggles a menu; `IonMenuToggle` makes anything inside it toggle
one (an item in the menu, which then closes it when tapped). Both target the first enabled menu, or the one named by
`@menu` (a `@menuId` or a side). Both hide themselves while their menu is disabled or shown as a split pane, unless
`@autoHide={{false}}`; inside the menu itself, use `@autoHide={{false}}` so the items stay visible on wide screens.

```gts
<IonMenuButton @menu="filters" />
<IonMenuButton @menu="filters"><IonIcon @icon={{optionsOutline}} aria-hidden="true" /></IonMenuButton>
<IonMenuToggle @menu="filters" @autoHide={{false}}><IonButton>Done</IonButton></IonMenuToggle>
```

A custom icon goes in `IonMenuButton`'s default slot (no `slot="icon-only"`).

## menuController

```ts
import { menuController } from 'ionic-ember';

await menuController.open('start'); // a side or a menuId
await menuController.toggle('filters');
await menuController.close(); // the open menu
await menuController.enable(false, 'filters');
const open = await menuController.isOpen();
```

With two menus on the same side, pass a `@menuId`: by side, the first enabled one wins (and core warns).

## IonSplitPane

Wrap the menu and its content: from the `when` breakpoint up, the menu is shown as a side pane and its
`IonMenuButton` hides; below it, it is a regular menu.

```gts
<IonSplitPane @contentId="main-content" when="md">
  <IonMenu @contentId="main-content">...</IonMenu>
  <IonRouterOutlet id="main-content" />
</IonSplitPane>
```

`when` is a breakpoint (`xs`, `sm`, `md`, `lg`, `xl`; `lg` by default), a media query, or `@when={{true}}` to always
show the pane. `@onIonSplitPaneVisible` reports changes (`event.detail.visible`). Both the split pane and the menu
need the same `@contentId`.
