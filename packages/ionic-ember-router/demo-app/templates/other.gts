import { IonPage, IonHeader, IonToolbar, IonTitle, IonButtons, IonBackButton, IonContent } from 'ionic-ember';

<template>
  <IonPage id="other">
    <IonHeader><IonToolbar>
      <IonButtons slot="start"><IonBackButton @defaultHref="/tabs/tab1" /></IonButtons>
      <IonTitle>Other</IonTitle>
    </IonToolbar></IonHeader>
    <IonContent>Other</IonContent>
  </IonPage>
</template>
