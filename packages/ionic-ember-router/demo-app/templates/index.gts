import {
  IonPage,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonContent,
  IonList,
  IonListHeader,
  IonItem,
  IonLabel,
} from 'ionic-ember';

/** The demo's own pages, then the pages of `react-router/test/base/src/pages/Main.tsx` that the demo has. */
const reactPages: [string, string][] = [
  ['Routing', '/routing'],
  ['Nested Outlet', '/nested-outlet'],
  ['Nested Outlet 2', '/nested-outlet2'],
  ['Replace Action', '/replace-action'],
  ['Content Change Navigation', '/content-change-navigation'],
  ['Swipe To Go Back', '/swipe-to-go-back'],
  ['Swipe To Go Back (disabled)', '/swipe-to-go-back-disabled'],
  ['Param Swipe Back', '/param-swipe-back'],
  ['Params', '/params/0'],
  ['Nested Params', '/nested-params'],
  ['Splat Sibling', '/splat-sibling'],
  ['Replace Sibling', '/replace-sibling/home'],
  ['Modal Aria Hidden', '/modal-aria-hidden'],
];
const title = (link: [string, string]) => link[0];
const url = (link: [string, string]) => link[1];

<template>
  <IonPage id="home" data-pageid="home">
    <IonHeader><IonToolbar><IonTitle>React Router Test App</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonList>
        <IonItem id="to-page2" @routerLink="/page2"><IonLabel>Page 2</IonLabel></IonItem>
        <IonItem id="to-item-1" @route="item" @model="1"><IonLabel>Item 1</IonLabel></IonItem>
        <IonItem id="to-tabs" @routerLink="/tabs/tab1"><IonLabel>Tabs (tab 1)</IonLabel></IonItem>
        <IonItem id="to-slow-1" @routerLink="/slow/1"><IonLabel>Slow page (1.2 s model)</IonLabel></IonItem>
      </IonList>
      {{! Swipe specs drag across the middle of the screen; a link there would be clicked on release. }}
      <div class="demo-intro ion-padding">
        <p>Stack navigation on Ember's router with Ionic's page transitions,
          swipe back and tabs.</p>
        <p>Below: pages of the
          <code>@ionic/react-router</code>
          test app, at the same paths, for the e2e suite.</p>
      </div>
      <IonList>
        <IonListHeader><IonLabel>React Router test app</IonLabel></IonListHeader>
        <IonItem id="go-to-tabs" @routerLink="/tabs"><IonLabel
          >Tabs</IonLabel></IonItem>
        {{#each reactPages as |link|}}
          <IonItem @routerLink={{url link}}><IonLabel>{{title
                link
              }}</IonLabel></IonItem>
        {{/each}}
      </IonList>
    </IonContent>
  </IonPage>
</template>
