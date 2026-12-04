import { IonPage, IonHeader, IonToolbar, IonTitle, IonContent, IonList, IonItem, IonLabel } from 'ionic-ember';
import { demos } from '../../demos/index.ts';

<template>
  <IonPage>
    <IonHeader><IonToolbar><IonTitle>Components</IonTitle></IonToolbar></IonHeader>
    <IonContent class="grouped">
      <IonHeader @collapse="condense"><IonToolbar><IonTitle size="large">Components</IonTitle></IonToolbar></IonHeader>
      <IonList @inset={{true}}>
        {{#each demos as |demo|}}
          <IonItem @routerLink="/components/{{demo.name}}" @detail={{true}} data-demo={{demo.name}}>
            <IonLabel>
              <h2>{{demo.title}}</h2>
              <p>{{demo.summary}}</p>
            </IonLabel>
          </IonItem>
        {{/each}}
      </IonList>
    </IonContent>
  </IonPage>
</template>
