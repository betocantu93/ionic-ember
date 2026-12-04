import { IonPage, IonHeader, IonToolbar, IonTitle, IonContent } from 'ionic-ember';

<template>
  <IonPage>
    <IonHeader><IonToolbar><IonTitle>Overlays</IonTitle></IonToolbar></IonHeader>
    <IonContent class="grouped">
      <IonHeader @collapse="condense"><IonToolbar><IonTitle size="large">Overlays</IonTitle></IonToolbar></IonHeader>
    </IonContent>
  </IonPage>
</template>
