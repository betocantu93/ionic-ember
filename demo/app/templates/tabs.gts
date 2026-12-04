import { IonTabs, IonTabBar, IonTabButton, IonLabel, IonIcon } from 'ionic-ember';
import { IonRouterOutlet } from 'ionic-ember-router';
import { appsOutline, navigateOutline, layersOutline, settingsOutline } from 'ionicons/icons';

<template>
  <IonTabs>
    <IonRouterOutlet />
    <IonTabBar slot="bottom">
      <IonTabButton @tab="components" @href="/components">
        <IonIcon @icon={{appsOutline}} aria-hidden="true" />
        <IonLabel>Components</IonLabel>
      </IonTabButton>
      <IonTabButton @tab="navigation" @href="/navigation">
        <IonIcon @icon={{navigateOutline}} aria-hidden="true" />
        <IonLabel>Navigation</IonLabel>
      </IonTabButton>
      <IonTabButton @tab="overlays" @href="/overlays">
        <IonIcon @icon={{layersOutline}} aria-hidden="true" />
        <IonLabel>Overlays</IonLabel>
      </IonTabButton>
      <IonTabButton @tab="settings" @href="/settings">
        <IonIcon @icon={{settingsOutline}} aria-hidden="true" />
        <IonLabel>Settings</IonLabel>
      </IonTabButton>
    </IonTabBar>
  </IonTabs>
</template>
