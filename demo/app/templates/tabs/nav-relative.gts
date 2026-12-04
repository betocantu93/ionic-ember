import {
  IonPage,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButtons,
  IonBackButton,
  IonContent,
  IonButton,
} from 'ionic-ember';

<template>
  <IonPage>
    <IonHeader><IonToolbar>
        <IonButtons slot="start"><IonBackButton @defaultHref="/navigation" /></IonButtons>
        <IonTitle>Relative links</IonTitle>
      </IonToolbar></IonHeader>
    <IonContent class="ion-padding">
      <p>This page is the route
        <code>tabs.nav-relative</code>
        at
        <code>/navigation/relative</code>. Relative links resolve against the route they are rendered in, like React
        Router's
        <code>&lt;Link&gt;</code>: each
        <code>..</code>
        goes up one route level (here, to
        <code>tabs</code>
        at
        <code>/</code>), not one URL segment.</p>
      <IonButton @routerLink="../navigation/item/3">routerLink="../navigation/item/3"</IonButton>
      <IonButton fill="outline" @routerLink="../components">routerLink="../components"</IonButton>
    </IonContent>
  </IonPage>
</template>
