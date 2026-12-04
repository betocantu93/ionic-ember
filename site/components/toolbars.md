# Toolbars

<DemoFrame path="/components/toolbars" class="float" />

`IonHeader` and `IonFooter` hold one or more `IonToolbar`s above and below a page's `IonContent`. A toolbar holds an
`IonTitle`, `IonButtons` groups in slots, and anything else that fits in a bar: a searchbar, a segment, a progress
bar.

## A page

```gts
import { IonPage, IonHeader, IonToolbar, IonButtons, IonBackButton, IonTitle, IonButton, IonContent, IonFooter } from 'ionic-ember';

<template>
  <IonPage>
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="start"><IonBackButton @defaultHref="/inbox" /></IonButtons>
        <IonTitle>Message</IonTitle>
        <IonButtons slot="end"><IonButton @routerLink="/compose">Reply</IonButton></IonButtons>
      </IonToolbar>
    </IonHeader>
    <IonContent class="ion-padding">...</IonContent>
    <IonFooter>
      <IonToolbar><IonTitle size="small">Sent 2 minutes ago</IonTitle></IonToolbar>
    </IonFooter>
  </IonPage>
</template>
```

`IonButtons` slots: `start` and `end` follow the text direction; `primary` and `secondary` follow the platform:
`primary` sits at the far end on both, `secondary` before the title on iOS and right after it on Material.

## IonToolbar colors

```gts
<IonToolbar color="primary"><IonTitle>Primary</IonTitle></IonToolbar>
<IonToolbar color="dark"><IonTitle>Dark</IonTitle></IonToolbar>
```

Buttons and the back button inside a colored toolbar take its contrast color.

## IonBackButton

Shown when the page can go back, or always when it has a `@defaultHref` (where it goes when there is no history,
for example after a reload or a deep link). In a routed app it goes back through the Ionic router with the reverse
animation; inside an `IonNav`, it pops the nav.

```gts
<IonBackButton @defaultHref="/components" text="Components" />
<IonBackButton @defaultHref="/" @icon={{closeOutline}} text="" />
```

`text` and `@icon` override the platform's label and chevron; `@routerAnimation` takes a custom animation. See
[Navigation](../guide/navigation).

## Collapsible large titles (iOS)

Repeat the header inside the content with `@collapse="condense"` and a `size="large"` title. On iOS the large title
shows at the top, and the small title in the real header fades in as the large one scrolls away. Material mode
ignores the condensed header.

```gts
<IonPage>
  <IonHeader @translucent={{true}}>
    <IonToolbar><IonTitle>Library</IonTitle></IonToolbar>
  </IonHeader>
  <IonContent @fullscreen={{true}}>
    <IonHeader @collapse="condense">
      <IonToolbar><IonTitle size="large">Library</IonTitle></IonToolbar>
      <IonToolbar><IonSearchbar placeholder="Search" /></IonToolbar>
    </IonHeader>
    ...
  </IonContent>
</IonPage>
```

Both titles should say the same thing. Toolbars after the first in the condensed header (a searchbar here) scroll
away with it. `@collapse="fade"` on the main header (also iOS only) instead fades the toolbar's background in as
content scrolls under it.

## Translucent header and footer

`@translucent={{true}}` on `IonHeader` or `IonFooter` blurs the content behind the bar (iOS only). The content must
run behind the bars, so it needs `@fullscreen={{true}}` on `IonContent`. Without `fullscreen`, there is nothing behind
the bar to blur.

`fullscreen` measures the content's offsets against its page, but inside `IonTabs` core measures against the tabs
element: a fullscreen `IonContent` in a small box inside a tab (rather than a whole page) gets the wrong bottom
padding. The demo opens its translucent example in a modal for that reason.

## Searchbar in a toolbar

```gts
<IonHeader>
  <IonToolbar><IonTitle>Fruits</IonTitle></IonToolbar>
  <IonToolbar>
    <IonSearchbar placeholder="Filter" @value={{this.query}} @onUpdate={{this.setQuery}} />
  </IonToolbar>
</IonHeader>
```

`@onUpdate` receives the value on every `ionInput` (with the searchbar's `@debounce` applied).

## Segment in a toolbar

```gts
<IonToolbar>
  <IonSegment @value={{this.filter}} @onUpdate={{this.setFilter}}>
    <IonSegmentButton value="all"><IonLabel>All</IonLabel></IonSegmentButton>
    <IonSegmentButton value="favorites"><IonLabel>Favorites</IonLabel></IonSegmentButton>
  </IonSegment>
</IonToolbar>
```

`@onUpdate` receives the selected button's `value`.
