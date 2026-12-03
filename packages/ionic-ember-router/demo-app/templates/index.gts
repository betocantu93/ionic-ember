import { IonPage, IonHeader, IonToolbar, IonTitle, IonContent, IonList, IonItem, IonLabel } from 'ionic-ember';

<template>
  <IonPage id="home">
    <IonHeader><IonToolbar><IonTitle>Home</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonList>
        <IonItem id="to-page2" @routerLink="/page2"><IonLabel>Page 2</IonLabel></IonItem>
        <IonItem id="to-item-1" @route="item" @model="1"><IonLabel>Item 1</IonLabel></IonItem>
        <IonItem id="to-tabs" @routerLink="/tabs/tab1"><IonLabel>Tabs</IonLabel></IonItem>
        <IonItem id="to-slow-1" @routerLink="/slow/1"><IonLabel>Slow page (1.2 s model)</IonLabel></IonItem>
      </IonList>
    </IonContent>
  </IonPage>
</template>
