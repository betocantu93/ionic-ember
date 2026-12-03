import { IonPage, IonHeader, IonToolbar, IonTitle, IonButtons, IonBackButton, IonContent } from 'ionic-ember';

<template>
  <IonPage id="tab1-child">
    <IonHeader><IonToolbar>
      <IonButtons slot="start"><IonBackButton @defaultHref="/tabs/tab1" /></IonButtons>
      <IonTitle>Tab 1 child</IonTitle>
    </IonToolbar></IonHeader>
    <IonContent>Child</IonContent>
  </IonPage>
</template>
