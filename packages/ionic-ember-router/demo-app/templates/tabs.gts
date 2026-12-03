import { IonTabs, IonTabBar, IonTabButton, IonLabel } from 'ionic-ember';
import { IonRouterOutlet } from '#src/index.ts';

<template>
  <IonTabs id="tabs" data-pageid="tabs">
    <IonRouterOutlet id="tabs-outlet" />
    <IonTabBar slot="bottom">
      <IonTabButton @tab="tab1" @href="/tabs/tab1"><IonLabel>Tab 1</IonLabel></IonTabButton>
      <IonTabButton @tab="tab2" @href="/tabs/tab2"><IonLabel>Tab 2</IonLabel></IonTabButton>
    </IonTabBar>
  </IonTabs>
</template>
