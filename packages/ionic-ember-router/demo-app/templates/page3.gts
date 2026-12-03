import { IonPage, IonHeader, IonToolbar, IonTitle, IonButtons, IonBackButton, IonContent } from 'ionic-ember';

<template>
  <IonPage id="page3">
    <IonHeader><IonToolbar>
      <IonButtons slot="start"><IonBackButton @defaultHref="/" /></IonButtons>
      <IonTitle>Page 3</IonTitle>
    </IonToolbar></IonHeader>
    <IonContent>Page 3</IonContent>
  </IonPage>
</template>
