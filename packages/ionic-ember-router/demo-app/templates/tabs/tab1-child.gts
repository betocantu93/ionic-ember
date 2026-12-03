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
  <IonPage id="tab1-child" data-pageid="tab1child1">
    <IonHeader><IonToolbar>
        <IonButtons slot="start"><IonBackButton
            @defaultHref="/tabs/tab1"
          /></IonButtons>
        <IonTitle>Tab 1 child</IonTitle>
      </IonToolbar></IonHeader>
    <IonContent>
      Child
      <IonButton id="child-two" @routerLink="/tabs/tab1/child2">Go to Tab1Child2</IonButton>
    </IonContent>
  </IonPage>
</template>
