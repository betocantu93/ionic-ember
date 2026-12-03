import { IonPage, IonHeader, IonToolbar, IonTitle, IonContent, IonButton } from 'ionic-ember';

<template>
  <IonPage id="tab1">
    <IonHeader><IonToolbar><IonTitle>Tab 1</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonButton id="to-child" @routerLink="/tabs/tab1/child">Child</IonButton>
      <IonButton id="to-other" @routerLink="/other">Other</IonButton>
    </IonContent>
  </IonPage>
</template>
