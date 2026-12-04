# Tabs

<DemoFrame path="/components" class="float" />

Routed tabs are an `IonTabs` with an `IonRouterOutlet` and an `IonTabBar`. Each tab is a URL prefix, and each keeps
its own stack:

- push a few pages in one tab, switch tabs and come back: the tab shows the page you left;
- tap the active tab: it pops back to its root;
- the selected tab follows the URL, also on a deep link or a reload.

```ts
// app/router.ts: one parent route for the tab layout, the tab pages as its children
Router.map(function () {
  this.route("tabs", { path: "/" }, function () {
    this.route("feed");
    this.route("post", { path: "feed/:id" }); // a sibling, so it stacks in the same outlet
    this.route("profile");
  });
});
```

```gts
// app/templates/tabs.gts
import { IonTabs, IonTabBar, IonTabButton, IonIcon, IonLabel } from 'ionic-ember';
import { IonRouterOutlet } from 'ionic-ember-router';
import { home, person } from 'ionicons/icons';

<template>
  <IonTabs>
    <IonRouterOutlet />
    <IonTabBar slot="bottom">
      <IonTabButton @tab="feed" @href="/feed">
        <IonIcon @icon={{home}} aria-hidden="true" />
        <IonLabel>Feed</IonLabel>
      </IonTabButton>
      <IonTabButton @tab="profile" @href="/profile">
        <IonIcon @icon={{person}} aria-hidden="true" />
        <IonLabel>Profile</IonLabel>
      </IonTabButton>
    </IonTabBar>
  </IonTabs>
</template>
```

A tab is active when the URL is its `@href` or below it (`/feed/12` selects `feed`). Pages that should stack inside a
tab are sibling routes whose path starts with the tab's, as with React Router's flat routes: `post` above renders in
the tabs' outlet, on top of `feed`.

The demo is laid out this way: `components` and `components/:name` stack in the first tab, `navigation` and its
pages in the second.

## Events and context

`IonTabs` takes `@onIonTabsWillChange` and `@onIonTabsDidChange` (`detail.tab`) and yields its context:

```gts
<IonTabs @onIonTabsDidChange={{this.tabChanged}} as |tabs|>
  <IonRouterOutlet />
  <IonTabBar slot="bottom">...</IonTabBar>
</IonTabs>
```

`tabs.activeTab`, `tabs.selectTab(name)` and `tabs.hasRouterOutlet` match `IonTabsContext` in `@ionic/react`.
`IonTabButton`'s `@onClick` receives the `ionTabButtonClick` event, as in React.

## Tabs without the router

Use `IonTab` children instead of an outlet. Core switches tabs itself and no URL changes, which is what you want in a
modal or in [standalone mode](./standalone):

```gts
<IonTabs>
  <IonTab @tab="songs"><SongsPage /></IonTab>
  <IonTab @tab="radio"><RadioPage /></IonTab>
  <IonTabBar slot="bottom">
    <IonTabButton @tab="songs"><IonLabel>Songs</IonLabel></IonTabButton>
    <IonTabButton @tab="radio"><IonLabel>Radio</IonLabel></IonTabButton>
  </IonTabBar>
</IonTabs>
```

`IonTabs` throws, as in React, if it has neither an outlet nor `IonTab` children, or both.
