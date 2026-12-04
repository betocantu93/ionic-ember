import {
  IonPage,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButtons,
  IonBackButton,
  IonContent,
  IonSpinner,
} from 'ionic-ember';

<template>
  <IonPage class="nav-slow-loading">
    <IonHeader><IonToolbar>
        <IonButtons slot="start"><IonBackButton @defaultHref="/navigation" /></IonButtons>
        <IonTitle>Loading…</IonTitle>
      </IonToolbar></IonHeader>
    <IonContent class="ion-padding ion-text-center"><IonSpinner /></IonContent>
  </IonPage>
</template>
