import { IonPage, IonHeader, IonToolbar, IonTitle, IonButtons, IonBackButton, IonContent, IonButton } from 'ionic-ember';

<template>
  <IonPage id="page2">
    <IonHeader><IonToolbar>
      <IonButtons slot="start"><IonBackButton @defaultHref="/" /></IonButtons>
      <IonTitle>Page 2</IonTitle>
    </IonToolbar></IonHeader>
    <IonContent>
      <IonButton id="to-page3" @routerLink="/page3">Page 3</IonButton>
    </IonContent>
  </IonPage>
</template>
