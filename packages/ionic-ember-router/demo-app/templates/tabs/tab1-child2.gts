import {
  IonPage,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButtons,
  IonBackButton,
  IonContent,
} from 'ionic-ember';

<template>
  <IonPage data-pageid="tab1child2">
    <IonHeader><IonToolbar>
        <IonButtons slot="start"><IonBackButton /></IonButtons>
        <IonTitle>Tab1</IonTitle>
      </IonToolbar></IonHeader>
    <IonContent>Tab 1 Child 2</IonContent>
  </IonPage>
</template>
