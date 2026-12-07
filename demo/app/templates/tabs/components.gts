import {
  IonPage,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonButtons,
  IonButton,
  IonIcon,
  IonContent,
  IonList,
  IonItem,
  IonLabel,
} from 'ionic-ember';
import { logoGithub } from 'ionicons/icons';
import { demos } from '../../demos/index.ts';

<template>
  <IonPage>
    <IonHeader>
      <IonToolbar>
        <IonTitle>Components</IonTitle>
        <IonButtons slot="end">
          <IonButton
            @href="https://github.com/betocantu93/ionic-ember"
            @target="_blank"
            @rel="noopener"
            aria-label="ionic-ember on GitHub"
            id="github"
          >
            <IonIcon slot="icon-only" @icon={{logoGithub}} aria-hidden="true" />
          </IonButton>
        </IonButtons>
      </IonToolbar>
    </IonHeader>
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
